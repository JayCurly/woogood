import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';

import 'test_doubles.dart';

void main() {
  late AppDatabase database;
  late DateTime now;
  late StudyRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 11, 20);
    repository = StudyRepository(
      database: database,
      dictionary: FakeDictionary(),
      clock: () => now,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('同一份快照重复导入不会重复累计', () async {
    final preview = repository.previewShanbayCsv(
      _csv([
        '2026-12-11,solitary,id-1,11,11,考研词汇',
        '2026-12-11,scrap,id-2,10,10,考研词汇',
      ]),
      'words.csv',
    );

    final first = await repository.importPreview(preview);
    final second = await repository.importPreview(preview);
    final words = await repository.listWords();

    expect(first.wordsCreated, 2);
    expect(first.recordsChanged, 2);
    expect(second.wordsCreated, 0);
    expect(second.recordsChanged, 0);
    expect(words, hasLength(2));
    expect(words.first.word.word, 'solitary');
    expect(words.first.word.shanbayUnknownTotal, 11);
    expect(words.last.word.shanbayUnknownTotal, 10);
  });

  test('同一日期更大的次数只累加差值', () async {
    await repository.importPreview(
      repository.previewShanbayCsv(
        _csv(['2026-12-11,solitary,id-1,3,3,考研词汇']),
        'day1.csv',
      ),
    );
    await repository.importPreview(
      repository.previewShanbayCsv(
        _csv(['2026-12-11,solitary,id-1,5,5,考研词汇']),
        'day1-updated.csv',
      ),
    );

    final word = (await repository.listWords()).single.word;
    expect(word.shanbayUnknownTotal, 5);
    expect(word.shanbayReportedCumulative, 5);
  });

  test('新错词按扇贝错误次数排序并受每日上限限制', () async {
    await repository.saveSettings(
      StudySettingsCompanion(
        maxNewWords: const Value(2),
        maxReviews: const Value(10),
        wordMinutes: const Value(20),
      ),
    );
    await repository.importPreview(
      repository.previewShanbayCsv(
        _csv([
          '2026-12-11,cash,id-1,1,,考研词汇',
          '2026-12-11,solitary,id-2,11,11,考研词汇',
          '2026-12-11,scrap,id-3,10,10,考研词汇',
        ]),
        'words.csv',
      ),
    );

    final summary = await repository.getTodaySummary();
    final first = await repository.getNextReviewCard();

    expect(summary.newWords, 3);
    expect(summary.plannedWords, 2);
    expect(first, isNotNull);
    expect(first!.word.word, 'solitary');
    expect(first.isNew, isTrue);
  });

  test('选择忘记会记录错误并生成短间隔复习', () async {
    await repository.importPreview(
      repository.previewShanbayCsv(
        _csv(['2026-12-11,solitary,id-1,11,11,考研词汇']),
        'words.csv',
      ),
    );
    await repository.saveSettings(
      const StudySettingsCompanion(wordPlanMode: Value('fsrs')),
    );
    final card = await repository.getNextReviewCard();

    final result = await repository.submitReview(
      wordId: card!.word.id,
      rating: fsrs.Rating.again,
      durationMs: 8000,
    );
    final updated = (await repository.listWords()).single;
    final events = await database.select(database.reviewEvents).get();

    expect(updated.word.appWrongCount, 1);
    expect(updated.word.appReviewCount, 1);
    expect(updated.state.reviewCount, 1);
    expect(events, hasLength(1));
    expect(events.single.durationMs, 8000);
    expect(
      result.nextDueAt.difference(now.toUtc()),
      const Duration(minutes: 1),
    );
  });
}

Uint8List _csv(List<String> rows) {
  const header = '日期,单词,扇贝词条ID,今日不认识次数,扇贝累计次数(≥3),词书';
  return Uint8List.fromList(utf8.encode('\ufeff$header\n${rows.join('\n')}\n'));
}
