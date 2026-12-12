import 'dart:io';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 桌面图标：四套预设，手动选择，与主题互不影响。
///
/// Android 没有「运行时换图标」的 API，唯一被系统支持的做法是：
/// manifest 里为每个图标声明一个 activity-alias，运行时只启用其中一个。
/// 图标由 `tool/generate_icons.py` 生成。
///
/// Windows 的 exe 图标在编译时写死，改不了，那边直接跳过。
class IconSwitch {
  static const _channel = MethodChannel('wengu/icon');
  static const _prefsKey = 'app_icon';

  /// 可选图标：id 与 activity-alias 后缀、主题色一一对应。
  static const options = <String>['wen', 'gu', 'woo', 'good'];
  static const defaultId = 'gu';

  static String _current = defaultId;
  static String? _applied;

  static String get current => _current;
  static bool get supported => Platform.isAndroid;

  static String labelOf(String id) => switch (id) {
    'wen' => '温',
    'woo' => 'Woo',
    'good' => 'Good',
    _ => '故',
  };

  /// 图标预览用的主题色 id。
  static String paletteIdOf(String id) => switch (id) {
    'wen' => 'wen',
    'woo' => 'woogood',
    'good' => 'good',
    _ => 'wengu',
  };

  /// 启动时读一次，之后同步判断。
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_prefsKey);
    _current = options.contains(stored) ? stored! : defaultId;
  }

  /// 用户在图标的四个预设里选一个。
  static Future<void> select(String id) async {
    if (!options.contains(id)) return;
    _current = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, id);
    await apply(force: true);
  }

  /// 把当前选择同步给系统。重复调用只做一次。
  static Future<void> apply({bool force = false}) async {
    if (!force && _applied == _current) return;
    _applied = _current;
    if (!supported) return;
    try {
      await _channel.invokeMethod<bool>('set', {'id': _current});
    } on PlatformException {
      _applied = null;
    } on MissingPluginException {
      _applied = null;
    }
  }
}
