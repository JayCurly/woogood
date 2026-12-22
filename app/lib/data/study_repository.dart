// 构造函数需要公开参数名，同时把依赖保存到私有字段。
// ignore_for_file: prefer_initializing_formals

import 'dart:convert';
import 'dart:math';

import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:uuid/uuid.dart';

import '../core/word_text.dart';
import '../services/review_scheduler.dart';
import 'app_database.dart';
import '../core/word_audio.dart';
import 'dictionary_repository.dart';
import 'shanbay_definitions.dart';
import 'study_models.dart';

typedef Clock = DateTime Function();

/// 错词、复习和学习计划的本地数据仓库。
///
/// 所有时间在数据库中统一保存为 UTC；每日任务的边界按本机时区计算。
class StudyRepository {
  StudyRepository({
    required AppDatabase database,
    required DictionaryLookup dictionary,
    Uuid? uuid,
    Clock? clock,
  }) : _database = database,
       _dictionary = dictionary,
       _uuid = uuid ?? const Uuid(),
       _clock = clock ?? DateTime.now;

  static const int _defaultSecondsPerWord = 15;
  static const int _recentReviewLimit = 10;

  final AppDatabase _database;
  final DictionaryLookup _dictionary;
  final Uuid _uuid;
  final Clock _clock;

  DateTime get _nowUtc => _clock().toUtc();

  Future<Set<String>> _reviewedTodayWordIds() async {
    final localNow = _clock();
    final startUtc = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
    ).toUtc();
    final events = await (_database.select(
      _database.reviewEvents,
    )..where((table) => table.reviewedAt.isBiggerOrEqualValue(startUtc))).get();
    return events.map((event) => event.wordId).toSet();
  }

  /// 固定每日计划的当日通过进度，返回每个今天有记录的词还需几次「认识」。
  ///
  /// 规则：新词首次点「认识」即通过（初始还差 1 次）；
  /// 点「模糊」把所需次数设为 1；点「不认识」把所需次数重置为 2；
  /// 只有点「认识 / 简单」才会让所需次数减 1，减到 0 才通过。
  Future<Map<String, ({int needed, DateTime? lastReviewedAt})>>
  _fixedPlanProgress() async {
    final localNow = _clock();
    final startUtc = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
    ).toUtc();
    final events =
        await (_database.select(_database.reviewEvents)
              ..where((table) => table.reviewedAt.isBiggerOrEqualValue(startUtc))
              ..orderBy([(table) => OrderingTerm.asc(table.reviewedAt)]))
            .get();
    final needed = <String, int>{};
    final lastReviewed = <String, DateTime>{};
    for (final event in events) {
      var count = needed[event.wordId] ?? 1;
      if (event.rating == fsrs.Rating.again.value) {
        count = 2;
      } else if (event.rating == fsrs.Rating.hard.value) {
        count = 1;
      } else if (count > 0) {
        // good 与历史遗留的 easy 都算「认识」。
        count -= 1;
      }
      needed[event.wordId] = count;
      lastReviewed[event.wordId] = event.reviewedAt;
    }
    return {
      for (final id in needed.keys)
        id: (needed: needed[id]!, lastReviewedAt: lastReviewed[id]),
    };
  }

  Future<StudySetting> getSettings() async {
    await _database
        .into(_database.studySettings)
        .insert(
          StudySettingsCompanion.insert(id: const Value(1)),
          mode: InsertMode.insertOrIgnore,
        );
    return (_database.select(
      _database.studySettings,
    )..where((table) => table.id.equals(1))).getSingle();
  }

  Future<void> saveSettings(StudySettingsCompanion values) async {
    await getSettings();
    await (_database.update(_database.studySettings)
          ..where((table) => table.id.equals(1)))
        .write(values.copyWith(updatedAt: Value(_nowUtc)));
  }

  /// 解析扇贝快照或通用错词 CSV，不写入数据库。
  ImportPreview previewShanbayCsv(Uint8List bytes, String fileName) {
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      throw const FormatException('文件不是 UTF-8 编码，请另存为 CSV UTF-8 后重试。');
    }

    final decoded = csv.decodeWithHeaders(text);
    final rows = <ShanbayImportRow>[];
    final errors = <String>[];
    final today = _formatDate(_clock());

    for (var index = 0; index < decoded.length; index++) {
      final row = decoded[index];
      final lineNumber = index + 2;
      final word = _readField(row, const ['单词', 'word'])?.trim() ?? '';
      final normalized = normalizeWord(word);
      if (normalized.isEmpty) {
        errors.add('第 $lineNumber 行：缺少有效单词。');
        continue;
      }

      final rawDate = _readField(row, const ['日期', 'date'])?.trim();
      final parsedDate = rawDate == null || rawDate.isEmpty
          ? _clock()
          : DateTime.tryParse(rawDate);
      if (parsedDate == null) {
        errors.add('第 $lineNumber 行：日期“$rawDate”格式无效。');
        continue;
      }

      final rawCount = _readField(row, const [
        '今日不认识次数',
        'wrong_count',
        'today_unknown_count',
      ]);
      final count = rawCount == null || rawCount.trim().isEmpty
          ? 1
          : int.tryParse(rawCount.trim());
      if (count == null || count < 0) {
        errors.add('第 $lineNumber 行：错误次数“$rawCount”不是非负整数。');
        continue;
      }

      final rawCumulative = _readField(row, const [
        '扇贝累计次数(≥3)',
        'unknown_count',
      ]);
      final cumulative = rawCumulative == null || rawCumulative.trim().isEmpty
          ? null
          : int.tryParse(rawCumulative.trim());
      if (rawCumulative != null &&
          rawCumulative.trim().isNotEmpty &&
          cumulative == null) {
        errors.add('第 $lineNumber 行：累计次数“$rawCumulative”不是整数。');
        continue;
      }

      rows.add(
        ShanbayImportRow(
          lineNumber: lineNumber,
          word: word,
          normalizedWord: normalized,
          sourceDate: rawDate == null || rawDate.isEmpty
              ? today
              : _formatDate(parsedDate),
          unknownCount: count,
          reportedCumulative: cumulative,
          externalWordId: _emptyToNull(
            _readField(row, const ['扇贝词条ID', 'word_id']),
          ),
          bookName: _readField(row, const ['词书', 'book'])?.trim() ?? '',
        ),
      );
    }

    if (rows.isEmpty && errors.isEmpty) {
      errors.add('文件中没有可导入的数据。');
    }
    return ImportPreview(fileName: fileName, rows: rows, errors: errors);
  }

  /// 把预览过的数据写入数据库。
  ///
  /// 同一“日期 + 单词”重复导入时只保留更大的当日次数，差值才会进入累计值。
  Future<ImportResult> importPreview(ImportPreview preview) async {
    if (!preview.isValid) {
      throw const FormatException('没有可导入的有效数据。');
    }

    final dictionaryLookups = <String, Future<DictionaryEntry?>>{};
    for (final row in preview.rows) {
      dictionaryLookups.putIfAbsent(
        row.normalizedWord,
        () => _dictionary.lookup(row.word),
      );
    }
    final resolvedEntries = <String, DictionaryEntry?>{};
    for (final entry in dictionaryLookups.entries) {
      resolvedEntries[entry.key] = await entry.value;
    }

    var wordsCreated = 0;
    var recordsChanged = 0;
    final now = _nowUtc;

    await _database.transaction(() async {
      for (final row in preview.rows) {
        var word = await _findWord(row.normalizedWord, includeDeleted: true);
        if (word != null && word.deletedAt != null) {
          await restoreWord(word.id);
        }
        if (word == null) {
          word = await _insertWord(
            word: row.word,
            normalizedWord: row.normalizedWord,
            source: 'shanbay',
            externalWordId: row.externalWordId,
            dictionaryEntry: resolvedEntries[row.normalizedWord],
          );
          wordsCreated++;
        }

        final existingRecord =
            await (_database.select(_database.shanbayDailyRecords)..where(
                  (table) =>
                      table.sourceDate.equals(row.sourceDate) &
                      table.wordId.equals(word!.id),
                ))
                .getSingleOrNull();

        var delta = 0;
        if (existingRecord == null) {
          delta = row.unknownCount;
          await _database
              .into(_database.shanbayDailyRecords)
              .insert(
                ShanbayDailyRecordsCompanion.insert(
                  id: _uuid.v4(),
                  sourceDate: row.sourceDate,
                  wordId: word.id,
                  externalWordId: Value(row.externalWordId),
                  unknownCount: row.unknownCount,
                  reportedCumulative: Value(row.reportedCumulative),
                  bookName: Value(row.bookName),
                  capturedAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
        } else if (row.unknownCount > existingRecord.unknownCount) {
          delta = row.unknownCount - existingRecord.unknownCount;
          await (_database.update(
            _database.shanbayDailyRecords,
          )..where((table) => table.id.equals(existingRecord.id))).write(
            ShanbayDailyRecordsCompanion(
              unknownCount: Value(row.unknownCount),
              reportedCumulative: Value(
                _maxNullable(
                  existingRecord.reportedCumulative,
                  row.reportedCumulative,
                ),
              ),
              externalWordId: Value(
                row.externalWordId ?? existingRecord.externalWordId,
              ),
              bookName: Value(
                row.bookName.isEmpty ? existingRecord.bookName : row.bookName,
              ),
              updatedAt: Value(now),
            ),
          );
        }

        if (delta > 0) recordsChanged++;

        final dictionaryEntry = resolvedEntries[row.normalizedWord];
        final sourceWrongAt = DateTime.parse('${row.sourceDate}T12:00:00')
            .toUtc();
        final latestWrongAt = word.lastWrongAt == null
            ? sourceWrongAt
            : word.lastWrongAt!.isAfter(sourceWrongAt)
            ? word.lastWrongAt
            : sourceWrongAt;

        await (_database.update(
          _database.words,
        )..where((table) => table.id.equals(word!.id))).write(
          WordsCompanion(
            source: Value(word.source == 'manual' ? 'manual' : 'shanbay'),
            externalWordId: Value(word.externalWordId ?? row.externalWordId),
            phonetic: Value(
              word.phonetic.isEmpty
                  ? dictionaryEntry?.phonetic ?? ''
                  : word.phonetic,
            ),
            translation: Value(
              word.translation.isEmpty
                  ? dictionaryEntry?.translation ?? ''
                  : word.translation,
            ),
            definition: Value(
              word.definition.isEmpty
                  ? dictionaryEntry?.definition ?? ''
                  : word.definition,
            ),
            tags: Value(
              word.tags.isEmpty ? dictionaryEntry?.tags ?? '' : word.tags,
            ),
            shanbayUnknownTotal: Value(word.shanbayUnknownTotal + delta),
            shanbayReportedCumulative: Value(
              _maxNullable(
                word.shanbayReportedCumulative,
                row.reportedCumulative,
              ),
            ),
            lastWrongAt: Value(delta > 0 ? latestWrongAt : word.lastWrongAt),
            updatedAt: Value(now),
          ),
        );
      }

      await _database
          .into(_database.importBatches)
          .insert(
            ImportBatchesCompanion.insert(
              id: _uuid.v4(),
              fileName: preview.fileName,
              importedAt: Value(now),
              rowsRead: preview.rows.length + preview.errors.length,
              wordsCreated: wordsCreated,
              recordsChanged: recordsChanged,
              rowsSkipped: preview.errors.length,
            ),
          );
    });

    return ImportResult(
      rowsRead: preview.rows.length + preview.errors.length,
      wordsCreated: wordsCreated,
      recordsChanged: recordsChanged,
      rowsSkipped: preview.errors.length,
    );
  }

  Future<Set<String>> normalizedWordSet() async {
    final rows = await _database
        .select(_database.words)
        .get();
    return {for (final row in rows) row.normalizedWord};
  }

  /// 批量导入词典词条到复习队列；已存在的词跳过。
  Future<({int added, int skipped})> importDictionaryEntries(
    List<DictionaryEntry> entries,
  ) async {
    return _database.transaction(() async {
      var added = 0;
      var skipped = 0;
      for (final entry in entries) {
        final normalized = normalizeWord(entry.word);
        if (normalized.isEmpty) continue;
        final existing = await _findWord(normalized, includeDeleted: true);
        if (existing != null) {
          if (existing.deletedAt != null) await restoreWord(existing.id);
          skipped++;
          continue;
        }
        await _insertWord(
          word: entry.word,
          normalizedWord: normalized,
          source: 'dictionary',
          externalWordId: null,
          dictionaryEntry: entry,
          note: '词典导入',
        );
        added++;
      }
      return (added: added, skipped: skipped);
    });
  }

  /// 按单词文本查找本地词库里的词（不创建、不改复习状态）。
  Future<Word?> findWordByText(String value) async {
    final normalized = normalizeWord(value);
    if (normalized.isEmpty) return null;
    return _findWord(normalized);
  }

  Future<Word?> addManualWord(String value, {String note = ''}) async {
    final displayWord = value.trim();
    final normalized = normalizeWord(displayWord);
    if (normalized.isEmpty) return null;

    final existing = await _findWord(normalized, includeDeleted: true);
    if (existing != null) {
      if (existing.deletedAt != null) {
        await restoreWord(existing.id);
      }
      if (note.trim().isNotEmpty) {
        await updateWordNote(existing.id, note.trim());
      }
      return _findWord(normalized);
    }

    final entry = await _dictionary.lookup(displayWord);
    return _database.transaction(
      () => _insertWord(
        word: displayWord,
        normalizedWord: normalized,
        source: 'manual',
        externalWordId: null,
        dictionaryEntry: entry,
        note: note.trim(),
      ),
    );
  }

  /// 从阅读/范文里收藏生词或短语，直接进入 FSRS 复习队列。
  Future<Word?> addCollectedWord(
    String value, {
    String meaning = '',
    String note = '',
  }) async {
    final displayWord = value.trim();
    final normalized = normalizeWord(displayWord);
    if (normalized.isEmpty) return null;

    final existing = await _findWord(normalized, includeDeleted: true);
    if (existing != null) {
      if (existing.deletedAt != null) {
        await restoreWord(existing.id);
      }
      await (_database.update(
        _database.words,
      )..where((table) => table.id.equals(existing.id))).write(
        WordsCompanion(
          translation: meaning.trim().isEmpty
              ? const Value.absent()
              : Value(meaning.trim()),
          note: note.trim().isEmpty ? const Value.absent() : Value(note.trim()),
          updatedAt: Value(_nowUtc),
        ),
      );
      return _findWord(normalized);
    }

    final entry = await _dictionary.lookup(displayWord);
    final word = await _database.transaction(
      () => _insertWord(
        word: displayWord,
        normalizedWord: normalized,
        source: 'annotation',
        externalWordId: null,
        dictionaryEntry: entry,
        note: note.trim(),
      ),
    );
    if (meaning.trim().isNotEmpty) {
      await (_database.update(
        _database.words,
      )..where((table) => table.id.equals(word.id))).write(
        WordsCompanion(
          translation: Value(meaning.trim()),
          updatedAt: Value(_nowUtc),
        ),
      );
    }
    return _findWord(normalized);
  }

  /// 把所有旧发音链接统一为有道发音地址，并把 updated_at 推给云端同步。
  Future<int> backfillPronunciationUrls() async {
    final rows = await _database.select(_database.words).get();
    if (rows.isEmpty) return 0;
    final now = _nowUtc;
    var updated = 0;
    await _database.transaction(() async {
      for (final row in rows) {
        final uk = wordAudioUrl(row.word, uk: true);
        final us = wordAudioUrl(row.word, uk: false);
        if (uk.isEmpty && us.isEmpty) continue;
        if (row.audioUkUrl == uk && row.audioUsUrl == us) continue;
        await (_database.update(
          _database.words,
        )..where((table) => table.id.equals(row.id))).write(
          WordsCompanion(
            audioUkUrl: Value(uk),
            audioUsUrl: Value(us),
            updatedAt: Value(now),
          ),
        );
        updated++;
      }
    });
    return updated;
  }

  /// AI 补全后写回音标/释义，不覆盖已有内容。
  Future<void> updateWordDetails(
    String wordId, {
    String phonetic = '',
    String translation = '',
  }) async {
    await (_database.update(
      _database.words,
    )..where((table) => table.id.equals(wordId))).write(
      WordsCompanion(
        phonetic: phonetic.isEmpty ? const Value.absent() : Value(phonetic),
        translation: translation.isEmpty
            ? const Value.absent()
            : Value(translation),
        updatedAt: Value(_nowUtc),
      ),
    );
  }

  Future<void> updateWordNote(String wordId, String note) async {
    await (_database.update(
      _database.words,
    )..where((table) => table.id.equals(wordId))).write(
      WordsCompanion(note: Value(note.trim()), updatedAt: Value(_nowUtc)),
    );
  }

  Future<Map<String, List<SenseLine>>> _sensesByWord() async {
    final rows = await (_database.select(
      _database.wordSenses,
    )..orderBy([(table) => OrderingTerm.asc(table.sortOrder)])).get();

    final grouped = <String, List<SenseLine>>{};
    for (final row in rows) {
      grouped
          .putIfAbsent(row.wordId, () => [])
          .add(
            SenseLine(
              language: row.language,
              partOfSpeech: row.partOfSpeech,
              definition: row.definition,
            ),
          );
    }
    return grouped;
  }

  Future<List<WordListItem>> listWords({String query = ''}) async {
    final joined = _database.select(_database.words).join([
      innerJoin(
        _database.wordReviewStates,
        _database.wordReviewStates.wordId.equalsExp(_database.words.id),
      ),
    ])..where(_database.words.deletedAt.isNull());

    final normalizedQuery = normalizeWord(query);
    if (normalizedQuery.isNotEmpty) {
      joined.where(_database.words.normalizedWord.like('%$normalizedQuery%'));
    }
    joined.orderBy([
      OrderingTerm.desc(_database.words.shanbayUnknownTotal),
      OrderingTerm.desc(_database.words.appWrongCount),
      OrderingTerm.asc(_database.words.word),
    ]);

    final rows = await joined.get();
    final senses = await _sensesByWord();
    return rows
        .map(
          (row) => WordListItem(
            word: row.readTable(_database.words),
            state: row.readTable(_database.wordReviewStates),
            senses: senses[row.readTable(_database.words).id] ?? const [],
          ),
        )
        .toList();
  }

  Future<TodaySummary> getTodaySummary() async {
    final settings = await getSettings();
    final now = _nowUtc;
    final words = await (_database.select(
      _database.words,
    )..where((table) => table.deletedAt.isNull())).get();
    final states = await _database.select(_database.wordReviewStates).get();
    final statesByWord = {for (final state in states) state.wordId: state};

    var dueWords = 0;
    var newWords = 0;
    for (final word in words) {
      final state = statesByWord[word.id];
      if (state == null) continue;
      if (state.reviewCount == 0) {
        newWords++;
      } else if (!state.dueAt.isAfter(now)) {
        dueWords++;
      }
    }

    final reviewedToday = await _reviewedTodayCount();
    final queue = settings.reviewEnabled
        ? await _reviewQueueFor(settings, now)
        : const <ReviewCardData>[];
    final plannedNewWords = queue.where((card) => card.isNew).length;
    final reviewedNewToday = await _reviewedNewTodayCount();
    final averageSeconds = await _averageSecondsPerWord();

    return TodaySummary(
      totalWords: words.length,
      dueWords: dueWords,
      newWords: newWords,
      reviewedToday: reviewedToday,
      plannedWords: queue.length,
      plannedNewWords: plannedNewWords,
      actualNewWords: reviewedNewToday + plannedNewWords,
      reviewedNewWords: reviewedNewToday,
      estimatedMinutes: queue.isEmpty
          ? 0
          : max(1, (queue.length * averageSeconds / 60).ceil()),
      reviewEnabled: settings.reviewEnabled,
      readingEnabled: settings.readingEnabled,
      wordMinutes: settings.wordMinutes,
      dailyMinutes: settings.dailyMinutes,
    );
  }

  /// 统计近 [days] 天的复习量、正确率和高频错词。
  Future<StatisticsData> getStatistics({int days = 14}) async {
    final events = await _database.select(_database.reviewEvents).get();
    final words = await (_database.select(
      _database.words,
    )..where((table) => table.deletedAt.isNull())).get();
    final states = await _database.select(_database.wordReviewStates).get();

    final today = _clock();
    final todayStart = DateTime(today.year, today.month, today.day);
    final firstDay = todayStart.subtract(Duration(days: days - 1));

    final reviewed = <DateTime, int>{};
    final againByDay = <DateTime, int>{};
    final hardByDay = <DateTime, int>{};
    final goodByDay = <DateTime, int>{};
    var againCount = 0;
    var hardCount = 0;
    var goodCount = 0;
    for (final event in events) {
      final local = event.reviewedAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      reviewed.update(day, (value) => value + 1, ifAbsent: () => 1);
      if (event.rating == fsrs.Rating.again.value) {
        againByDay.update(day, (value) => value + 1, ifAbsent: () => 1);
        againCount++;
      } else if (event.rating == fsrs.Rating.hard.value) {
        hardByDay.update(day, (value) => value + 1, ifAbsent: () => 1);
        hardCount++;
      } else {
        // good 与历史遗留的 easy 都算「认识」。
        goodByDay.update(day, (value) => value + 1, ifAbsent: () => 1);
        goodCount++;
      }
    }

    final dailyStats = <DailyReviewStat>[];
    for (var offset = 0; offset < days; offset++) {
      final day = firstDay.add(Duration(days: offset));
      dailyStats.add(
        DailyReviewStat(
          day: day,
          reviewed: reviewed[day] ?? 0,
          again: againByDay[day] ?? 0,
          hard: hardByDay[day] ?? 0,
          good: goodByDay[day] ?? 0,
        ),
      );
    }

    final topWords = [...words]
      ..sort((left, right) {
        final byApp = right.appWrongCount.compareTo(left.appWrongCount);
        if (byApp != 0) return byApp;
        return right.shanbayUnknownTotal.compareTo(left.shanbayUnknownTotal);
      });

    final learnedWords = states.where((state) => state.reviewCount > 0).length;

    // 连续学习天数：今天还没复习时，从昨天往前数，避免白天显示中断。
    var streak = 0;
    var cursor = todayStart;
    if ((reviewed[cursor] ?? 0) == 0) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while ((reviewed[cursor] ?? 0) > 0) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final totalWrong = events
        .where((event) => event.rating == fsrs.Rating.again.value)
        .length;

    return StatisticsData(
      days: dailyStats,
      topWords: topWords
          .take(8)
          .map(
            (word) => TopWordStat(
              word: word.word,
              appWrong: word.appWrongCount,
              shanbayUnknown: word.shanbayUnknownTotal,
            ),
          )
          .toList(),
      totalWords: words.length,
      learnedWords: learnedWords,
      totalReviews: events.length,
      totalWrong: totalWrong,
      streakDays: streak,
      activeDays: reviewed.keys.length,
      againCount: againCount,
      hardCount: hardCount,
      goodCount: goodCount,
    );
  }

  // ---------------------------------------------------------------------------
  // 每日使用时长（本地统计）
  // ---------------------------------------------------------------------------

  static String usageDayKey(DateTime value) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)}';
  }

  Future<void> addUsage(String day, String section, int seconds) async {
    if (seconds <= 0) return;
    await _database.customStatement(
      'insert into daily_usage (day, section, seconds) values (?, ?, ?) '
      'on conflict(day, section) do update set seconds = seconds + excluded.seconds',
      [day, section, seconds],
    );
  }

  Future<bool> hasUsageData() async {
    final rows = await _database
        .customSelect('select count(*) as c from daily_usage')
        .getSingle();
    return (rows.data['c'] as int? ?? 0) > 0;
  }

  /// 从已有的复习/答题记录回填最近 [days] 天，只补没有记录的日期。
  Future<void> backfillUsage({int days = 30}) async {
    final now = _clock();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: days - 1));
    final startEpoch = start.toUtc().millisecondsSinceEpoch ~/ 1000;

    Future<void> fill(String sql, String section) async {
      final rows = await _database
          .customSelect(sql, variables: [Variable.withInt(startEpoch)])
          .get();
      for (final row in rows) {
        final day = (row.data['day'] ?? '').toString();
        final seconds = (row.data['secs'] as num? ?? 0).toInt();
        if (day.isEmpty || seconds <= 0) continue;
        await _database.customStatement(
          'insert or ignore into daily_usage (day, section, seconds) '
          'values (?, ?, ?)',
          [day, section, seconds],
        );
      }
    }

    await fill(
      "select date(reviewed_at, 'unixepoch', 'localtime') as day, "
          "sum(coalesce(duration_ms, 0)) / 1000 as secs "
          'from review_events where reviewed_at >= ? '
          'group by day',
      'words',
    );
    await fill(
      "select date(created_at, 'unixepoch', 'localtime') as day, "
          "sum(coalesce(duration_ms, 0)) / 1000 as secs "
          'from reading_attempts where created_at >= ? '
          'group by day',
      'practice',
    );
  }

  /// 最近 [days] 天的时间记录，按日期从新到旧。
  Future<List<DailyUsageEntry>> usageDays({int days = 30}) async {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(Duration(days: days - 1));
    final rows = await _database
        .customSelect(
          'select day, section, seconds from daily_usage where day >= ?',
          variables: [Variable.withString(usageDayKey(start))],
        )
        .get();

    final byDay = <String, Map<String, int>>{};
    for (final row in rows) {
      final day = (row.data['day'] ?? '').toString();
      final section = (row.data['section'] ?? '').toString();
      final seconds = (row.data['seconds'] as num? ?? 0).toInt();
      byDay.putIfAbsent(day, () => {})[section] = seconds;
    }

    return [
      for (var offset = 0; offset < days; offset++)
        () {
          final day = today.subtract(Duration(days: offset));
          final values = byDay[usageDayKey(day)] ?? const <String, int>{};
          return DailyUsageEntry(
            day: day,
            wordsSeconds: values['words'] ?? 0,
            practiceSeconds: values['practice'] ?? 0,
            externalSeconds: values['external'] ?? 0,
            forumSeconds: values['forum'] ?? 0,
          );
        }(),
    ];
  }

  Future<ReviewCardData?> getNextReviewCard({
    bool ignoreDailyLimit = false,
  }) async {
    final settings = await getSettings();
    if (!settings.reviewEnabled) return null;
    final queue = await _reviewQueueFor(
      settings,
      _nowUtc,
      ignoreDailyLimit: ignoreDailyLimit,
    );
    return queue.isEmpty ? null : queue.first;
  }

  Future<ReviewResult> submitReview({
    required String wordId,
    required fsrs.Rating rating,
    int? durationMs,
  }) async {
    final word = await (_database.select(
      _database.words,
    )..where((table) => table.id.equals(wordId))).getSingle();
    final state = await (_database.select(
      _database.wordReviewStates,
    )..where((table) => table.wordId.equals(wordId))).getSingle();
    final settings = await getSettings();
    final scheduler = ReviewScheduler(
      desiredRetention: settings.desiredRetention,
      maximumIntervalDays: settings.maximumIntervalDays,
    );

    final reviewedAt = _nowUtc;
    final previousCard = scheduler.restoreCard(
      cardId: state.cardId,
      state: state.state,
      step: state.step,
      stability: state.stability,
      difficulty: state.difficulty,
      due: state.dueAt,
      lastReview: state.lastReviewAt,
    );
    final result = scheduler.review(
      previousCard,
      rating,
      reviewedAt: reviewedAt,
      durationMs: durationMs,
    );
    final nextCard = result.card;
    if (settings.wordPlanMode == 'fixed') {
      // 固定每日计划：当天短期学习步到期也顺延到次日，避免背完后过一会儿又出现。
      final localNow = _clock();
      final dueLocal = nextCard.due.toLocal();
      if (dueLocal.year == localNow.year &&
          dueLocal.month == localNow.month &&
          dueLocal.day == localNow.day) {
        nextCard.due = DateTime(
          localNow.year,
          localNow.month,
          localNow.day + 1,
        ).toUtc();
      }
    }
    final isWrong = rating == fsrs.Rating.again;
    final isLapse =
        state.state == fsrs.State.review.value && rating == fsrs.Rating.again;

    await _database.transaction(() async {
      await _database
          .into(_database.reviewEvents)
          .insert(
            ReviewEventsCompanion.insert(
              id: _uuid.v4(),
              wordId: wordId,
              rating: rating.value,
              reviewedAt: reviewedAt,
              durationMs: Value(durationMs),
              previousState: state.state,
              newState: nextCard.state.value,
              previousDueAt: state.dueAt,
              scheduledDueAt: nextCard.due,
              createdAt: Value(reviewedAt),
            ),
          );

      await (_database.update(
        _database.wordReviewStates,
      )..where((table) => table.wordId.equals(wordId))).write(
        WordReviewStatesCompanion(
          state: Value(nextCard.state.value),
          step: Value(nextCard.step),
          stability: Value(nextCard.stability),
          difficulty: Value(nextCard.difficulty),
          dueAt: Value(nextCard.due),
          lastReviewAt: Value(nextCard.lastReview),
          reviewCount: Value(state.reviewCount + 1),
          lapseCount: Value(state.lapseCount + (isLapse ? 1 : 0)),
          updatedAt: Value(reviewedAt),
        ),
      );

      await (_database.update(
        _database.words,
      )..where((table) => table.id.equals(wordId))).write(
        WordsCompanion(
          appWrongCount: Value(word.appWrongCount + (isWrong ? 1 : 0)),
          appReviewCount: Value(word.appReviewCount + 1),
          lastWrongAt: Value(isWrong ? reviewedAt : word.lastWrongAt),
          updatedAt: Value(reviewedAt),
        ),
      );
    });

    return ReviewResult(nextDueAt: nextCard.due, newState: nextCard.state);
  }

  Future<Word?> _findWord(
    String normalizedWord, {
    bool includeDeleted = false,
  }) {
    final query = _database.select(_database.words)
      ..where((table) => table.normalizedWord.equals(normalizedWord));
    if (!includeDeleted) {
      query.where((table) => table.deletedAt.isNull());
    }
    return query.getSingleOrNull();
  }

  /// 软删除多个错词：只打时间标记，复习进度和收藏都保留。
  Future<void> deleteWords(Iterable<String> ids) async {
    final now = _nowUtc;
    for (final id in ids) {
      await (_database.update(_database.words)
            ..where((table) => table.id.equals(id)))
          .write(WordsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
    }
  }

  Future<void> restoreWord(String id) async {
    await (_database.update(
      _database.words,
    )..where((table) => table.id.equals(id))).write(
      WordsCompanion(deletedAt: const Value(null), updatedAt: Value(_nowUtc)),
    );
  }

  /// 回收站里的错词（最近 [days] 天删除的）。
  Future<List<WordListItem>> deletedWords({int days = 30}) async {
    final cutoff = _nowUtc.subtract(Duration(days: days));
    final rows =
        await (_database.select(_database.words)..where(
              (table) =>
                  table.deletedAt.isNotNull() &
                  table.deletedAt.isBiggerOrEqualValue(cutoff),
            ))
            .get();
    rows.sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));
    final senses = await _sensesByWord();
    final states = {
      for (final state
          in await _database.select(_database.wordReviewStates).get())
        state.wordId: state,
    };
    return [
      for (final row in rows)
        if (states[row.id] != null)
          WordListItem(
            word: row,
            state: states[row.id]!,
            senses: senses[row.id] ?? const [],
          ),
    ];
  }

  /// 彻底删除：调用方需要先删云端行并写删除记录。
  Future<void> hardDeleteWord(String id) async {
    await (_database.delete(
      _database.words,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<Word> _insertWord({
    required String word,
    required String normalizedWord,
    required String source,
    required String? externalWordId,
    required DictionaryEntry? dictionaryEntry,
    String note = '',
  }) async {
    final id = _uuid.v4();
    final cardId = await _nextCardId();
    final now = _nowUtc;

    await _database
        .into(_database.words)
        .insert(
          WordsCompanion.insert(
            id: id,
            normalizedWord: normalizedWord,
            word: word,
            cardId: cardId,
            source: Value(source),
            externalWordId: Value(externalWordId),
            phonetic: Value(dictionaryEntry?.phonetic ?? ''),
            audioUkUrl: Value(wordAudioUrl(word, uk: true)),
            audioUsUrl: Value(wordAudioUrl(word, uk: false)),
            translation: Value(dictionaryEntry?.translation ?? ''),
            definition: Value(dictionaryEntry?.definition ?? ''),
            tags: Value(dictionaryEntry?.tags ?? ''),
            note: Value(note),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    await _database
        .into(_database.wordReviewStates)
        .insert(
          WordReviewStatesCompanion.insert(
            wordId: id,
            cardId: cardId,
            state: const Value(1),
            step: const Value(0),
            dueAt: now,
            updatedAt: Value(now),
          ),
        );
    return (_database.select(
      _database.words,
    )..where((table) => table.id.equals(id))).getSingle();
  }

  Future<int> _nextCardId() async {
    var candidate = _clock().microsecondsSinceEpoch;
    while (true) {
      final existing = await (_database.select(
        _database.words,
      )..where((table) => table.cardId.equals(candidate))).getSingleOrNull();
      if (existing == null) return candidate;
      candidate++;
    }
  }

  Future<List<ReviewCardData>> _reviewQueueFor(
    StudySetting settings,
    DateTime nowUtc, {
    bool ignoreDailyLimit = false,
  }) async {
    if (settings.wordPlanMode == 'fixed' && !ignoreDailyLimit) {
      return _fixedPlanQueue(settings, nowUtc);
    }
    return _buildReviewQueue(
      settings,
      nowUtc,
      ignoreDailyLimit: ignoreDailyLimit,
    );
  }

  /// 固定每日计划：每天第一次计算时排好并保存当天名单，之后只背这份名单；
  /// 当天名单里的词按各自的「已有记录 + 未通过」循环重排，全部通过后当天锁定。
  ///
  /// 当天顺序：还没点过的词先按原名单顺序出现；需要再认识的词按上次出现时间
  /// 从早到晚排在后面，因此刚点过「不认识 / 模糊」的词会隔开一段再回来。
  Future<List<ReviewCardData>> _fixedPlanQueue(
    StudySetting settings,
    DateTime nowUtc,
  ) async {
    final day = _formatDate(_clock());
    final existingRows = await (_database.select(
      _database.dailyWordPlans,
    )..where((table) => table.day.equals(day))).get();
    var planIds = <String>[];
    if (existingRows.isEmpty) {
      final reviewed = await _reviewedTodayWordIds();
      final initial = await _buildReviewQueue(settings, nowUtc);
      final fresh = initial
          .where((card) => !reviewed.contains(card.word.id))
          .toList();
      if (fresh.isEmpty) return const [];
      planIds = fresh.map((card) => card.word.id).toList();
      await _database
          .into(_database.dailyWordPlans)
          .insert(
            DailyWordPlansCompanion.insert(
              day: day,
              wordIds: jsonEncode(planIds),
              createdAt: Value(_nowUtc),
            ),
            mode: InsertMode.insertOrReplace,
          );
    } else {
      try {
        final decoded = jsonDecode(existingRows.first.wordIds);
        if (decoded is List) {
          planIds = [
            for (final item in decoded)
              if (item != null && item.toString().isNotEmpty)
                item.toString(),
          ];
        }
      } catch (_) {
        planIds = const [];
      }
    }
    if (planIds.isEmpty) return const [];
    final progress = await _fixedPlanProgress();
    final remainingIds = planIds
        .where((id) => (progress[id]?.needed ?? 1) > 0)
        .toList();
    if (remainingIds.isEmpty) return const [];
    final planOrder = {
      for (var index = 0; index < planIds.length; index++) planIds[index]: index,
    };
    remainingIds.sort((left, right) {
      final leftProgress = progress[left];
      final rightProgress = progress[right];
      final leftSeen = leftProgress?.lastReviewedAt != null;
      final rightSeen = rightProgress?.lastReviewedAt != null;
      if (leftSeen != rightSeen) return leftSeen ? 1 : -1;
      if (leftSeen && rightSeen) {
        final byTime = leftProgress!.lastReviewedAt!.compareTo(
          rightProgress!.lastReviewedAt!,
        );
        if (byTime != 0) return byTime;
      }
      return (planOrder[left] ?? 0).compareTo(planOrder[right] ?? 0);
    });

    final errorRates = await _recentErrorRates();
    final senses = await _sensesByWord();
    final words = await (_database.select(_database.words)
          ..where(
            (table) =>
                table.id.isIn(remainingIds) & table.deletedAt.isNull(),
          ))
        .get();
    final states = await (_database.select(_database.wordReviewStates)
          ..where((table) => table.wordId.isIn(remainingIds)))
        .get();
    final wordById = {for (final word in words) word.id: word};
    final stateByWord = {for (final state in states) state.wordId: state};
    final result = <ReviewCardData>[];
    for (final id in remainingIds) {
      final word = wordById[id];
      final state = stateByWord[id];
      if (word == null || state == null) continue;
      result.add(
        ReviewCardData(
          word: word,
          state: state,
          recentErrorRate: errorRates[word.id] ?? 0,
          isNew: state.reviewCount == 0,
          senses: senses[word.id] ?? const [],
        ),
      );
    }
    return result;
  }

  Future<List<ReviewCardData>> _buildReviewQueue(
    StudySetting settings,
    DateTime nowUtc, {
    bool ignoreDailyLimit = false,
  }) async {
    final reviewedToday = await _reviewedTodayCount();
    final remainingByCount = settings.maxReviews - reviewedToday;
    if (!ignoreDailyLimit && remainingByCount <= 0) return const [];

    // 正常模式按今日剩余额度；「再背一组」按完整一组重新取词。
    var limit = ignoreDailyLimit
        ? max(10, settings.maxReviews)
        : remainingByCount;
    if (!ignoreDailyLimit && settings.planMode == 'time') {
      final averageSeconds = await _averageSecondsPerWord();
      final limitByTime = max(1, settings.wordMinutes * 60 ~/ averageSeconds);
      limit = min(limit, limitByTime);
    }

    final errorRates = await _recentErrorRates();
    final senses = await _sensesByWord();
    final joined = _database.select(_database.words).join([
      innerJoin(
        _database.wordReviewStates,
        _database.wordReviewStates.wordId.equalsExp(_database.words.id),
      ),
    ]);
    final dueRows =
        await (joined..where(
              _database.words.deletedAt.isNull() &
                  _database.wordReviewStates.reviewCount.isBiggerThanValue(0) &
                  _database.wordReviewStates.dueAt.isSmallerOrEqualValue(
                    nowUtc,
                  ),
            ))
            .get();
    final dueCards = dueRows
        .map(
          (row) => ReviewCardData(
            word: row.readTable(_database.words),
            state: row.readTable(_database.wordReviewStates),
            recentErrorRate: errorRates[row.readTable(_database.words).id] ?? 0,
            isNew: false,
            senses: senses[row.readTable(_database.words).id] ?? const [],
          ),
        )
        .toList();
    dueCards.sort((left, right) => _compareDueCards(left, right, nowUtc));

    final selected = dueCards.take(limit).toList();
    final remainingSlots = limit - selected.length;
    // 每天的新词额度要扣掉今天已经复习过的新词，避免反复补新词。
    final reviewedNewToday = await _reviewedNewTodayCount();
    final newQuota = max(0, settings.maxNewWords - reviewedNewToday);
    if (remainingSlots <= 0 || newQuota <= 0) {
      return _orderQueue(selected, settings);
    }

    final newJoined = _database.select(_database.words).join([
      innerJoin(
        _database.wordReviewStates,
        _database.wordReviewStates.wordId.equalsExp(_database.words.id),
      ),
    ]);
    final newRows =
        await (newJoined..where(
              _database.wordReviewStates.reviewCount.equals(0) &
                  _database.words.deletedAt.isNull(),
            ))
            .get();
    final newCards = newRows
        .map(
          (row) => ReviewCardData(
            word: row.readTable(_database.words),
            state: row.readTable(_database.wordReviewStates),
            recentErrorRate: errorRates[row.readTable(_database.words).id] ?? 0,
            isNew: true,
            senses: senses[row.readTable(_database.words).id] ?? const [],
          ),
        )
        .toList();
    newCards.sort((left, right) {
      final byShanbay = right.word.shanbayUnknownTotal.compareTo(
        left.word.shanbayUnknownTotal,
      );
      if (byShanbay != 0) return byShanbay;
      final leftWrong = left.word.lastWrongAt;
      final rightWrong = right.word.lastWrongAt;
      if (leftWrong != null && rightWrong != null) {
        final byDate = rightWrong.compareTo(leftWrong);
        if (byDate != 0) return byDate;
      } else if (leftWrong != null || rightWrong != null) {
        return leftWrong == null ? 1 : -1;
      }
      return left.word.word.compareTo(right.word.word);
    });

    selected.addAll(newCards.take(min(remainingSlots, newQuota)));
    return _orderQueue(selected, settings);
  }

  /// 按「背词顺序」把到期词和新词排成最终队列。
  List<ReviewCardData> _orderQueue(
    List<ReviewCardData> due,
    StudySetting settings,
  ) {
    final newCards = due.where((card) => card.isNew).toList();
    final dueCards = due.where((card) => !card.isNew).toList();
    switch (settings.newWordOrder) {
      case 'random':
        final combined = [...dueCards, ...newCards]..shuffle();
        return combined;
      case 'ratio':
        return _interleave(dueCards, newCards, settings);
      default:
        return [...dueCards, ...newCards];
    }
  }

  /// 按新词占比把新词均匀插进到期词里。
  List<ReviewCardData> _interleave(
    List<ReviewCardData> due,
    List<ReviewCardData> news,
    StudySetting settings,
  ) {
    if (news.isEmpty) return due;
    if (due.isEmpty) return news;
    final ratio = settings.maxReviews <= 0
        ? 0.2
        : settings.maxNewWords / settings.maxReviews;
    final step = ratio <= 0 ? due.length + 1 : (1 / ratio).round().clamp(2, 20);
    final result = <ReviewCardData>[];
    var dueIndex = 0;
    var newIndex = 0;
    while (dueIndex < due.length || newIndex < news.length) {
      for (var i = 0; i < step - 1 && dueIndex < due.length; i++) {
        result.add(due[dueIndex++]);
      }
      if (newIndex < news.length) {
        result.add(news[newIndex++]);
      } else {
        while (dueIndex < due.length) {
          result.add(due[dueIndex++]);
        }
      }
      if (dueIndex >= due.length) {
        while (newIndex < news.length) {
          result.add(news[newIndex++]);
        }
      }
    }
    return result;
  }

  int _compareDueCards(
    ReviewCardData left,
    ReviewCardData right,
    DateTime nowUtc,
  ) {
    final leftRank = _statePriority(left.state.state);
    final rightRank = _statePriority(right.state.state);
    if (leftRank != rightRank) return leftRank.compareTo(rightRank);

    final leftOverdue = nowUtc.difference(left.state.dueAt).inMinutes;
    final rightOverdue = nowUtc.difference(right.state.dueAt).inMinutes;
    if (leftOverdue != rightOverdue) return rightOverdue.compareTo(leftOverdue);

    final byRecentError = right.recentErrorRate.compareTo(left.recentErrorRate);
    if (byRecentError != 0) return byRecentError;

    final byShanbay = right.word.shanbayUnknownTotal.compareTo(
      left.word.shanbayUnknownTotal,
    );
    if (byShanbay != 0) return byShanbay;

    return left.state.dueAt.compareTo(right.state.dueAt);
  }

  int _statePriority(int state) {
    return state == fsrs.State.review.value ? 1 : 0;
  }

  Future<int> _reviewedTodayCount() async {
    final localNow = _clock();
    final startUtc = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
    ).toUtc();
    final events = await (_database.select(
      _database.reviewEvents,
    )..where((table) => table.reviewedAt.isBiggerOrEqualValue(startUtc))).get();
    return events.map((event) => event.wordId).toSet().length;
  }

  /// 今天第一次被复习的词数（这些词在昨天及以前没有任何复习记录）。
  Future<int> _reviewedNewTodayCount() async {
    final localNow = _clock();
    final startUtc = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
    ).toUtc();
    final todayEvents =
        await (_database.select(_database.reviewEvents)..where(
              (table) => table.reviewedAt.isBiggerOrEqualValue(startUtc),
            ))
            .get();
    if (todayEvents.isEmpty) return 0;
    final ids = todayEvents.map((event) => event.wordId).toSet().toList();
    final priorEvents =
        await (_database.select(_database.reviewEvents)..where(
              (table) =>
                  table.reviewedAt.isSmallerThanValue(startUtc) &
                  table.wordId.isIn(ids),
            ))
            .get();
    final hadPrior = priorEvents.map((event) => event.wordId).toSet();
    return ids.length - hadPrior.length;
  }

  Future<int> _averageSecondsPerWord() async {
    final events =
        await (_database.select(_database.reviewEvents)
              ..where((table) => table.durationMs.isNotNull())
              ..orderBy([(table) => OrderingTerm.desc(table.reviewedAt)])
              ..limit(100))
            .get();
    if (events.isEmpty) return _defaultSecondsPerWord;

    final totalMilliseconds = events.fold<int>(
      0,
      (sum, event) => sum + (event.durationMs ?? 0),
    );
    final average = totalMilliseconds / events.length / 1000;
    return average.round().clamp(5, 120).toInt();
  }

  Future<Map<String, double>> _recentErrorRates() async {
    final events = await (_database.select(
      _database.reviewEvents,
    )..orderBy([(table) => OrderingTerm.desc(table.reviewedAt)])).get();

    final counts = <String, int>{};
    final wrongs = <String, int>{};
    for (final event in events) {
      final count = counts[event.wordId] ?? 0;
      if (count >= _recentReviewLimit) continue;
      counts[event.wordId] = count + 1;
      if (event.rating == fsrs.Rating.again.value) {
        wrongs[event.wordId] = (wrongs[event.wordId] ?? 0) + 1;
      }
    }

    return {
      for (final entry in counts.entries)
        entry.key: (wrongs[entry.key] ?? 0) / entry.value,
    };
  }

  static String? _readField(CsvRow row, List<String> aliases) {
    for (final alias in aliases) {
      final value = row[alias];
      if (value != null) return value.toString();
    }
    return null;
  }

  static String? _emptyToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static int? _maxNullable(int? first, int? second) {
    if (first == null) return second;
    if (second == null) return first;
    return first > second ? first : second;
  }

  static String _formatDate(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
