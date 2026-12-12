import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// AI 服务配置：只存本机，不上传云端。
class AiConfig {
  static const _baseUrlKey = 'ai_base_url';
  static const _apiKeyKey = 'ai_api_key';
  static const _modelKey = 'ai_model';
  static const _enabledKey = 'ai_enabled';
  static const _writingEnabledKey = 'ai_writing_enabled';
  static const _dailyLimitKey = 'ai_daily_limit';
  static const _usageDateKey = 'ai_usage_date';
  static const _usageCountKey = 'ai_usage_count';
  static const _writingDateKey = 'ai_writing_date';
  static const _writingCountKey = 'ai_writing_count';

  String baseUrl;
  String apiKey;
  String model;
  bool enabled;
  bool writingEnabled;
  bool enrichEnabled;
  int dailyLimit;

  AiConfig({
    this.baseUrl = '',
    this.apiKey = '',
    this.model = '',
    this.enabled = false,
    this.writingEnabled = false,
    this.enrichEnabled = false,
    this.dailyLimit = 1,
  });

  bool get isConfigured =>
      baseUrl.isNotEmpty && apiKey.isNotEmpty && model.isNotEmpty;

  /// 阅读题是否可用（需要连接完整且单独开启）。
  bool get isReadingUsable => enabled && isConfigured;

  /// 写作素材是否可用，与阅读开关互不影响。
  bool get isWritingUsable => writingEnabled && isConfigured;

  /// ??????????????????? AI??
  bool get isEnrichUsable => enrichEnabled && isConfigured;

  /// 请求头。
  ///
  /// OpenCode Go 订阅通道要求 x-opencode-session，缺失会直接返回 400。
  /// 其他兼容接口会忽略这两个额外头，因此统一都带上。
  Map<String, String> buildHeaders({String? sessionId}) {
    return {
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/json',
      'User-Agent': 'Wengu/1.0',
      'x-opencode-session': sessionId ?? const Uuid().v4(),
    };
  }

  /// 兼容用户只填域名、或填到 /v1 的两种情况。
  String get chatCompletionsUrl {
    var value = baseUrl.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    if (value.endsWith('/chat/completions')) return value;
    if (value.endsWith('/v1')) return '$value/chat/completions';
    return '$value/v1/chat/completions';
  }

  AiConfig copyWith({
    String? baseUrl,
    String? apiKey,
    String? model,
    bool? enabled,
    bool? writingEnabled,
    bool? enrichEnabled,
    int? dailyLimit,
  }) {
    return AiConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      enabled: enabled ?? this.enabled,
      writingEnabled: writingEnabled ?? this.writingEnabled,
      enrichEnabled: enrichEnabled ?? this.enrichEnabled,
      dailyLimit: dailyLimit ?? this.dailyLimit,
    );
  }

  static Future<AiConfig> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AiConfig(
      baseUrl: prefs.getString(_baseUrlKey) ?? '',
      apiKey: prefs.getString(_apiKeyKey) ?? '',
      model: prefs.getString(_modelKey) ?? '',
      enabled: prefs.getBool(_enabledKey) ?? false,
      writingEnabled: prefs.getBool(_writingEnabledKey) ?? false,
      enrichEnabled: prefs.getBool('ai_enrich_enabled') ?? false,
      dailyLimit: prefs.getInt(_dailyLimitKey) ?? 1,
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, baseUrl.trim());
    await prefs.setString(_apiKeyKey, apiKey.trim());
    await prefs.setString(_modelKey, model.trim());
    await prefs.setBool(_enabledKey, enabled);
    await prefs.setBool(_writingEnabledKey, writingEnabled);
    await prefs.setBool('ai_enrich_enabled', enrichEnabled);
    await prefs.setInt(_dailyLimitKey, dailyLimit);
  }

  /// 今天的生成次数是否还有额度。[kind] 区分阅读与写作，互不占用。
  static Future<bool> hasQuotaToday(
    int limit, {
    String kind = 'reading',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = kind == 'writing' ? _writingDateKey : _usageDateKey;
    final countKey = kind == 'writing' ? _writingCountKey : _usageCountKey;
    if (prefs.getString(dateKey) != _todayKey()) return true;
    return (prefs.getInt(countKey) ?? 0) < limit;
  }

  static Future<int> usageToday({String kind = 'reading'}) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = kind == 'writing' ? _writingDateKey : _usageDateKey;
    final countKey = kind == 'writing' ? _writingCountKey : _usageCountKey;
    if (prefs.getString(dateKey) != _todayKey()) return 0;
    return prefs.getInt(countKey) ?? 0;
  }

  static Future<void> recordUsage({String kind = 'reading'}) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final dateKey = kind == 'writing' ? _writingDateKey : _usageDateKey;
    final countKey = kind == 'writing' ? _writingCountKey : _usageCountKey;
    if (prefs.getString(dateKey) != today) {
      await prefs.setString(dateKey, today);
      await prefs.setInt(countKey, 1);
      return;
    }
    await prefs.setInt(countKey, (prefs.getInt(countKey) ?? 0) + 1);
  }

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  /// 发送一次最小请求，确认地址、Key、模型三者可用。
  Future<String> testConnection() async {
    if (baseUrl.isEmpty || apiKey.isEmpty || model.isEmpty) {
      throw const FormatException('请先填写 Base URL、API Key 和模型名。');
    }
    final client = http.Client();
    try {
      final response = await client
          .post(
            Uri.parse(chatCompletionsUrl),
            headers: buildHeaders(),
            body: jsonEncode({
              'model': model,
              'messages': [
                {'role': 'user', 'content': '回复两个字：可用'},
              ],
              'max_tokens': 16,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}：${_short(response.body)}');
      }
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final content =
          body['choices']?[0]?['message']?['content']?.toString() ?? '';
      return content.isEmpty ? '连接成功' : content;
    } finally {
      client.close();
    }
  }

  static String _short(String value) =>
      value.length <= 200 ? value : '${value.substring(0, 200)}…';
}
