import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'update_service.dart';

/// 是否接收测试版 + 上一次检查到的更新。只存本机。
class UpdatePreferences {
  static const _betaKey = 'update_beta_channel';
  static const _cacheKey = 'update_cached_v1';

  static Future<bool> loadBeta() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_betaKey) ?? false;
  }

  static Future<void> saveBeta(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_betaKey, value);
  }

  static Future<void> saveCache(AppUpdate update) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheKey,
      jsonEncode({
        'checkedAt': DateTime.now().toIso8601String(),
        'update': update.toJson(),
      }),
    );
  }

  static Future<CachedUpdate?> loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final update = AppUpdate.fromJson(
        Map<String, dynamic>.from(decoded['update'] as Map),
      );
      final checkedAt = DateTime.tryParse(
        (decoded['checkedAt'] ?? '').toString(),
      );
      if (update == null || checkedAt == null) return null;
      return CachedUpdate(update: update, checkedAt: checkedAt);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
  }
}

class CachedUpdate {
  const CachedUpdate({required this.update, required this.checkedAt});

  final AppUpdate update;
  final DateTime checkedAt;

  bool get fresh => DateTime.now().difference(checkedAt).inHours < 24;
}
