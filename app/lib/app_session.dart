import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_controller.dart';
import 'data/app_database.dart';
import 'data/daily_post_repository.dart';
import 'data/dictionary_repository.dart';
import 'data/favorites_repository.dart';
import 'data/reading_repository.dart';
import 'data/study_repository.dart';
import 'data/writing_repository.dart';
import 'services/cloud_config.dart';
import 'services/sync_service.dart';

/// 本机数据按账号分库：游客用 `kaoyan_english.sqlite`，
/// 每个登录账号用 `kaoyan_english-<uid>.sqlite`。
///
/// 切换账号时关闭旧库、打开新库，并重建整个 [AppController] 和界面，
/// 这样不同账号的错词、复习进度、收藏完全隔离。
class AppSession {
  AppSession._();

  static const _scopeKey = 'db_scope';
  static const guestScope = 'guest';

  static String _scope = guestScope;
  static AppDatabase? _database;
  static AppController? _controller;
  static AssetDictionaryRepository? _dictionary;

  /// 根组件监听它，切换后自动换成新的控制器。
  static final ValueNotifier<AppController?> controller = ValueNotifier(null);

  static String get scope => _scope;
  static AppController? get current => _controller;
  static AppDatabase? get database => _database;

  static Future<void> start() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_scopeKey);
    _scope = (stored == null || stored.isEmpty) ? guestScope : stored;
    _dictionary ??= AssetDictionaryRepository();
    await _dictionary!.initialize();
    await _open(_scope);

    // 开发辅助：KAOYAN_BOOTSTRAP_CSV 指向一个 CSV 快照时，启动导入一次。
    final bootstrap = Platform.environment['KAOYAN_BOOTSTRAP_CSV'];
    if (bootstrap != null &&
        bootstrap.isNotEmpty &&
        _scope == guestScope &&
        _controller != null) {
      try {
        final file = File(bootstrap);
        if (await file.exists()) {
          await _controller!.importCsvSnapshot(file);
        }
      } catch (error) {
        debugPrint('启动导入 CSV 失败：$error');
      }
    }
  }

  static Future<void> _open(String scope) async {
    final db = AppDatabase.open(scope);
    final controller = AppController(
      repository: StudyRepository(database: db, dictionary: _dictionary!),
      database: db,
      reading: ReadingRepository(database: db),
      writing: WritingRepository(database: db),
      favorites: FavoritesRepository(database: db),
      dailyPosts: DailyPostRepository(database: db),
      dictionary: _dictionary,
    );
    controller.onAuthChanged = _handleAuthChanged;
    await controller.initialize();
    controller.startActivityTracking();
    controller.startAutoSync();

    _database = db;
    _controller = controller;
    _scope = scope;
    AppSession.controller.value = controller;
    await attachSync();
  }

  /// 云客户端就绪后挂上同步；已登录时后台拉一次数据。
  static Future<void> attachSync() async {
    final db = _database;
    final app = _controller;
    if (db == null || app == null) return;
    if (!CloudConfig.isInitialized) return;
    final sync = SyncService(database: db, client: CloudConfig.client);
    app.attachSync(sync);
    if (sync.isSignedIn) {
      unawaited(app.autoSync());
    }
  }

  static Future<void> _handleAuthChanged(bool signedIn, String? userId) async {
    if (signedIn && userId != null) {
      if (userId != _scope) await switchTo(userId);
    } else if (_scope != guestScope) {
      await switchTo(guestScope);
    }
  }

  /// 启动时根据登录状态校正数据库：已登录就进账号库，未登录回游客库。
  static Future<void> reconcileSignIn(String userId) async {
    if (_scope == userId) {
      await attachSync();
      return;
    }
    final exists = await (await _file(userId)).exists();
    await switchTo(userId, copyGuest: !exists);
  }

  /// 切换账号库。[copyGuest] 为 true 时把游客库复制过去（只在目标库不存在时）。
  static Future<void> switchTo(
    String target, {
    bool copyGuest = false,
  }) async {
    if (target == _scope) return;
    final old = _controller;
    _controller = null;
    controller.value = null;
    try {
      await _database?.close();
    } catch (error) {
      debugPrint('关闭旧数据库失败：$error');
    }
    _database = null;
    old?.dispose();

    if (target != guestScope && copyGuest) {
      await _copyGuestTo(target);
    }

    await _open(target);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_scopeKey, target);
  }

  /// 账号或游客在本机是否已有数据文件。
  static Future<bool> hasLocalData(String scope) async {
    return (await _file(scope)).exists();
  }

  /// 清除游客数据：只在「暂时保留游客数据」或「清除游客数据」之后手动调用。
  static Future<void> clearGuestData() async {
    if (_scope == guestScope) return;
    for (final file in await _filesFor(guestScope)) {
      if (await file.exists()) await file.delete();
    }
  }

  /// 删除某个账号的本机数据（注销账号时用）。
  static Future<void> clearAccount(String userId) async {
    if (_scope == userId) return;
    for (final file in await _filesFor(userId)) {
      if (await file.exists()) await file.delete();
    }
  }

  static Future<void> _copyGuestTo(String target) async {
    final destinations = await _filesFor(target);
    if (await destinations.first.exists()) return;
    final sources = await _filesFor(guestScope);
    for (var index = 0; index < sources.length; index++) {
      if (await sources[index].exists()) {
        await sources[index].copy(destinations[index].path);
      }
    }
  }

  static Future<Directory> _directory() => getApplicationSupportDirectory();

  static Future<List<File>> _filesFor(String scope) async {
    final dir = await _directory();
    final base = '${dir.path}${Platform.pathSeparator}${AppDatabase.nameFor(scope)}';
    return [
      File('$base.sqlite'),
      File('$base.sqlite-wal'),
      File('$base.sqlite-shm'),
    ];
  }

  static Future<File> _file(String scope) async {
    final files = await _filesFor(scope);
    return files.first;
  }
}
