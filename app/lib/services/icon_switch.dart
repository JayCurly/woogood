import 'dart:io';

import 'package:flutter/services.dart';

/// 桌面图标跟随主题。
///
/// Android 没有「运行时换图标」的 API，唯一被系统支持的做法是：
/// manifest 里为每个图标声明一个 activity-alias，运行时只启用其中一个。
/// 所以这里是四个预设，不是自由调色——图标由 `tool/generate_icons.py` 生成。
///
/// Windows 的 exe 图标在编译时写死，改不了，那边直接跳过。
class IconSwitch {
  static const _channel = MethodChannel('wengu/icon');

  /// AppPalette.id → activity-alias 的名字后缀（`.IconWen` 等）。
  static const _byPalette = <String, String>{
    'wen': 'wen',
    'wengu': 'gu',
    'woogood': 'woo',
    'good': 'good',
  };

  static String? _applied;

  static bool get supported => Platform.isAndroid;

  /// 主题变了就跟着换图标。同一套主题重复调用只做一次。
  static Future<void> syncWithPalette(String paletteId) async {
    final target = _byPalette[paletteId];
    if (target == null || target == _applied) return;
    _applied = target;
    if (!supported) return;
    try {
      await _channel.invokeMethod<bool>('set', {'id': target});
    } on PlatformException {
      _applied = null;
    } on MissingPluginException {
      _applied = null;
    }
  }
}
