import 'package:drift/drift.dart';

import 'app_database.dart';

/// 一篇每日外刊（新闻或故事）。
class ExternalPost {
  const ExternalPost({
    required this.id,
    required this.day,
    required this.kind,
    required this.title,
    required this.summary,
    required this.body,
    required this.wordCount,
    required this.source,
    required this.sortOrder,
    required this.createdAt,
    this.readAt,
    this.tag = '',
    this.vocab = '',
    this.sourceUrl = '',
    this.sourceTitle = '',
    this.sourceFingerprint = '',
  });

  final String id;
  final String day;
  final String kind;
  final String title;
  final String summary;
  final String body;
  final int wordCount;
  final String source;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime? readAt;
  final String tag;
  final String vocab;
  final String sourceUrl;
  final String sourceTitle;
  final String sourceFingerprint;

  bool get isNews => kind == 'news';
  bool get isRead => readAt != null;
  String get kindLabel => isNews ? '新闻' : '栏目';
  String get tagLabel {
    if (tag.trim().isNotEmpty) return tag.trim();
    return isNews ? 'NEWS' : 'STORY';
  }
}

class DailyPostRepository {
  DailyPostRepository({required AppDatabase database}) : _db = database;

  final AppDatabase _db;

  Future<List<ExternalPost>> recent({int days = 7}) async {
    final start = _day(DateTime.now().subtract(Duration(days: days - 1)));
    final rows =
        await (_db.select(_db.dailyPosts)
              ..where((table) => table.day.isBiggerOrEqualValue(start))
              ..orderBy([
                (table) => OrderingTerm.desc(table.day),
                (table) => OrderingTerm.asc(table.sortOrder),
              ]))
            .get();
    return rows.map(_map).toList();
  }

  Future<ExternalPost?> byId(String id) async {
    final row = await (_db.select(
      _db.dailyPosts,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  Future<void> markRead(String id) async {
    await (_db.update(_db.dailyPosts)..where((t) => t.id.equals(id))).write(
      DailyPostsCompanion(readAt: Value(DateTime.now().toUtc())),
    );
  }

  Future<void> deleteById(String id) async {
    await (_db.delete(_db.dailyPosts)..where((t) => t.id.equals(id))).go();
  }

  /// 删除窗口内云端已经不存在（被发布者删掉）的本地缓存。
  Future<void> removeMissingSince(DateTime day, Set<String> keepIds) async {
    final start = _day(day);
    final rows = await (_db.select(_db.dailyPosts)
          ..where((t) => t.day.isBiggerOrEqualValue(start)))
        .get();
    for (final row in rows) {
      if (!keepIds.contains(row.id)) {
        await (_db.delete(_db.dailyPosts)..where((t) => t.id.equals(row.id)))
            .go();
      }
    }
  }

  /// 云端数据落本地；同一天的同一篇按 id 覆盖，阅读标记保留。
  Future<void> upsertRemote(List<Map<String, dynamic>> rows) async {
    for (final row in rows) {
      final id = (row['id'] ?? '').toString();
      if (id.isEmpty) continue;
      await _db
          .into(_db.dailyPosts)
          .insertOnConflictUpdate(
            DailyPostsCompanion.insert(
              id: id,
              day: (row['day'] ?? '').toString(),
              kind: (row['kind'] ?? 'news').toString(),
              title: (row['title'] ?? '').toString(),
              summary: Value((row['summary'] ?? '').toString()),
              body: (row['body'] ?? '').toString(),
              wordCount: Value(_int(row['word_count'])),
              source: Value((row['source'] ?? '').toString()),
              sortOrder: Value(_int(row['sort_order'])),
              tag: Value((row['tag'] ?? '').toString()),
              vocab: Value((row['vocab'] ?? '').toString()),
              sourceUrl: Value((row['source_url'] ?? '').toString()),
              sourceTitle: Value((row['source_title'] ?? '').toString()),
              sourceFingerprint: Value(
                (row['source_fingerprint'] ?? '').toString(),
              ),
              createdAt: Value(
                _date(row['created_at']) ?? DateTime.now().toUtc(),
              ),
            ),
          );
    }
  }

  ExternalPost _map(DailyPost row) => ExternalPost(
    id: row.id,
    day: row.day,
    kind: row.kind,
    title: row.title,
    summary: row.summary,
    body: row.body,
    wordCount: row.wordCount,
    source: row.source,
    sortOrder: row.sortOrder,
    createdAt: row.createdAt,
    readAt: row.readAt,
    tag: row.tag,
    vocab: row.vocab,
    sourceUrl: row.sourceUrl,
    sourceTitle: row.sourceTitle,
    sourceFingerprint: row.sourceFingerprint,
  );

  static int _int(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _date(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toUtc();
  }

  static String _day(DateTime value) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)}';
  }
}
