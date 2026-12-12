import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'app_database.dart';

class WritingPhrase {
  const WritingPhrase({
    required this.english,
    required this.chinese,
    required this.note,
  });

  final String english;
  final String chinese;
  final String note;
}

class WritingLesson {
  const WritingLesson({
    required this.id,
    required this.topic,
    required this.promptCn,
    required this.essay,
    required this.phrases,
    required this.tips,
    required this.createdAt,
  });

  final String id;
  final String topic;
  final String promptCn;
  final String essay;
  final List<WritingPhrase> phrases;
  final List<String> tips;
  final DateTime createdAt;

  int get wordCount => RegExp(r"[A-Za-z][A-Za-z'-]*").allMatches(essay).length;
}

/// ???????????
class WritingRepository {
  WritingRepository({required AppDatabase database, Uuid? uuid})
    : _db = database,
      _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<WritingLesson?> latest() async {
    final row =
        await (_db.select(_db.writingSessions)
              ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  Future<List<WritingLesson>> recent({int limit = 20}) async {
    final rows =
        await (_db.select(_db.writingSessions)
              ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
              ..limit(limit))
            .get();
    return rows.map(_toModel).toList();
  }

  WritingLesson _toModel(WritingSession row) {
    final phrases = <WritingPhrase>[];
    for (final item in _decodeList(row.phrasesJson)) {
      if (item is! Map) continue;
      phrases.add(
        WritingPhrase(
          english: (item['en'] ?? '').toString().trim(),
          chinese: (item['zh'] ?? '').toString().trim(),
          note: (item['note'] ?? '').toString().trim(),
        ),
      );
    }

    return WritingLesson(
      id: row.id,
      topic: row.topic,
      promptCn: row.promptCn,
      essay: row.essay,
      phrases: phrases.where((phrase) => phrase.english.isNotEmpty).toList(),
      tips: _decodeList(row.tipsJson).map((tip) => tip.toString()).toList(),
      createdAt: row.createdAt,
    );
  }

  List<Object?> _decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is List ? decoded : const [];
    } on FormatException {
      return const [];
    }
  }

  Future<WritingLesson> save({
    required String topic,
    required String promptCn,
    required String essay,
    required List<WritingPhrase> phrases,
    required List<String> tips,
    required String generatedBy,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.writingSessions)
        .insert(
          WritingSessionsCompanion.insert(
            id: id,
            topic: topic,
            promptCn: promptCn,
            essay: essay,
            phrasesJson: Value(
              jsonEncode([
                for (final phrase in phrases)
                  {
                    'en': phrase.english,
                    'zh': phrase.chinese,
                    'note': phrase.note,
                  },
              ]),
            ),
            tipsJson: Value(jsonEncode(tips)),
            generatedBy: Value(generatedBy),
            createdAt: Value(now),
          ),
        );
    return WritingLesson(
      id: id,
      topic: topic,
      promptCn: promptCn,
      essay: essay,
      phrases: phrases,
      tips: tips,
      createdAt: now,
    );
  }
}
