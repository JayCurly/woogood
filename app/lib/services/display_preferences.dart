import 'package:shared_preferences/shared_preferences.dart';

/// 显示偏好：字体缩放。每台设备按自己的屏幕来调，不参与云同步。
class DisplayPreferences {
  static const _textScaleKey = 'ui_text_scale';

  static const minTextScale = 0.9;
  static const maxTextScale = 1.4;

  static Future<double> loadTextScale() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getDouble(_textScaleKey) ?? 1.0;
    return value.clamp(minTextScale, maxTextScale);
  }

  static Future<void> saveTextScale(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_textScaleKey, value);
  }
}
