import 'package:fsrs/fsrs.dart' as fsrs;

import 'app_database.dart';
import 'shanbay_definitions.dart';

class ShanbayImportRow {
  const ShanbayImportRow({
    required this.lineNumber,
    required this.word,
    required this.normalizedWord,
    required this.sourceDate,
    required this.unknownCount,
    required this.reportedCumulative,
    required this.externalWordId,
    required this.bookName,
  });

  final int lineNumber;
  final String word;
  final String normalizedWord;
  final String sourceDate;
  final int unknownCount;
  final int? reportedCumulative;
  final String? externalWordId;
  final String bookName;
}

class ImportPreview {
  const ImportPreview({
    required this.fileName,
    required this.rows,
    required this.errors,
  });

  final String fileName;
  final List<ShanbayImportRow> rows;
  final List<String> errors;

  bool get isValid => rows.isNotEmpty;
}

class ImportResult {
  const ImportResult({
    required this.rowsRead,
    required this.wordsCreated,
    required this.recordsChanged,
    required this.rowsSkipped,
  });

  final int rowsRead;
  final int wordsCreated;
  final int recordsChanged;
  final int rowsSkipped;
}

class WordListItem {
  const WordListItem({
    required this.word,
    required this.state,
    required this.senses,
  });

  final Word word;
  final WordReviewState state;
  final List<SenseLine> senses;

  /// 优先显示扇贝中文释义，其次退回离线词库。
  String get summary {
    final cn = senses.where((sense) => sense.language == 'cn').toList();
    if (cn.isNotEmpty) {
      return cn.map((sense) => sense.display).join('；');
    }
    return word.translation;
  }
}

class ReviewCardData {
  const ReviewCardData({
    required this.word,
    required this.state,
    required this.recentErrorRate,
    required this.isNew,
    required this.senses,
  });

  final Word word;
  final WordReviewState state;
  final double recentErrorRate;
  final bool isNew;
  final List<SenseLine> senses;

  List<SenseLine> get chineseSenses =>
      senses.where((sense) => sense.language == 'cn').toList();

  List<SenseLine> get englishSenses =>
      senses.where((sense) => sense.language != 'cn').toList();

  String get phonetic =>
      word.phoneticUk.isNotEmpty ? word.phoneticUk : word.phonetic;
}

class ReviewResult {
  const ReviewResult({required this.nextDueAt, required this.newState});

  final DateTime nextDueAt;
  final fsrs.State newState;
}

class DailyReviewStat {
  const DailyReviewStat({
    required this.day,
    required this.reviewed,
    required this.again,
    required this.hard,
    required this.good,
  });

  final DateTime day;
  final int reviewed;
  final int again;
  final int hard;
  final int good;

  int get wrong => again;

  /// 正确率只统计「认识」，模糊不算正确。
  double get accuracy => reviewed == 0 ? 0 : good / reviewed;
}

class TopWordStat {
  const TopWordStat({
    required this.word,
    required this.appWrong,
    required this.shanbayUnknown,
  });

  final String word;
  final int appWrong;
  final int shanbayUnknown;

  int get weight => appWrong + shanbayUnknown;
}

class StatisticsData {
  const StatisticsData({
    required this.days,
    required this.topWords,
    required this.totalWords,
    required this.learnedWords,
    required this.totalReviews,
    required this.totalWrong,
    required this.streakDays,
    required this.activeDays,
    required this.againCount,
    required this.hardCount,
    required this.goodCount,
  });

  final List<DailyReviewStat> days;
  final List<TopWordStat> topWords;
  final int totalWords;
  final int learnedWords;
  final int totalReviews;
  final int totalWrong;
  final int streakDays;
  final int activeDays;

  /// 三档评价的次数：不认识 / 模糊 / 认识。
  /// 历史数据里的「简单」并入「认识」，避免旧记录导致比例缺失。
  final int againCount;
  final int hardCount;
  final int goodCount;

  int get ratingTotal => againCount + hardCount + goodCount;

  double get accuracy => ratingTotal == 0 ? 0 : goodCount / ratingTotal;

  bool get isEmpty => totalReviews == 0;
}

class TodaySummary {
  const TodaySummary({
    required this.totalWords,
    required this.dueWords,
    required this.newWords,
    required this.reviewedToday,
    required this.plannedWords,
    required this.plannedNewWords,
    required this.actualNewWords,
    required this.reviewedNewWords,
    required this.estimatedMinutes,
    required this.reviewEnabled,
    required this.readingEnabled,
    required this.wordMinutes,
    required this.dailyMinutes,
  });

  final int totalWords;
  final int dueWords;
  final int newWords;
  final int reviewedToday;
  final int plannedWords;

  /// 当前剩余队列里还有几个新词。
  final int plannedNewWords;

  /// 今天实际安排的新词：已复习的新词 + 剩余队列里的新词。
  final int actualNewWords;

  /// 今天已经复习过的新词数。
  final int reviewedNewWords;

  final int estimatedMinutes;
  final bool reviewEnabled;
  final bool readingEnabled;
  final int wordMinutes;
  final int dailyMinutes;

  bool get isWordPlanFinished => plannedWords == 0;
}

/// 某一天各栏目的使用时长（只存本机）。
class DailyUsageEntry {
  const DailyUsageEntry({
    required this.day,
    this.wordsSeconds = 0,
    this.practiceSeconds = 0,
    this.externalSeconds = 0,
    this.forumSeconds = 0,
  });

  final DateTime day;
  final int wordsSeconds;
  final int practiceSeconds;
  final int externalSeconds;
  final int forumSeconds;

  int get totalSeconds =>
      wordsSeconds + practiceSeconds + externalSeconds + forumSeconds;

  int get wordsMinutes => (wordsSeconds / 60).round();
  int get practiceMinutes => (practiceSeconds / 60).round();
  int get externalMinutes => (externalSeconds / 60).round();
  int get forumMinutes => (forumSeconds / 60).round();
  int get totalMinutes => (totalSeconds / 60).round();
}
