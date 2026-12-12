import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 云同步的地址与密钥保存。
///
/// 只存在本机（shared_preferences），不写入代码、不打包进 APK。
/// 修改地址或密钥后需要重启 App 才能生效。
class CloudConfig {
  static const _urlKey = 'supabase_url';
  static const _anonKey = 'supabase_key';

  /// 内置的公共服务器。publishable key 设计上就是公开的，
  /// 数据安全靠数据库的 RLS 按账号隔离；AI Key 仍然只存本机。
  static const defaultUrl = 'https://gqiyfwmjseurkdwahfbh.supabase.co';
  static const defaultKey = 'sb_publishable_P7VRgFDQnkPTzjmY48GerQ_iUxDxafz';

  static String? url;
  static String? anonKey;

  static bool get isConfigured => url != null && anonKey != null;
  static bool get isInitialized => _initialized;
  static bool _initialized = false;

  /// 只读取本机配置，不联网、不初始化客户端。
  ///
  /// 没有任何记录时回落到内置服务器，同学不用手填地址和 key。
  /// 启动时调用，必须立刻返回，否则会拖慢甚至卡住整个 App。
  static Future<bool> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final storedUrl = prefs.getString(_urlKey)?.trim();
    final storedKey = prefs.getString(_anonKey)?.trim();
    url = (storedUrl == null || storedUrl.isEmpty) ? defaultUrl : storedUrl;
    anonKey = (storedKey == null || storedKey.isEmpty) ? defaultKey : storedKey;
    return true;
  }

  /// 初始化 Supabase 客户端。放在启动完成之后执行，并带超时保护。
  static Future<void> initializeClient({
    Duration timeout = const Duration(seconds: 20),
  }) async {
    if (_initialized) return;
    final currentUrl = url;
    final currentKey = anonKey;
    if (currentUrl == null || currentKey == null) {
      throw StateError('尚未配置云同步地址。');
    }
    await Supabase.initialize(
      url: currentUrl,
      publishableKey: currentKey,
    ).timeout(timeout);
    _initialized = true;
  }

  static Future<void> save({
    required String url,
    required String anonKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_urlKey, url.trim());
    await prefs.setString(_anonKey, anonKey.trim());
    CloudConfig.url = url.trim();
    CloudConfig.anonKey = anonKey.trim();
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_urlKey);
    await prefs.remove(_anonKey);
    // 清空后回到内置服务器，而不是变成“未配置”。
    url = defaultUrl;
    anonKey = defaultKey;
  }

  /// 规范化用户粘贴的地址：去掉结尾的 /rest/v1/ 等多余部分。
  static String normalizeUrl(String input) {
    var value = input.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    for (final suffix in ['/rest/v1', '/auth/v1']) {
      if (value.endsWith(suffix)) {
        value = value.substring(0, value.length - suffix.length);
      }
    }
    return value;
  }

  static SupabaseClient get client => Supabase.instance.client;
}
