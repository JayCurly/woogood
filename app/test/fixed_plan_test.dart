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

  test('固定计划点不认识需再认识两次，期间再点不认识会重置计数', () async {
    final now = DateTime(2026, 12, 17, 20);
    final controller = await _makeController(
      clock: () => now,
      words: ['abandon'],
    );
    final word = controller.currentCard!.word.word;
    expect(controller.summary?.plannedWords, 1);

    await controller.review(fsrs.Rating.again, durationMs: 1000);
    expect(controller.currentCard?.word.word, word); // 还差 2 次认识
    await controller.review(fsrs.Rating.good, durationMs: 1000);
    expect(controller.currentCard?.word.word, word); // 还差 1 次认识
    await controller.review(fsrs.Rating.again, durationMs: 1000);
    expect(controller.currentCard?.word.word, word); // 重新计 2 次
    await controller.review(fsrs.Rating.good, durationMs: 1000);
    expect(controller.currentCard?.word.word, word);
    await controller.review(fsrs.Rating.good, durationMs: 1000);
    expect(controller.currentCard, isNull);
    expect(controller.summary?.isWordPlanFinished, isTrue);
  });

  test('固定计划点模糊需再认识一次，且未通过的词会隔开其他词再出现', () async {
    final now = DateTime(2026, 12, 17, 20);
    final controller = await _makeController(
      clock: () => now,
      words: ['abandon', 'brisk', 'candid'],
    );
    final first = controller.currentCard!.word.word;
    await controller.review(fsrs.Rating.hard, durationMs: 1000);
    // 还有两个没见过的词，先出现它们，不立刻重复第一个词。
    final second = controller.currentCard!.word.word;
    expect(second, isNot(first));
    await controller.review(fsrs.Rating.good, durationMs: 1000);
    final third = controller.currentCard!.word.word;
    expect(third, isNot(first));
    expect(third, isNot(second));
    await controller.review(fsrs.Rating.good, durationMs: 1000);
    expect(controller.currentCard?.word.word, first); // 模糊过的词回来，需再认识一次
    await controller.review(fsrs.Rating.good, durationMs: 1000);
    expect(controller.currentCard, isNull);
  });
}
