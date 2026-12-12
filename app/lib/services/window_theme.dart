import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/widgets.dart';

import '../ui/theme/app_theme.dart';

typedef _FindWindowWNative = IntPtr Function(Pointer<Utf16>, Pointer<Utf16>);
typedef _FindWindowWDart = int Function(Pointer<Utf16>, Pointer<Utf16>);
typedef _DwmSetWindowAttributeNative = Int32 Function(
  IntPtr,
  Uint32,
  Pointer<Void>,
  Uint32,
);
typedef _DwmSetWindowAttributeDart = int Function(int, int, Pointer<Void>, int);
typedef _SetWindowPosNative = Int32 Function(
  IntPtr,
  IntPtr,
  Int32,
  Int32,
  Int32,
  Int32,
  Uint32,
);
typedef _SetWindowPosDart = int Function(int, int, int, int, int, int, int);

/// 让 Windows 原生标题栏跟随温故主题。
///
/// 默认的白色标题栏放在 WooGood 深色界面上非常突兀，这里用 DWM 接口
/// 切换「深色模式」并（Win11）直接设置标题栏底色与文字颜色。
class WindowTheme {
  static String? _lastId;
  static int _windowHandle = 0;
  static _DwmSetWindowAttributeDart? _setAttribute;
  static _SetWindowPosDart? _setWindowPos;

  static void sync(AppPalette palette) {
    if (!Platform.isWindows) return;
    if (_lastId == palette.id) return;
    _lastId = palette.id;
    WidgetsBinding.instance.addPostFrameCallback((_) => _apply(palette));
  }

  static void _ensureWindow() {
    if (_windowHandle != 0) return;
    try {
      final user32 = DynamicLibrary.open('user32.dll');
      final dwmapi = DynamicLibrary.open('dwmapi.dll');
      final findWindow = user32
          .lookupFunction<_FindWindowWNative, _FindWindowWDart>('FindWindowW');
      // 用窗口类名查找，比标题更稳（标题可能随版本或语言变化）。
      final className = 'FLUTTER_RUNNER_WIN32_WINDOW'.toNativeUtf16();
      _windowHandle = findWindow(className, nullptr);
      calloc.free(className);
      _setAttribute = dwmapi
          .lookupFunction<
            _DwmSetWindowAttributeNative,
            _DwmSetWindowAttributeDart
          >('DwmSetWindowAttribute');
      _setWindowPos = user32
          .lookupFunction<_SetWindowPosNative, _SetWindowPosDart>(
            'SetWindowPos',
          );
    } catch (_) {
      _windowHandle = 0;
    }
  }

  static void _apply(AppPalette palette) {
    _ensureWindow();
    if (_windowHandle == 0 || _setAttribute == null) {
      // 窗口可能还没创建好，下次重建时再试。
      _lastId = null;
      return;
    }

    final dark = palette.brightness == Brightness.dark;
    final darkFlag = calloc<Int32>()..value = dark ? 1 : 0;
    var result = _setAttribute!(_windowHandle, 20, darkFlag.cast(), 4);
    if (result != 0) {
      // 旧版 Windows 10 用的属性编号。
      _setAttribute!(_windowHandle, 19, darkFlag.cast(), 4);
    }
    calloc.free(darkFlag);

    // Win11 的标题栏配色：35 背景、34 边框、36 文字。
    final caption = calloc<Uint32>()..value = _colorRef(palette.surface);
    final border = calloc<Uint32>()..value = _colorRef(palette.divider);
    final text = calloc<Uint32>()..value = _colorRef(palette.text);
    _setAttribute!(_windowHandle, 35, caption.cast(), 4);
    _setAttribute!(_windowHandle, 34, border.cast(), 4);
    _setAttribute!(_windowHandle, 36, text.cast(), 4);
    calloc
      ..free(caption)
      ..free(border)
      ..free(text);

    // 让 DWM 立即重绘窗口边框。
    _setWindowPos?.call(_windowHandle, 0, 0, 0, 0, 0, 0x27);
  }

  static int _colorRef(Color color) {
    final argb = color.toARGB32();
    final r = (argb >> 16) & 0xFF;
    final g = (argb >> 8) & 0xFF;
    final b = argb & 0xFF;
    // Windows 使用 0x00BBGGRR。
    return (b << 16) | (g << 8) | r;
  }
}
