import 'dart:convert';

import 'package:drift/drift.dart';

import 'app_database.dart';

/// 收藏内容的类型。
enum FavoriteKind {
  word('word', '单词'),
  phrase('phrase', '句子/短语'),
  sentence('sentence', '句子/短语'),
  article('article', '文章'),
  question('question', '练习');

  const FavoriteKind(this.id, this.label);

  final String id;
  final String label;

  static FavoriteKind byId(String id) {
    return values.firstWhere(
      (kind) => kind.id == id,
      orElse: () => FavoriteKind.word,
    );
  }
}

/// 一次收藏动作需要的信息，由各个页面在点击收藏时构造。
class FavoriteDraft {
  const FavoriteDraft({
    required this.kind,
    required this.refId,
    required this.title,
    this.subtitle = '',
    this.content = '',
    this.extra = const {},
  });

  final FavoriteKind kind;
  final String refId;
  final String title;
  final String subtitle;
  final String content;
  final Map<String, Object?> extra;
}

class FavoriteItem {
  const FavoriteItem({
    required this.id,
    required this.kind,
    required this.refId,
    required this.title,
    required this.subtitle,
    required this.content,
    required this.note,
    required this.extra,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final FavoriteKind kind;
  final String refId;
  final String title;
  final String subtitle;
  final String content;
  final String note;
  final Map<String, Object?> extra;
  final DateTime createdAt;
  final DateTime? updatedAt;

  String get key => '${kind.id}:$refId';

  FavoriteItem withSubtitle(String value) {
    return FavoriteItem(
      id: id,
      kind: kind,
      refId: refId,
      title: title,
      subtitle: value,
      content: content,
      note: note,
      extra: extra,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// 收藏夹读写。删除采用软删除，保证云同步能把删除动作带到另一台设备。
///
/// 记录 id 由「类型 + 来源编号」拼成：电脑和手机收藏同一内容会生成同一个 id，
/// 同步时自然合并成一条，不会出现重复。
class FavoritesRepository {
  FavoritesRepository({required AppDatabase database}) : _db = database;

  final AppDatabase _db;

  Future<List<FavoriteItem>> list({FavoriteKind? kind}) async {
    final query = _db.select(_db.favorites)
      ..where((table) => table.isDeleted.equals(0))
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)]);
    if (kind != null) {
      query.where((table) => table.kind.equals(kind.id));
    }
    final rows = await query.get();
    final items = rows.map(_toModel).toList();

    // 单词收藏一律显示音标：无论来自扇贝、阅读批注还是手动添加，
    // 都从单词表里取当前音标，而不是依赖收藏时写死的副标题。
    final wordIds = [
      for (final row in rows)
        if (row.kind == FavoriteKind.word.id) row.refId,
    ];
    if (wordIds.isEmpty) return items;

    final wordRows = await (_db.select(
      _db.words,
    )..where((table) => table.id.isIn(wordIds))).get();
    final phonetics = <String, String>{};
    for (final word in wordRows) {
      final phonetic = word.phoneticUk.isNotEmpty
          ? word.phoneticUk
          : word.phonetic;
      if (phonetic.isNotEmpty) phonetics[word.id] = phonetic;
    }
    if (phonetics.isEmpty) return items;

    return [
      for (final item in items)
        if (item.kind == FavoriteKind.word && phonetics[item.refId] != null)
          item.withSubtitle(phonetics[item.refId]!)
        else
          item,
    ];
  }

  Future<FavoriteItem?> find(FavoriteKind kind, String refId) async {
    final row =
        await (_db.select(_db.favorites)..where(
              (table) => table.kind.equals(kind.id) & table.refId.equals(refId),
            ))
            .getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  /// 已收藏则取消，未收藏则新增。返回 true 表示现在是收藏状态。
  Future<bool> toggle(FavoriteDraft draft) async {
    final row =
        await (_db.select(_db.favorites)..where(
              (table) =>
                  table.kind.equals(draft.kind.id) &
                  table.refId.equals(draft.refId),
            ))
            .getSingleOrNull();
    final now = DateTime.now().toUtc();
    final extraJson = draft.extra.isEmpty ? null : jsonEncode(draft.extra);

    if (row == null) {
      await _db
          .into(_db.favorites)
          .insert(
            FavoritesCompanion.insert(
              id: '${draft.kind.id}:${draft.refId}',
              kind: draft.kind.id,
              refId: draft.refId,
              title: draft.title,
              subtitle: Value(draft.subtitle),
              content: Value(draft.content),
              extraJson: Value(extraJson),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      return true;
    }

    final nowDeleted = row.isDeleted == 0;
    await (_db.update(
      _db.favorites,
    )..where((table) => table.id.equals(row.id))).write(
      FavoritesCompanion(
        title: Value(draft.title),
        subtitle: Value(draft.subtitle),
        content: Value(draft.content),
        extraJson: Value(extraJson),
        isDeleted: Value(nowDeleted ? 1 : 0),
        updatedAt: Value(now),
      ),
    );
    return !nowDeleted;
  }

  /// 只添加/恢复收藏，不会因为已存在而取消。
  Future<void> add(FavoriteDraft draft) async {
    final row =
        await (_db.select(_db.favorites)..where(
              (table) =>
                  table.kind.equals(draft.kind.id) &
                  table.refId.equals(draft.refId),
            ))
            .getSingleOrNull();
    final now = DateTime.now().toUtc();
    final extraJson = draft.extra.isEmpty ? null : jsonEncode(draft.extra);
    if (row == null) {
      await _db
          .into(_db.favorites)
          .insert(
            FavoritesCompanion.insert(
              id: '${draft.kind.id}:${draft.refId}',
              kind: draft.kind.id,
              refId: draft.refId,
              title: draft.title,
              subtitle: Value(draft.subtitle),
              content: Value(draft.content),
              extraJson: Value(extraJson),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      return;
    }
    await (_db.update(
      _db.favorites,
    )..where((table) => table.id.equals(row.id))).write(
      FavoritesCompanion(
        title: Value(draft.title),
        subtitle: Value(draft.subtitle),
        content: Value(draft.content),
        extraJson: Value(extraJson),
        isDeleted: const Value(0),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> remove(String id) async {
    await (_db.update(
      _db.favorites,
    )..where((table) => table.id.equals(id))).write(
      FavoritesCompanion(
        isDeleted: const Value(1),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  /// 回收站：最近 [days] 天移除的收藏。
  Future<List<FavoriteItem>> deleted({int days = 30}) async {
    final cutoff = DateTime.now().toUtc().subtract(Duration(days: days));
    final rows =
        await (_db.select(_db.favorites)..where(
              (table) =>
                  table.isDeleted.equals(1) &
                  table.updatedAt.isBiggerOrEqualValue(cutoff),
            ))
            .get();
    rows.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return rows.map(_toModel).toList();
  }

  Future<void> restore(String id) async {
    await (_db.update(
      _db.favorites,
    )..where((table) => table.id.equals(id))).write(
      FavoritesCompanion(
        isDeleted: const Value(0),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  /// 彻底删除：调用方需要先删云端行并写删除记录。
  Future<void> hardDelete(String id) async {
    await (_db.delete(
      _db.favorites,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<void> updateNote(String id, String note) async {
    await (_db.update(
      _db.favorites,
    )..where((table) => table.id.equals(id))).write(
      FavoritesCompanion(
        note: Value(note),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  FavoriteItem _toModel(Favorite row) {
    var extra = <String, Object?>{};
    final raw = row.extraJson;
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          extra = decoded.map((key, value) => MapEntry(key.toString(), value));
        }
      } on FormatException {
        // 快照损坏时按无附加信息处理，不影响阅读正文。
      }
    }
    return FavoriteItem(
      id: row.id,
      kind: FavoriteKind.byId(row.kind),
      refId: row.refId,
      title: row.title,
      subtitle: row.subtitle,
      content: row.content,
      note: row.note,
      extra: extra,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
