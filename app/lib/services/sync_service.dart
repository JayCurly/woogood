import 'dart:async';

import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/app_database.dart';
import '../data/sync_tables.dart';

class SyncReport {
  const SyncReport({
    required this.pushed,
    required this.pulled,
    required this.finishedAt,
  });

  final int pushed;
  final int pulled;
  final DateTime finishedAt;
}

/// 云同步：先推送本地变更，再拉取远端变更。
///
/// 冲突策略为“后写入者优先”：两端都以自己写入时的 updated_at 为准，
/// 拉取时按主键覆盖本地，因此最后一次修改会在两端取得一致。
/// 复习事件是只追加的，按 id 去重，不会互相覆盖。
class SyncService {
  SyncService({required AppDatabase database, required SupabaseClient client})
    // 构造函数使用公开参数名，依赖保存到私有字段。
    // ignore_for_file: prefer_initializing_formals
    : _db = database,
      _client = client;

  /// 增量同步的回看窗口：抵消两台设备之间的时钟偏差。
  static const _overlap = Duration(minutes: 10);

  final AppDatabase _db;
  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  User? get user => _auth.currentUser;
  bool get isSignedIn => user != null;
  String? get email => user?.email;

  Stream<AuthState> get authChanges => _auth.onAuthStateChange;

  Future<void> signUp(String email, String password) async {
    final response = await _auth.signUp(email: email, password: password);
    if (response.session == null) {
      throw const AuthException(
        '注册成功但未获得登录状态。请到 Supabase 后台关闭“Confirm email”，或查收邮件完成验证。',
      );
    }
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();

  /// 执行一次同步；[full] 为 true 时忽略游标，全量拉取。
  Future<SyncReport> sync({bool full = false}) async {
    if (!isSignedIn) {
      throw const AuthException('尚未登录，请先登录云同步账号。');
    }

    // 先应用「彻底删除」记录，避免本机还留着的行被重新推回云端。
    await _applyTombstones();

    // 换了账号就重置游标，否则旧账号的进度会让新账号收不到历史数据。
    final accountChanged = await _ensureAccountCursor();
    final effectiveFull = full || accountChanged;

    var pushed = 0;
    var pulled = 0;

    for (final spec in syncTables) {
      final cursor = effectiveFull ? null : await _readCursor(spec);
      try {
        pushed += await _push(spec, cursor);
        pulled += await _pull(spec, cursor);
      } catch (error) {
        throw Exception('同步表 ${spec.name} 失败：$error');
      }
      if (!effectiveFull) {
        await _writeCursor(spec, DateTime.now().toUtc());
      }
    }

    if (effectiveFull) {
      for (final spec in syncTables) {
        await _writeCursor(spec, DateTime.now().toUtc());
      }
    }

    return SyncReport(
      pushed: pushed,
      pulled: pulled,
      finishedAt: DateTime.now(),
    );
  }

  /// 彻底删除云端一行，并写一条删除记录。
  ///
  /// 只写删除记录不够：还需要真的删掉云端行，回收站里的「彻底删除」才会干净。
  /// 本机行由调用方删除。
  Future<void> deleteRowForever(String table, String id) async {
    final currentUser = user;
    if (currentUser == null) return;
    await _client.from('deleted_rows').upsert({
      'user_id': currentUser.id,
      'table_name': table,
      'row_id': id,
      'deleted_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'user_id,table_name,row_id');
    await _client.from(table).delete().eq('id', id);
  }

  /// 拉取其他设备的彻底删除记录，并删掉本机对应的行。
  Future<void> _applyTombstones() async {
    final response = await _client
        .from('deleted_rows')
        .select('table_name, row_id');
    final rows = (response as List).cast<Map<String, dynamic>>();
    final known = {for (final spec in syncTables) spec.name};
    for (final row in rows) {
      final table = row['table_name']?.toString() ?? '';
      final id = row['row_id']?.toString() ?? '';
      if (id.isEmpty || !known.contains(table)) continue;
      await _db.customStatement('delete from $table where id = ?', [id]);
    }
  }

  /// 记录当前账号；账号变化时清空所有游标并返回 true。
  Future<bool> _ensureAccountCursor() async {
    final currentUser = user!.id;
    final stored =
        await (_db.select(_db.syncState)
              ..where((table) => table.key.equals('account'))
              ..limit(1))
            .getSingleOrNull();

    if (stored?.value == currentUser) return false;

    await _db.delete(_db.syncState).go();
    await _db
        .into(_db.syncState)
        .insertOnConflictUpdate(
          SyncStateCompanion.insert(key: 'account', value: currentUser),
        );
    return true;
  }

  Future<DateTime?> _readCursor(SyncTableSpec spec) async {
    final row =
        await (_db.select(_db.syncState)
              ..where((table) => table.key.equals('cursor:${spec.name}'))
              ..limit(1))
            .getSingleOrNull();
    if (row == null || row.value.isEmpty) return null;
    return DateTime.tryParse(row.value)?.toUtc();
  }

  Future<void> _writeCursor(SyncTableSpec spec, DateTime value) async {
    await _db
        .into(_db.syncState)
        .insertOnConflictUpdate(
          SyncStateCompanion.insert(
            key: 'cursor:${spec.name}',
            value: value.toUtc().toIso8601String(),
          ),
        );
  }

  Future<int> _push(SyncTableSpec spec, DateTime? cursor) async {
    final threshold = cursor?.subtract(_overlap);
    final rows = await _db
        .customSelect(
          'select ${spec.selectList} from ${spec.name}'
          '${threshold == null ? '' : ' where ${spec.cursorColumn} > ?'}',
          variables: threshold == null
              ? const []
              : [Variable.withInt(_toSeconds(threshold))],
        )
        .get();
    if (rows.isEmpty) return 0;

    final payload = rows
        .map((row) => _toRemote(spec, row.data))
        .toList(growable: false);

    if (spec.appendOnly) {
      await _client.from(spec.name).upsert(payload, ignoreDuplicates: true);
    } else {
      await _client.from(spec.name).upsert(payload);
    }
    return payload.length;
  }

  Future<int> _pull(SyncTableSpec spec, DateTime? cursor) async {
    final threshold = cursor?.subtract(_overlap);
    var query = _client.from(spec.name).select(spec.selectList);
    if (threshold != null) {
      query = query.gt(spec.cursorColumn, threshold.toIso8601String());
    }
    final response = await query;
    final rows = (response as List).cast<Map<String, dynamic>>();

    for (final row in rows) {
      await _applyLocal(spec, row);
    }
    return rows.length;
  }

  Future<void> _applyLocal(SyncTableSpec spec, Map<String, dynamic> row) async {
    final data = Map<String, dynamic>.from(row)..remove('user_id');
    if (data.isEmpty) return;

    final columns = data.keys.toList(growable: false);
    final placeholders = List.filled(columns.length, '?').join(', ');
    final values = [
      for (final column in columns) _toLocalValue(spec, column, data[column]),
    ];

    if (spec.appendOnly) {
      await _db.customStatement(
        'insert or ignore into ${spec.name} (${columns.join(', ')}) '
        'values ($placeholders)',
        values,
      );
      return;
    }

    final updatable = columns
        .where((column) => column != 'id' && column != 'word_id')
        .map((column) => '$column = excluded.$column')
        .join(', ');
    if (updatable.isEmpty) {
      await _db.customStatement(
        'insert or ignore into ${spec.name} (${columns.join(', ')}) '
        'values ($placeholders)',
        values,
      );
      return;
    }

    await _db.customStatement(
      'insert into ${spec.name} (${columns.join(', ')}) '
      'values ($placeholders) on conflict do update set $updatable',
      values,
    );
  }

  Map<String, dynamic> _toRemote(SyncTableSpec spec, Map<String, dynamic> row) {
    final userId = user?.id;
    return {
      // 显式带上 user_id：客户端会把缺失字段填成 null，
      // 那样会绕过数据库默认值并触发 RLS 拒绝。
      if (userId != null && !row.containsKey('user_id')) 'user_id': userId,
      for (final entry in row.entries)
        entry.key: spec.dateColumns.contains(entry.key)
            ? _secondsToIso(entry.value)
            : entry.value,
    };
  }

  Object? _toLocalValue(SyncTableSpec spec, String column, Object? value) {
    if (!spec.dateColumns.contains(column)) return value;
    if (value == null) return null;
    if (value is int) return value;
    final parsed = DateTime.tryParse(value.toString());
    return parsed == null ? null : _toSeconds(parsed);
  }

  String? _secondsToIso(Object? value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is! int) return value.toString();
    return DateTime.fromMillisecondsSinceEpoch(
      value * 1000,
      isUtc: true,
    ).toIso8601String();
  }

  static int _toSeconds(DateTime value) =>
      value.toUtc().millisecondsSinceEpoch ~/ 1000;
}
