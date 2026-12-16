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

Future<AppController> _makeController({
  required DateTime Function() clock,
  required List<String> words,
  String wordPlanMode = 'fixed',
}) async {
  final database = AppDatabase(NativeDatabase.memory());
  final repository = StudyRepository(
    database: database,
    dictionary: FakeDictionary(),
    clock: clock,
  );
  for (final word in words) {
    await repository.addManualWord(word);
  }
  await repository.getSettings();
  await repository.saveSettings(
    StudySettingsCompanion(
      planMode: const drift.Value('quantity'),
      wordPlanMode: drift.Value(wordPlanMode),
      maxReviews: const drift.Value(50),
      maxNewWords: const drift.Value(10),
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
  return controller;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('固定每日计划完成后，过 15 分钟刷新也不会重新出现单词', () async {
    var now = DateTime(2026, 12, 17, 20);
    final controller = await _makeController(
      clock: () => now,
      words: ['abandon', 'brisk', 'candid'],
    );
    expect(controller.summary?.plannedWords, 3);
    expect(controller.currentCard, isNotNull);

    var safety = 0;
    while (controller.currentCard != null && safety++ < 10) {
      await controller.review(fsrs.Rating.good, durationMs: 1200);
    }
    expect(controller.currentCard, isNull);
    expect(controller.summary?.plannedWords, 0);
    expect(controller.summary?.isWordPlanFinished, isTrue);

    now = now.add(const Duration(minutes: 15));
    await controller.refresh();
    expect(controller.currentCard, isNull);
    expect(controller.summary?.plannedWords, 0);
  });

  test('FSRS 动态复习模式下，短期到期的词当天会再次出现', () async {
    var now = DateTime(2026, 12, 17, 20);
    final controller = await _makeController(
      clock: () => now,
      words: ['abandon'],
      wordPlanMode: 'fsrs',
    );
    expect(controller.currentCard, isNotNull);
    await controller.review(fsrs.Rating.good, durationMs: 1200);
    // reviewedToday 已经算过这个词，新词额度也没有了，但 10 分钟短期步到期后会再出现。
    now = now.add(const Duration(minutes: 15));
    await controller.refresh();
    expect(controller.currentCard, isNotNull);
  });
}
