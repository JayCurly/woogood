import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'app_controller.dart';
import 'data/app_database.dart';
import 'data/dictionary_repository.dart';
import 'data/favorites_repository.dart';
import 'data/reading_repository.dart';
import 'data/shanbay_definitions.dart';
import 'data/study_repository.dart';
import 'data/writing_repository.dart';
import 'services/cloud_config.dart';
import 'services/onboarding.dart';
import 'services/shanbay_api.dart';
import 'services/sync_service.dart';
import 'ui/study_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final database = AppDatabase();
    final dictionary = AssetDictionaryRepository();
    await dictionary.initialize();

    final repository = StudyRepository(
      database: database,
      dictionary: dictionary,
    );
    final reading = ReadingRepository(database: database);
    final writing = WritingRepository(database: database);
    final favorites = FavoritesRepository(database: database);

    // 开发辅助：设置 KAOYAN_BOOTSTRAP_CSV 后，启动时导入一次指定快照。
    // 导入按“日期 + 单词”去重，因此重复启动不会重复累计。
    final bootstrapPath = Platform.environment['KAOYAN_BOOTSTRAP_CSV'];
    if (bootstrapPath != null && bootstrapPath.isNotEmpty) {
      final bootstrapFile = File(bootstrapPath);
      if (await bootstrapFile.exists()) {
        final preview = repository.previewShanbayCsv(
          await bootstrapFile.readAsBytes(),
          bootstrapFile.uri.pathSegments.last,
        );
        if (preview.isValid) {
          await repository.importPreview(preview);
        }
      }
    }

    // 开发辅助：设置 KAOYAN_BOOTSTRAP_DEFS 后，启动时导入一次扇贝释义。
    final definitionsPath = Platform.environment['KAOYAN_BOOTSTRAP_DEFS'];
    if (definitionsPath != null && definitionsPath.isNotEmpty) {
      final file = File(definitionsPath);
      if (await file.exists()) {
        final payload = parseDefinitionJson(
          await file.readAsString(),
          file.uri.pathSegments.last,
        );
        if (payload.isValid) {
          await repository.importDefinitions(payload);
        }
      }
    }

    // 云同步配置只读本机，不联网，因此不会拖慢启动。
    final cloudConfigured = await CloudConfig.loadConfig();
    await OnboardingStore.load();

    final controller = AppController(
      repository: repository,
      database: database,
      reading: reading,
      writing: writing,
      favorites: favorites,
      dictionary: dictionary,
    );
    await controller.initialize();

    // 开发辅助：KAOYAN_DEV_GENERATE=writing|reading 时启动后直接生成一次，
    // 便于在不点界面的情况下验证整条生成链路。
    final devGenerate = Platform.environment['KAOYAN_DEV_GENERATE'];
    if (devGenerate != null && devGenerate.isNotEmpty) {
      try {
        if (devGenerate == 'writing') {
          final lesson = await controller.generateWriting();
          debugPrint('DEV 写作生成成功：${lesson.topic} / ${lesson.wordCount} 词');
        } else if (devGenerate == 'reading') {
          final article = await controller.generateArticle(
            ExerciseType.reading,
          );
          debugPrint(
            'DEV 阅读生成成功：${article.title} / ${article.questions.length} 题',
          );
        }
      } catch (error) {
        debugPrint('DEV 生成失败：$error');
      }
    }

    runApp(StudyApp(controller: controller));

    // 开了「启动时自动拉取」才联网，没填 Key 时直接跳过。
    unawaited(() async {
      try {
        if (!await ShanbayApi.autoFetchEnabled()) return;
        if ((await ShanbayApi.loadKey()).isEmpty) return;
        await controller.fetchShanbayToday();
      } catch (error) {
        debugPrint('扇贝自动拉取失败：$error');
      }
    }());

    // 界面已经显示，再在后台初始化云同步；失败只记录日志，不影响使用。
    if (cloudConfigured) {
      unawaited(() async {
        try {
          await CloudConfig.initializeClient();
          final sync = SyncService(
            database: database,
            client: CloudConfig.client,
          );

          // 开发辅助：设置 KAOYAN_SYNC_EMAIL / KAOYAN_SYNC_PASSWORD 时自动登录。
          final email = Platform.environment['KAOYAN_SYNC_EMAIL'];
          final password = Platform.environment['KAOYAN_SYNC_PASSWORD'];
          if (!sync.isSignedIn && email != null && password != null) {
            await sync.signIn(email, password);
          }

          controller.attachSync(sync);
          if (sync.isSignedIn) {
            await controller.autoSync();
          }
        } catch (error, stack) {
          debugPrint('云同步初始化失败：$error');
          debugPrintStack(stackTrace: stack);
        }
      }());
    }
  } catch (error) {
    runApp(StartupErrorApp(message: error.toString()));
  }
}
