import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// 扇贝接口可以直接展示给用户的错误。
class ShanbayException implements Exception {
  ShanbayException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 一次拉取的结果：今天的错词快照。
class ShanbaySnapshot {
  const ShanbaySnapshot({
    required this.csv,
    required this.date,
    required this.bookName,
    required this.totalWords,
    required this.unknownWords,
  });

  /// 已经排成 CSV，可直接交给现有的导入流程。
  final String csv;
  final String date;
  final String bookName;
  final int totalWords;
  final int unknownWords;
}

/// 扇贝 OpenAPI：只读今天的任务与错词。
///
/// Key 由用户自己去 <https://web.shanbay.com/web/main/skill> 领取，30 天有效。
/// 只保存在本机，不上传、不同步。
class ShanbayApi {
  static const _keyPref = 'shanbay_api_key';
  static const _autoPref = 'shanbay_auto_fetch';
  static const _savedAtPref = 'shanbay_key_saved_at';
  static const _lastPullPref = 'shanbay_last_pull';

  /// 扇贝 Key 固定 30 天有效，接口不返回到期日。
  /// 按保存时间估算，第 27 天开始提醒（保存 Key 就等于续期）。
  static const validityDays = 30;
  static const reminderDays = 27;

  static const baseUrl = 'https://openapi.shanbay.com';
  static const keyPage = 'https://web.shanbay.com/web/main/skill';

  static Future<String> loadKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPref)?.trim() ?? '';
  }

  /// 保存 Key 即视为续期：无论内容是否变化，都把今天记为新的有效期起点。
  static Future<void> saveKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final value = key.trim();
    await prefs.setString(_keyPref, value);
    if (value.isEmpty) {
      await prefs.remove(_savedAtPref);
    } else {
      await prefs.setString(_savedAtPref, DateTime.now().toIso8601String());
    }
  }

  static Future<DateTime?> savedAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_savedAtPref);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  /// 按保存时间估算的剩余天数；没保存过 Key 时返回 null。
  static Future<int?> remainingDays() async {
    final saved = await savedAt();
    if (saved == null) return null;
    final used = DateTime.now().difference(saved).inDays;
    return (validityDays - used).clamp(0, validityDays);
  }

  /// 是否进入临期提醒（第 27 天起）。
  static Future<bool> expiringSoon() async {
    final remaining = await remainingDays();
    if (remaining == null) return false;
    return remaining <= validityDays - reminderDays;
  }

  static Future<bool> autoFetchEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoPref) ?? false;
  }

  static Future<DateTime?> lastPulledAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastPullPref);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  static Future<void> markPulled() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastPullPref, DateTime.now().toIso8601String());
  }

  static Future<void> setAutoFetch(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoPref, value);
  }

  /// 拉取今天任务里点过「不认识」的词。
  ///
  /// 流程和电脑上的 shanbay-sync 一致：
  /// 当前单词书 → 学习进度（顺手生成今天的任务）→ 今天的词。
  static Future<ShanbaySnapshot> fetchToday(String key) async {
    final token = key.trim();
    if (token.isEmpty) {
      throw ShanbayException('还没有填写扇贝 API Key');
    }

    final client = http.Client();
    try {
      final book = await _get(
        client,
        token,
        '/wordsapp/user_material_books/current',
      );
      final materialbook = book['materialbook'];
      final bookId =
          book['materialbook_id'] ??
          (materialbook is Map ? materialbook['id'] : null);
      if (bookId == null) {
        throw ShanbayException('扇贝里还没有设置「当前在学」的单词书');
      }
      final bookName = materialbook is Map
          ? (materialbook['name'] ?? '').toString()
          : '';

      // 当天第一次调用会触发生成任务，期间返回 412，稍等重试即可。
      final progress = await _get(
        client,
        token,
        '/wordsapp/user_material_books/$bookId/learning/statuses',
        retries412: 6,
      );

      final words = <Map<String, dynamic>>[];
      var page = 1;
      var total = -1;
      while (true) {
        final data = await _get(
          client,
          token,
          '/bay-openapi/user_material_books/$bookId/today_words',
          query: {'ipp': '50', 'only_unknown': 'true', 'page': '$page'},
          retries412: 4,
        );
        final objects = (data['objects'] as List?)
            ?.whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        total = (data['total'] as num?)?.toInt() ?? objects?.length ?? 0;
        if (objects == null || objects.isEmpty) break;
        words.addAll(objects);
        if (words.length >= total) break;
        page++;
        if (page > 40) break;
      }

      final date = (progress['date'] ?? '').toString().trim();
      final snapshotDate = date.isEmpty ? _today() : date;

      final buffer = StringBuffer('日期,单词,今日不认识次数,扇贝累计次数(≥3),扇贝词条ID,词书\n');
      var unknownWords = 0;
      for (final word in words) {
        final text = (word['word'] ?? '').toString().trim();
        if (text.isEmpty) continue;
        final todayUnknown =
            (word['today_unknown_count'] as num?)?.toInt() ?? 0;
        if (todayUnknown <= 0) continue;
        unknownWords++;
        final cumulative = (word['unknown_count'] as num?)?.toInt();
        final id = (word['id'] ?? '').toString().trim();
        buffer
          ..write(_cell(snapshotDate))
          ..write(',')
          ..write(_cell(text))
          ..write(',')
          ..write(todayUnknown)
          ..write(',')
          ..write(cumulative == null || cumulative < 3 ? '' : '$cumulative')
          ..write(',')
          ..write(_cell(id))
          ..write(',')
          ..write(_cell(bookName))
          ..write('\n');
      }

      return ShanbaySnapshot(
        csv: buffer.toString(),
        date: snapshotDate,
        bookName: bookName,
        totalWords: total < 0 ? words.length : total,
        unknownWords: unknownWords,
      );
    } on http.ClientException catch (error) {
      throw ShanbayException('连不上扇贝接口：${error.message}');
    } on TimeoutException {
      throw ShanbayException('连接扇贝接口超时，请检查网络后重试');
    } finally {
      client.close();
    }
  }

  static Future<Map<String, dynamic>> _get(
    http.Client client,
    String token,
    String path, {
    Map<String, String>? query,
    int retries412 = 0,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    for (var attempt = 0; ; attempt++) {
      final response = await client
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
              'User-Agent': 'wengu-app',
            },
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 412 && attempt < retries412) {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        continue;
      }
      switch (response.statusCode) {
        case 200:
        case 201:
          break;
        case 401:
        case 403:
          throw ShanbayException('扇贝 API Key 无效或已过期，去 $keyPage 重新领取');
        case 404:
          throw ShanbayException('扇贝接口返回 404，可能还没设置当前在学的单词书');
        case 412:
          throw ShanbayException('扇贝还在生成今天的任务，请稍后再试');
        case 429:
          throw ShanbayException('扇贝接口调用太频繁，过一会儿再试');
        default:
          throw ShanbayException('扇贝接口出错（HTTP ${response.statusCode}）');
      }

      final text = utf8.decode(response.bodyBytes, allowMalformed: true).trim();
      if (text.isEmpty) return const {};
      try {
        final decoded = jsonDecode(text);
        return decoded is Map<String, dynamic> ? decoded : const {};
      } on FormatException {
        throw ShanbayException('扇贝返回的数据看不懂，稍后再试');
      }
    }
  }

  static String _cell(String value) {
    if (!value.contains(RegExp(r'[,"\n\r]'))) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  static String _today() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${now.year}-${two(now.month)}-${two(now.day)}';
  }
}
