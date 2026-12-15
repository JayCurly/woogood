import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'app_database.dart';

/// 客观题类型。
///
/// 与考试对应关系（见 `docs/reading-types.md`）：
/// - 四六级：仔细阅读（reading）、选词填空（bankedCloze）、长篇阅读（matching）
/// - 考研一：阅读理解（reading）、完形填空（cloze）、七选五（newType）
/// - 考研二：阅读理解（reading）、完形填空（cloze）、多项对应（newType）
enum ExerciseType {
  reading('reading', '阅读理解'),
  cloze('cloze', '完形填空'),
  bankedCloze('banked', '选词填空'),
  matching('matching', '长篇阅读'),
  newType('newtype', '新题型');

  const ExerciseType(this.id, this.label);

  final String id;
  final String label;

  static ExerciseType byId(String? id) {
    return values.firstWhere(
      (type) => type.id == id,
      orElse: () => ExerciseType.reading,
    );
  }
}

/// 选词填空的词库存在正文末尾，用这个标记分隔，避免改数据库结构。
const wordBankMarker = '\n\n[[BANK]]';

/// 全文翻译也存在正文末尾，答完题后才展示。
const translationMarker = '\n\n[[ZH]]';

/// 拆开正文、词库和翻译。
class ArticleBody {
  const ArticleBody({
    required this.body,
    this.bank = const {},
    this.translations = const [],
  });

  final String body;
  final Map<String, String> bank;
  final List<String> translations;
}

ArticleBody parseArticleBody(String raw) {
  var rest = raw;
  var bank = const <String, String>{};
  var translations = const <String>[];

  final zhIndex = rest.indexOf(translationMarker);
  if (zhIndex >= 0) {
    final payload = rest.substring(zhIndex + translationMarker.length).trim();
    rest = rest.substring(0, zhIndex);
    translations = _decodeTranslations(payload);
  }

  final bankIndex = rest.indexOf(wordBankMarker);
  if (bankIndex >= 0) {
    final payload = rest.substring(bankIndex + wordBankMarker.length).trim();
    rest = rest.substring(0, bankIndex);
    bank = _decodeBank(payload);
  }

  return ArticleBody(body: rest, bank: bank, translations: translations);
}

Map<String, String> _decodeBank(String payload) {
  try {
    final decoded = jsonDecode(payload);
    if (decoded is Map) {
      final bank = <String, String>{};
      for (final entry in decoded.entries) {
        bank[entry.key.toString()] = entry.value.toString();
      }
      return bank;
    }
  } on FormatException {
    // 词库坏了就当没有，正文照常显示。
  }
  return const {};
}

List<String> _decodeTranslations(String payload) {
  try {
    final decoded = jsonDecode(payload);
    if (decoded is List) {
      return [
        for (final item in decoded)
          if (item is String && item.trim().isNotEmpty) item.trim(),
      ];
    }
  } on FormatException {
    // 翻译坏了就当作没有。
  }
  return const [];
}

/// 按空行切段；模型偶尔只用一个换行分段，这时退化为按行切。
List<String> splitParagraphs(String body) {
  List<String> split(RegExp pattern) => body
      .split(pattern)
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();

  final paragraphs = split(RegExp(r'\n\s*\n'));
  if (paragraphs.length > 1) return paragraphs;
  final lines = split(RegExp(r'\n'));
  return lines.length > 1 ? lines : paragraphs;
}

/// 段落文本和它在全文里的起始偏移，用来把段落批注映射回全文。
class ParagraphSpan {
  const ParagraphSpan({required this.text, required this.start});

  final String text;
  final int start;
}

List<ParagraphSpan> splitParagraphSpans(String body) {
  final spans = <ParagraphSpan>[];

  void addSpan(String raw, int offset) {
    final text = raw.trim();
    if (text.isEmpty) return;
    final leading = raw.indexOf(text);
    spans.add(
      ParagraphSpan(
        text: text,
        start: offset + (leading < 0 ? 0 : leading),
      ),
    );
  }

  var cursor = 0;
  for (final match in RegExp(r'\n\s*\n').allMatches(body)) {
    addSpan(body.substring(cursor, match.start), cursor);
    cursor = match.end;
  }
  addSpan(body.substring(cursor), cursor);
  if (spans.length > 1) return spans;

  spans.clear();
  cursor = 0;
  for (final match in RegExp(r'\n').allMatches(body)) {
    addSpan(body.substring(cursor, match.start), cursor);
    cursor = match.end;
  }
  addSpan(body.substring(cursor), cursor);
  return spans;
}

class ReadingQuestion {
  const ReadingQuestion({
    required this.id,
    required this.orderIndex,
    required this.type,
    required this.stem,
    required this.options,
    required this.answerIndex,
    required this.evidence,
    required this.explanation,
  });

  final String id;
  final int orderIndex;
  final String type;
  final String stem;
  final List<String> options;
  final int answerIndex;
  final String evidence;
  final String explanation;

  String get answerLetter => String.fromCharCode(65 + answerIndex);
}

class ReadingArticle {
  const ReadingArticle({
    required this.id,
    required this.exerciseType,
    required this.title,
    required this.body,
    required this.instructions,
    required this.sourceName,
    required this.wordCount,
    required this.createdAt,
    required this.questions,
    this.levelId = '',
  });

  final String id;
  final ExerciseType exerciseType;

  /// 生成时的难度 id；旧文章为空字符串。
  final String levelId;
  final String title;
  final String body;
  final String instructions;
  final String sourceName;
  final int wordCount;
  final DateTime createdAt;
  final List<ReadingQuestion> questions;
}

class ReadingResult {
  const ReadingResult({
    required this.correct,
    required this.total,
    required this.answers,
  });

  final int correct;
  final int total;
  final List<int> answers;
}

/// 一次已经提交过的作答，用来在重开页面时恢复。
class ReadingAttemptRecord {
  const ReadingAttemptRecord({
    required this.answers,
    required this.correct,
    required this.total,
    required this.durationMs,
    required this.createdAt,
  });

  final List<int> answers;
  final int correct;
  final int total;
  final int durationMs;
  final DateTime createdAt;
}

/// 文章与题目的生成、读取和答题记录。
class ReadingRepository {
  ReadingRepository({required AppDatabase database, Uuid? uuid})
    : _db = database,
      _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<ReadingArticle?> latestArticle({ExerciseType? type}) async {
    final query = _db.select(_db.articles)
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
      ..limit(1);
    if (type != null) {
      query.where((table) => table.exerciseType.equals(type.id));
    }
    final row = await query.getSingleOrNull();
    return row == null ? null : _withQuestions(row);
  }

  Future<ReadingArticle> articleById(String id) async {
    final row = await (_db.select(
      _db.articles,
    )..where((table) => table.id.equals(id))).getSingle();
    return _withQuestions(row);
  }

  Future<List<ReadingArticle>> recentArticles({
    int limit = 20,
    ExerciseType? type,
  }) async {
    final query = _db.select(_db.articles)
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
      ..limit(limit);
    if (type != null) {
      query.where((table) => table.exerciseType.equals(type.id));
    }
    final rows = await query.get();
    return [for (final row in rows) await _withQuestions(row)];
  }

  Future<ReadingArticle> _withQuestions(Article row) async {
    final questionRows =
        await (_db.select(_db.articleQuestions)
              ..where((table) => table.articleId.equals(row.id))
              ..orderBy([(table) => OrderingTerm.asc(table.orderIndex)]))
            .get();

    return ReadingArticle(
      id: row.id,
      exerciseType: ExerciseType.byId(row.exerciseType),
      levelId: row.level,
      title: row.title,
      body: row.body,
      instructions: row.instructions,
      sourceName: row.sourceName,
      wordCount: row.wordCount,
      createdAt: row.createdAt,
      questions: [
        for (final question in questionRows)
          ReadingQuestion(
            id: question.id,
            orderIndex: question.orderIndex,
            type: question.type,
            stem: question.stem,
            options: _optionsOf(question),
            answerIndex: question.answerIndex,
            evidence: question.evidence,
            explanation: question.explanation,
          ),
      ],
    );
  }

  List<String> _optionsOf(ArticleQuestion question) {
    final raw = question.optionsJson;
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded.map((item) => item.toString()).toList();
        }
      } on FormatException {
        // 退回四选项
      }
    }
    return [
      question.optionA,
      question.optionB,
      question.optionC,
      question.optionD,
    ];
  }

  Future<void> saveAttempt({
    required String articleId,
    required List<int> answers,
    required int correct,
    required int total,
    required int durationMs,
  }) async {
    await _db
        .into(_db.readingAttempts)
        .insert(
          ReadingAttemptsCompanion.insert(
            id: _uuid.v4(),
            articleId: articleId,
            answersJson: Value(jsonEncode(answers)),
            correctCount: Value(correct),
            totalCount: Value(total),
            durationMs: Value(durationMs),
            createdAt: Value(DateTime.now().toUtc()),
          ),
        );
  }

  /// 只改正文（用于补翻译），不新建文章。
  Future<void> updateBody(String articleId, String body) async {
    await (_db.update(
      _db.articles,
    )..where((table) => table.id.equals(articleId))).write(
      ArticlesCompanion(
        body: Value(body),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  /// 最近一次提交过的作答；没有则返回 null。
  Future<ReadingAttemptRecord?> latestAttempt(String articleId) async {
    final row =
        await (_db.select(_db.readingAttempts)
              ..where((table) => table.articleId.equals(articleId))
              ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    List<int> answers;
    try {
      final decoded = jsonDecode(row.answersJson);
      answers = decoded is List
          ? [
              for (final item in decoded)
                if (item is num) item.toInt(),
            ]
          : const [];
    } on FormatException {
      answers = const [];
    }
    return ReadingAttemptRecord(
      answers: answers,
      correct: row.correctCount,
      total: row.totalCount,
      durationMs: row.durationMs ?? 0,
      createdAt: row.createdAt,
    );
  }
}
