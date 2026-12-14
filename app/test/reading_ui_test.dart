import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:kaoyan_english_app/ui/pages/reading_page.dart';
import 'package:kaoyan_english_app/ui/pages/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

Future<AppController> _controller(AppDatabase database) async {
  final controller = AppController(
    repository: StudyRepository(
      database: database,
      dictionary: FakeDictionary(),
      clock: () => DateTime(2026, 12, 12, 20),
    ),
    database: database,
    reading: ReadingRepository(database: database),
    writing: WritingRepository(database: database),
    favorites: FavoritesRepository(database: database),
  );
  await controller.initialize();
  return controller;
}

Widget _wrap(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('未配置 AI 时阅读页显示未启用引导', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final controller = await _controller(database);

    await tester.pumpWidget(_wrap(ReadingPage(controller: controller)));
    await tester.pumpAndSettle();

    expect(find.text('练习功能未启用'), findsOneWidget);
    expect(find.textContaining('每日免费积分'), findsOneWidget);

    await database.close();
  });

  testWidgets('设置页按 6 类展示，练习与 AI 在分类子页里', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final controller = await _controller(database);

    await tester.pumpWidget(_wrap(SettingsPage(controller: controller)));
    await tester.pumpAndSettle();

    for (final title in ['学习', '练习与 AI', '同步与账号', '提醒', '外观与交互', '数据与关于']) {
      await tester.scrollUntilVisible(
        find.text(title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(title), findsOneWidget);
    }

    await tester.tap(find.text('练习与 AI'));
    await tester.pumpAndSettle();
    expect(find.text('AI 连接'), findsOneWidget);

    await database.close();
  });
}
