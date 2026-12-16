import 'dart:io';

import 'package:flutter/services.dart';

/// 系统通知（目前仅 Android）。Windows 只保留 App 内提示条。
/// 通道不可用时静默降级，不影响 App 使用。
class NotificationService {
  static const _channel = MethodChannel('wengu/notifications');

  static bool get _disabled => Platform.environment['FLUTTER_TEST'] == 'true';

  static Future<void> show(String title, String body) async {
    if (_disabled || Platform.isWindows) return;
    try {
      await _channel.invokeMethod('show', {'title': title, 'body': body});
    } catch (_) {}
  }

  /// Android 每天定时弹；Windows 不做系统通知。
  /// [skipToday] 为 true 时今天不再提醒，直接排到明天的同一时间（当天任务已完成）。
  static Future<void> scheduleDaily(
    int id,
    String title,
    String body,
    int minutes, {
    bool skipToday = false,
  }) async {
    if (_disabled || Platform.isWindows) return;
    try {
      await _channel.invokeMethod('schedule', {
        'id': id,
        'title': title,
        'body': body,
        'minutes': minutes,
        'skipToday': skipToday,
      });
    } catch (_) {}
  }

  static Future<void> cancel(int id) async {
    if (_disabled || Platform.isWindows) return;
    try {
      await _channel.invokeMethod('cancel', {'id': id});
    } catch (_) {}
  }
}
