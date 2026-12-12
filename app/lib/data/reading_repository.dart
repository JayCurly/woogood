import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'app_database.dart';

/// 客观题类型。
enum ExerciseType {
  reading('reading', '阅读理解'),
  cloze('cloze', '完形填空'),
  newType('newtype', '七选五');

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
  });

  final String id;
  final ExerciseType exerciseType;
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
}
