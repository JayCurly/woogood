import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:kaoyan_english_app/services/review_key_preferences.dart';
import 'package:kaoyan_english_app/ui/pages/review_page.dart';
import 'package:kaoyan_english_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

/// 背单词页的快捷键必须不依赖焦点：空格显示答案，数字键提交评价。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('空格显示答案，数字键提交评价', (tester) async {
    final database = await _seedOneWord();
    final controller = await _controllerFor(database);

    await tester.pumpWidget(_wrap(ReviewPage(controller: controller)));
    await tester.pumpAndSettle();
    expect(find.text('显示答案'), findsOneWidget);
    // 单词下方显示音标（测试词库给的 /test/）。
    expect(find.text('/test/'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('中文释义'), findsOneWidget);
    // 三档评价按钮（右侧快捷键说明里也会出现同名文字）。
    expect(find.text('不认识'), findsWidgets);
    expect(find.text('模糊'), findsWidgets);
    expect(find.text('认识'), findsWidgets);
    expect(find.text('简单'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.pumpAndSettle();
    // 只有一个词，评价后进入「复习完成」。
    expect(find.text('今天的单词复习完成了'), findsOneWidget);

    await database.close();
  });

  testWidgets('显示答案后再按空格等于「认识」', (tester) async {
    final database = await _seedOneWord();
    final controller = await _controllerFor(database);

    await tester.pumpWidget(_wrap(ReviewPage(controller: controller)));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('中文释义'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('今天的单词复习完成了'), findsOneWidget);

    await database.close();
  });

  testWidgets('可以改用自定义快捷键', (tester) async {
    final database = await _seedOneWord();
    final controller = await _controllerFor(database);
    await controller.setReviewKeys(
      ReviewKeys(
        reveal: LogicalKeyboardKey.space,
        again: LogicalKeyboardKey.keyA,
        hard: LogicalKeyboardKey.keyS,
        good: LogicalKeyboardKey.keyD,
        secondPress: SecondPressAction.good,
      ),
    );

    await tester.pumpWidget(_wrap(ReviewPage(controller: controller)));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('中文释义'), findsOneWidget);

    // 旧的数字键不再生效。
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.pumpAndSettle();
    expect(find.text('中文释义'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.pumpAndSettle();
    expect(find.text('今天的单词复习完成了'), findsOneWidget);

    await database.close();
  });

  testWidgets('显示答案键也能自定义，重复按可设为不处理', (tester) async {
    final database = await _seedOneWord();
    final controller = await _controllerFor(database);
    await controller.setReviewKeys(
      ReviewKeys(
        reveal: LogicalKeyboardKey.keyR,
        again: LogicalKeyboardKey.digit1,
        hard: LogicalKeyboardKey.digit2,
        good: LogicalKeyboardKey.digit3,
        secondPress: SecondPressAction.none,
      ),
    );

    await tester.pumpWidget(_wrap(ReviewPage(controller: controller)));
    await tester.pumpAndSettle();

    // 空格不再负责显示答案。
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('中文释义'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.pumpAndSettle();
    expect(find.text('中文释义'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.pumpAndSettle();
    expect(find.text('中文释义'), findsOneWidget);
    expect(find.text('今天的单词复习完成了'), findsNothing);

    await database.close();
  });

  testWidgets('空格不会误触收藏按钮', (tester) async {
    final database = await _seedOneWord();
    final controller = await _controllerFor(database);
    await controller.setReviewKeys(
      ReviewKeys(
        reveal: LogicalKeyboardKey.keyR,
        again: LogicalKeyboardKey.digit1,
        hard: LogicalKeyboardKey.digit2,
        good: LogicalKeyboardKey.digit3,
        secondPress: SecondPressAction.none,
      ),
    );

    await tester.pumpWidget(_wrap(ReviewPage(controller: controller)));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('收藏'));
    await tester.pumpAndSettle();
    expect(controller.favorites, hasLength(1));

    // 焦点停在收藏按钮上时按空格，不应再次切换收藏。
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(controller.favorites, hasLength(1));
    expect(find.text('中文释义'), findsNothing);

    await database.close();
  });

  testWidgets('不在复习标签时，空格不会误触', (tester) async {
    final database = await _seedOneWord();
    final controller = await _controllerFor(database);

    await tester.pumpWidget(
      _wrap(ReviewPage(controller: controller, active: false)),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('显示答案'), findsOneWidget);

    await database.close();
  });
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildTheme(AppPalette.wengu),
    home: Scaffold(body: child),
  );
}

Future<AppDatabase> _seedOneWord() async {
  final database = AppDatabase(NativeDatabase.memory());
  final repository = StudyRepository(
    database: database,
    dictionary: FakeDictionary(),
    clock: () => DateTime(2026, 12, 12, 20),
  );
  await repository.addManualWord('abandon');
  return database;
}

Future<AppController> _controllerFor(AppDatabase database) async {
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
