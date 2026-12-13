import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_controller.dart';
import '../services/window_theme.dart';
import 'home_shell.dart';
import 'theme/app_theme.dart';
import 'widgets/splash_screen.dart';

class StudyApp extends StatelessWidget {
  const StudyApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final palette = AppPalette.byId(controller.themeId);
        WindowTheme.sync(palette);
        return MaterialApp(
          title: '温故',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(palette),
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(controller.textScale),
              ),
              child: SplashGate(
                paletteId: palette.id,
                background: palette.background,
                ink: palette.text,
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}

/// 主题选择：存在本机，不参与云同步。
class ThemeStore {
  static const _key = 'ui_theme';

  static Future<String> load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    return AppPalette.all.any((palette) => palette.id == value)
        ? value!
        : AppPalette.wengu.id;
  }

  static Future<void> save(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, id);
  }
}

class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '温故',
      theme: buildTheme(AppPalette.wengu),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 16),
                const Text('应用启动失败'),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
