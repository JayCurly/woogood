import 'package:shared_preferences/shared_preferences.dart';

/// 只影响本机播放行为的偏好，不参与云同步。
///
/// 自动发音在安静场合（图书馆、地铁）可能不合适，所以让每台设备单独决定。
class ReviewPreferences {
  static const _autoSpeakKey = 'review_auto_speak';

  static Future<bool> loadAutoSpeak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoSpeakKey) ?? false;
  }

  static Future<void> saveAutoSpeak(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoSpeakKey, value);
  }
}
