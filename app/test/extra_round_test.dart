import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

/// 今日计划完成后，「再背一组」应继续取词，而不是直接结束。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('计划完成后可以再背一组', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = StudyRepository(
      database: database,
      dictionary: FakeDictionary(),
      clock: () => DateTime(2026, 12, 12, 20),
    );
    await repository.addManualWord('abandon');
    await repository.addManualWord('brisk');
    await repository.getSettings();
    await repository.saveSettings(
      const StudySettingsCompanion(
        planMode: drift.Value('quantity'),
        maxReviews: drift.Value(1),
        maxNewWords: drift.Value(2),
      ),
    );

    final controller = AppController(
      repository: repository,
      database: database,
      reading: ReadingRepository(database: database),
      writing: WritingRepository(database: database),
      favorites: FavoritesRepository(database: database),
    );
    await controller.initialize();

    expect(controller.currentCard, isNotNull);
    await controller.review(fsrs.Rating.good, durationMs: 1200);
    expect(controller.currentCard, isNull);

    expect(await controller.startExtraRound(), isTrue);
    expect(controller.currentCard, isNotNull);

    await controller.review(fsrs.Rating.good, durationMs: 1200);
    expect(await controller.startExtraRound(), isFalse);

    await database.close();
  });
}
