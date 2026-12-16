import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:kaoyan_english_app/ui/study_app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('空数据时可以显示今日学习页面', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final controller = AppController(
      repository: StudyRepository(
        database: database,
        dictionary: FakeDictionary(),
        clock: () => DateTime(2026, 12, 11, 20),
      ),
      database: database,
      reading: ReadingRepository(database: database),
      writing: WritingRepository(database: database),
      favorites: FavoritesRepository(database: database),
    );
    await controller.initialize();

    await tester.pumpWidget(StudyApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('今日学习'), findsOneWidget);
    expect(find.textContaining('错词 0'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('学习数据'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('学习数据'), findsOneWidget);

    await database.close();
  });

  testWidgets('宽屏导航栏：设置在最底部，主题切换在设置上方', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final database = AppDatabase(NativeDatabase.memory());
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

    await tester.pumpWidget(StudyApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('统计'), findsOneWidget);

    final settings = find.byTooltip('设置');
    final theme = find.byWidgetPredicate(
      (widget) =>
          widget is Tooltip && (widget.message?.contains('切换到') ?? false),
    );
    expect(settings, findsOneWidget);
    expect(theme, findsOneWidget);

    final settingsCenter = tester.getCenter(settings);
    final themeCenter = tester.getCenter(theme);
    expect(themeCenter.dy, lessThan(settingsCenter.dy));
    // 900 高的窗口里，设置按钮应该贴在底部区域。
    expect(settingsCenter.dy, greaterThan(780));

    // 「查看统计」应切换导航板块，而不是弹出新窗口。
    await tester.tap(find.text('查看统计'));
    await tester.pumpAndSettle();
    expect(find.text('学习统计'), findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);

    await database.close();
  });

  testWidgets('启动错误页面会显示错误信息', (tester) async {
    await tester.pumpWidget(const StartupErrorApp(message: '测试错误'));

    expect(find.text('应用启动失败'), findsOneWidget);
    expect(find.text('测试错误'), findsOneWidget);
  });
}
