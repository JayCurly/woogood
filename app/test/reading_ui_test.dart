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
    expect(find.textContaining('不启用不产生费用'), findsOneWidget);

    await database.close();
  });

  testWidgets('设置页包含 AI 出题与云同步区块', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final controller = await _controller(database);

    await tester.pumpWidget(_wrap(SettingsPage(controller: controller)));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('AI 与云同步'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('AI 与云同步'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('数据与关于'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('数据与关于'), findsOneWidget);

    await database.close();
  });
}
