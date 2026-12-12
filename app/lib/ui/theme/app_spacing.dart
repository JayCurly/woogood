/// 全局尺寸：页面留白、区块间距、卡片内边距、圆角。
///
/// 所有页面引用这里的常量，避免出现 20 / 24 / 28 混用导致视觉不齐。
abstract final class AppSpacing {
  /// 页面内容与屏幕边缘的距离。
  static const page = 20.0;

  /// 页面内大区块之间的距离（卡片与卡片）。
  static const section = 16.0;

  /// 区块内小间距（标题与正文、按钮之间）。
  static const small = 8.0;

  /// 普通卡片的内边距。
  static const card = 20.0;

  /// 主卡片（今日计划、阅读原文、范文）的内边距。
  static const cardLarge = 24.0;

  /// 卡片圆角，与主题里的 CardTheme 保持一致。
  static const radius = 14.0;

  /// 按钮圆角。
  static const buttonRadius = 10.0;
}
