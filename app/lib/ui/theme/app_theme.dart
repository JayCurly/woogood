import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'app_spacing.dart';

/// 一套主题的全部颜色。
class AppPalette {
  const AppPalette({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.mark,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.text,
    required this.muted,
    required this.divider,
    required this.danger,
    required this.warning,
    required this.success,
  });

  final String id;
  final String label;
  final String subtitle;

  /// 图标里的单字：温 / 故 / W / G。
  final String mark;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color text;
  final Color muted;
  final Color divider;
  final Color danger;
  final Color warning;
  final Color success;

  /// 温故中的温故——宣纸墨绿，默认主题。
  static const wengu = AppPalette(
    id: 'wengu',
    label: '故',
    subtitle: '宣纸墨绿',
    mark: '故',
    brightness: Brightness.light,
    background: Color(0xFFFAF7F1),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF2F5D50),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFB4453A),
    text: Color(0xFF232A26),
    muted: Color(0xFF6B7268),
    divider: Color(0xFFE6E1D6),
    danger: Color(0xFFB23A38),
    warning: Color(0xFFC08A3E),
    success: Color(0xFF2F7D5B),
  );

  /// WooGood——石墨电紫。
  static const wooGood = AppPalette(
    id: 'woogood',
    label: 'Woo',
    subtitle: '石墨电紫',
    mark: 'W',
    brightness: Brightness.dark,
    background: Color(0xFF14161C),
    surface: Color(0xFF1D2027),
    primary: Color(0xFF7C5CFF),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF22D3EE),
    text: Color(0xFFECEAF5),
    muted: Color(0xFF9AA0AE),
    divider: Color(0xFF2C313C),
    danger: Color(0xFFFF6B6B),
    warning: Color(0xFFE0A24A),
    success: Color(0xFF34C77B),
  );

  /// 温·暖光：纸感米色 + 赭石。
  static const wen = AppPalette(
    id: 'wen',
    label: '温',
    subtitle: '暖光',
    mark: '温',
    brightness: Brightness.light,
    background: Color(0xFFFBF6E8),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF9E5228),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFBF7420),
    text: Color(0xFF2B2116),
    muted: Color(0xFF7C6A54),
    divider: Color(0xFFEADFC6),
    danger: Color(0xFFB23A38),
    warning: Color(0xFFC08A3E),
    success: Color(0xFF2F7D5B),
  );

  /// Good·金曜：深咖底 + 金色。
  static const good = AppPalette(
    id: 'good',
    label: 'Good',
    subtitle: '金曜',
    mark: 'G',
    brightness: Brightness.dark,
    background: Color(0xFF16120C),
    surface: Color(0xFF241A12),
    // 夜里用：金和珊瑚都压低饱和、略降明度，避免在近黑上发亮刺眼
    primary: Color(0xFFD6A248),
    onPrimary: Color(0xFF241A05),
    accent: Color(0xFFD9704F),
    text: Color(0xFFF0E7D8),
    muted: Color(0xFFA69680),
    divider: Color(0xFF2E2619),
    danger: Color(0xFFFF6B6B),
    warning: Color(0xFFE0A24A),
    success: Color(0xFF34C77B),
  );

  static const all = [wen, wengu, wooGood, good];

  static AppPalette byId(String? id) {
    return all.firstWhere((palette) => palette.id == id, orElse: () => wengu);
  }
}

/// 让页面在任意深度拿到当前配色，不必层层传参。
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({required this.palette});

  final AppPalette palette;

  Color get danger => palette.danger;
  Color get warning => palette.warning;
  Color get success => palette.success;
  Color get accent => palette.accent;
  Color get muted => palette.muted;

  /// 语义色的淡底。
  ///
  /// 浅色主题（温、故）在米白上用 10%——再高就发脏；
  /// 深色主题（Woo、Good）在近黑上用 18%，否则看不出是"有颜色"的。
  Color soft(Color color, {double? alpha}) => color.withValues(
    alpha: alpha ?? (palette.brightness == Brightness.dark ? 0.18 : 0.10),
  );

  @override
  AppColors copyWith({AppPalette? palette}) {
    return AppColors(palette: palette ?? this.palette);
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return t < 0.5 ? this : other;
  }
}

extension AppColorsContext on BuildContext {
  /// 没挂 AppColors 扩展的主题（例如测试里的裸 MaterialApp）回落到默认配色，
  /// 避免一处 null 把整页打崩。
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ??
      const AppColors(palette: AppPalette.wengu);
}

ThemeData buildTheme(AppPalette palette) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: palette.primary,
        brightness: palette.brightness,
      ).copyWith(
        primary: palette.primary,
        onPrimary: palette.onPrimary,
        secondary: palette.accent,
        surface: palette.surface,
        onSurface: palette.text,
        error: palette.danger,
        outline: palette.divider,
      );

  final base = ThemeData(
    useMaterial3: true,
    brightness: palette.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    // Windows 默认用 Segoe UI 显示英文，中文回退到微软雅黑，粗细会不一致。
    // 统一用微软雅黑，中英文都走同一套字形；安卓保持系统默认。
    fontFamily: Platform.isWindows ? 'Microsoft YaHei UI' : null,
    fontFamilyFallback: Platform.isWindows
        ? const ['Microsoft YaHei', 'Segoe UI']
        : null,
    extensions: [AppColors(palette: palette)],
  );

  final applied = base.textTheme.apply(
    bodyColor: palette.text,
    displayColor: palette.text,
  );
  final textTheme = applied.copyWith(
    headlineSmall: applied.headlineSmall?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    titleLarge: applied.titleLarge?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    titleMedium: applied.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    titleSmall: applied.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
  );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.text,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: palette.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.divider),
      ),
    ),
    dividerTheme: DividerThemeData(color: palette.divider, thickness: 1),
    tabBarTheme: TabBarThemeData(
      labelColor: palette.primary,
      unselectedLabelColor: palette.muted,
      indicatorColor: palette.primary,
      dividerColor: palette.divider,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.surface,
      indicatorColor: palette.primary.withValues(alpha: 0.14),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 12, color: palette.text),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? palette.primary
              : palette.muted,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: palette.surface,
      indicatorColor: palette.primary.withValues(alpha: 0.14),
      selectedIconTheme: IconThemeData(color: palette.primary),
      unselectedIconTheme: IconThemeData(color: palette.muted),
      selectedLabelTextStyle: TextStyle(color: palette.primary, fontSize: 12),
      unselectedLabelTextStyle: TextStyle(color: palette.muted, fontSize: 12),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: palette.onPrimary,
        minimumSize: const Size(0, 44),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.primary,
        minimumSize: const Size(0, 44),
        side: BorderSide(color: palette.divider),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: palette.primary),
    ),
    chipTheme: ChipThemeData(
      // 标签用强调色而不是主色：主色留给"操作"，强调色专门做点缀，
      // 这样每套主题的第二个颜色才有地方出现。
      backgroundColor: palette.accent.withValues(
        alpha: palette.brightness == Brightness.dark ? 0.18 : 0.10,
      ),
      labelStyle: TextStyle(color: palette.text, fontSize: 12),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: palette.brightness == Brightness.dark
          ? palette.background
          : palette.background.withValues(alpha: 0.6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.primary, width: 1.4),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.text,
      contentTextStyle: TextStyle(color: palette.background),
      behavior: SnackBarBehavior.floating,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        foregroundColor: palette.muted,
        selectedForegroundColor: palette.primary,
        selectedBackgroundColor: palette.primary.withValues(alpha: 0.10),
        side: BorderSide(color: palette.divider),
      ),
    ),
  );
}
