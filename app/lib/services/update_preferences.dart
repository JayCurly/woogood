import 'package:shared_preferences/shared_preferences.dart';

/// 是否接收测试版（GitHub Pre-release）。只存本机。
class UpdatePreferences {
  static const _key = 'update_beta_channel';

  static Future<bool> loadBeta() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  static Future<void> saveBeta(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}
