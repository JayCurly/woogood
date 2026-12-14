import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'app_controller.dart';
import 'app_session.dart';
import 'data/reading_repository.dart';
import 'services/cloud_config.dart';
import 'services/onboarding.dart';
import 'services/shanbay_api.dart';
import 'ui/study_app.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 云同步配置只读本机，不联网，因此不会拖慢启动。
    await CloudConfig.loadConfig();
    await OnboardingStore.load();

    // 按上次使用的账号打开对应的本机数据库，然后立刻显示界面。
    await AppSession.start();

    runApp(const AppRoot());

    // 开发辅助：KAOYAN_DEV_GENERATE=writing|reading 时启动后直接生成一次，
    // 便于在不点界面的情况下验证整条生成链路。
    final devGenerate = Platform.environment['KAOYAN_DEV_GENERATE'];
    if (devGenerate != null && devGenerate.isNotEmpty) {
      unawaited(_runDevGenerate(devGenerate));
    }

    // 开了「启动时自动拉取」才联网，没填 Key 时直接跳过。
    unawaited(() async {
      try {
        if (!await ShanbayApi.autoFetchEnabled()) return;
        if ((await ShanbayApi.loadKey()).isEmpty) return;
        await AppSession.current?.fetchShanbayToday();
      } catch (error) {
        debugPrint('扇贝自动拉取失败：$error');
      }
    }());

    // 界面已经显示，再在后台初始化云同步；失败只记录日志，不影响使用。
    unawaited(_bootCloud());
  } catch (error) {
    runApp(StartupErrorApp(message: error.toString()));
  }
}

Future<void> _bootCloud() async {
  try {
    await CloudConfig.initializeClient();
    var user = CloudConfig.client.auth.currentUser;

    // 开发辅助：设置 KAOYAN_SYNC_EMAIL / KAOYAN_SYNC_PASSWORD 时自动登录。
    final email = Platform.environment['KAOYAN_SYNC_EMAIL'];
    final password = Platform.environment['KAOYAN_SYNC_PASSWORD'];
    if (user == null && email != null && password != null) {
      final response = await CloudConfig.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      user = response.user;
    }

    if (user != null) {
      await AppSession.reconcileSignIn(user.id);
    } else if (AppSession.scope != AppSession.guestScope) {
      await AppSession.switchTo(AppSession.guestScope);
    } else {
      await AppSession.attachSync();
    }
  } catch (error, stack) {
    debugPrint('云同步初始化失败：$error');
    debugPrintStack(stackTrace: stack);
  }
}

Future<void> _runDevGenerate(String kind) async {
  try {
    final controller = AppSession.current;
    if (controller == null) return;
    if (kind == 'writing') {
      final lesson = await controller.generateWriting();
      debugPrint('DEV 写作生成成功：${lesson.topic} / ${lesson.wordCount} 词');
    } else {
      final article = await controller.generateArticle(ExerciseType.reading);
      debugPrint('DEV 阅读生成成功：${article.title} / ${article.questions.length} 题');
    }
  } catch (error) {
    debugPrint('DEV 生成失败：$error');
  }
}

/// 根组件：切换账号时直接换成新的控制器和新的整棵树。
class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppController?>(
      valueListenable: AppSession.controller,
      builder: (context, controller, _) {
        if (controller == null) return const _SwitchingApp();
        return StudyApp(
          key: ObjectKey(controller),
          controller: controller,
        );
      },
    );
  }
}

class _SwitchingApp extends StatelessWidget {
  const _SwitchingApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '温故',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(AppPalette.wengu),
      home: const Scaffold(
        body: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      ),
    );
  }
}
