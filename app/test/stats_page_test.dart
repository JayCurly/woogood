import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:kaoyan_english_app/ui/pages/stats_page.dart';
import 'package:kaoyan_english_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

/// 统计页要有三档评价占比的环形图，并且历史「简单」并入「认识」。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('评价后统计页显示三档占比', (tester) async {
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

    await controller.addWord('abandon');
    await controller.review(fsrs.Rating.hard, durationMs: 1200);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(AppPalette.wengu),
        home: Scaffold(body: StatsPage(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('复习评价占比'), findsOneWidget);
    expect(find.text('1 次 · 100%'), findsOneWidget);

    final stats = controller.statistics!;
    expect(stats.hardCount, 1);
    expect(stats.goodCount, 0);
    expect(stats.againCount, 0);
    expect(stats.ratingTotal, 1);
    // 模糊不算正确。
    expect(stats.accuracy, 0);
    final today = stats.days.last;
    expect(today.hard, 1);
    expect(today.good, 0);

    await database.close();
  });
}
