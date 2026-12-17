import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'face_icon.dart';

/// 开屏上的一句中英对照。
class SplashQuote {
  const SplashQuote(this.chinese, this.english);

  final String chinese;
  final String english;
}

/// 按天轮换。中文用原典，英文用英语里真有这句话的谚语——
/// 不做逐字对译，只保证两者说的是同一件事。
const splashQuotes = <SplashQuote>[
  SplashQuote('温故而知新', 'Practice makes perfect.'),
  SplashQuote('学而时习之', 'Use it or lose it.'),
  SplashQuote('不积跬步，无以至千里', "Rome wasn't built in a day."),
  SplashQuote('锲而不舍，金石可镂', 'Slow and steady wins the race.'),
  SplashQuote('读书百遍，其义自见', 'Repetition is the mother of learning.'),
  SplashQuote('纸上得来终觉浅', 'Experience is the best teacher.'),
];

/// 同一天里始终同一句，跨天自动换。
SplashQuote quoteFor(DateTime day) {
  final days = day.difference(DateTime(2026, 1, 1)).inDays;
  final index =
      ((days % splashQuotes.length) + splashQuotes.length) %
      splashQuotes.length;
  return splashQuotes[index];
}

/// 开屏：当前主题的那张脸淡入放大，名字随后浮上来，然后整体淡出。
///
/// 放在 `home` 外面用 Stack 盖住主界面，所以主页在开屏期间就已经在构建，
/// 动画结束时只是把这一层撤掉，不会多等一次首帧。
class SplashGate extends StatefulWidget {
  const SplashGate({
    super.key,
    required this.paletteId,
    required this.background,
    required this.ink,
    required this.child,
    this.quote,
  });

  final String paletteId;
  final Color background;
  final Color ink;
  final Widget child;

  /// 默认取当天那句；测试时可以固定。
  final SplashQuote? quote;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2300),
  );

  var _done = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _done = true);
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (!_done)
          Positioned.fill(
            child: _SplashLayer(
              paletteId: widget.paletteId,
              background: widget.background,
              ink: widget.ink,
              quote: widget.quote ?? quoteFor(DateTime.now()),
              animation: _controller,
            ),
          ),
      ],
    );
  }
}

class _SplashLayer extends StatelessWidget {
  const _SplashLayer({
    required this.paletteId,
    required this.background,
    required this.ink,
    required this.quote,
    required this.animation,
  });

  final String paletteId;
  final Color background;
  final Color ink;
  final SplashQuote quote;
  final Animation<double> animation;

  /// 脸：0 → 30% 淡入，同时轻微放大。
  Animation<double> get _faceOpacity => CurvedAnimation(
    parent: animation,
    curve: const Interval(0, 0.3, curve: Curves.easeOut),
  );

  Animation<double> get _faceScale =>
      Tween<double>(begin: 0.88, end: 1).animate(
        CurvedAnimation(
          parent: animation,
          curve: const Interval(0, 0.42, curve: Curves.easeOutCubic),
        ),
      );

  /// 主题名胶囊：18% 起，比脸晚一点。
  Animation<double> get _nameOpacity => CurvedAnimation(
    parent: animation,
    curve: const Interval(0.18, 0.48, curve: Curves.easeOut),
  );

  Animation<double> get _nameShift => Tween<double>(begin: 8, end: 0).animate(
    CurvedAnimation(
      parent: animation,
      curve: const Interval(0.18, 0.5, curve: Curves.easeOutCubic),
    ),
  );

  /// 底部品牌落款：稍晚一点淡入上移。
  Animation<double> get _brandOpacity => CurvedAnimation(
    parent: animation,
    curve: const Interval(0.46, 0.68, curve: Curves.easeOut),
  );

  Animation<double> get _brandShift => Tween<double>(begin: 8, end: 0).animate(
    CurvedAnimation(
      parent: animation,
      curve: const Interval(0.46, 0.7, curve: Curves.easeOutCubic),
    ),
  );

  /// 名言：比名字再晚一点。
  Animation<double> get _quoteOpacity => CurvedAnimation(
    parent: animation,
    curve: const Interval(0.34, 0.62, curve: Curves.easeOut),
  );

  /// 收尾：85% 开始整体淡出。
  Animation<double> get _exit => Tween<double>(begin: 1, end: 0).animate(
    CurvedAnimation(
      parent: animation,
      curve: const Interval(0.85, 1, curve: Curves.easeIn),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.byId(paletteId);
    final themeLabel = faceLabelForPalette(paletteId);
    // 浅色主题统一压暗 22% 保证对比度；故的砖红只压暗 8%，
    // 避免和温的琥珀色一样显得偏棕红，同时仍保持与嘴部同色系。
    final lightAccentDarken = palette.id == 'wengu' ? 0.08 : 0.22;
    final accentTextColor = palette.brightness == Brightness.dark
        ? palette.accent
        : Color.lerp(palette.accent, Colors.black, lightAccentDarken)!;
    final badgeBackground = palette.accent.withValues(
      alpha: palette.brightness == Brightness.dark ? 0.18 : 0.12,
    );
    final brandColor = ink.withValues(alpha: 0.86);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Opacity(
          opacity: _exit.value,
          // 必须包一层 Material：开屏在 Navigator 之上，没有它 Text 会掉进
          // Flutter 的兜底样式（黄色下划线），深色主题下还看不清。
          child: Material(
            color: background,
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Opacity(
                              opacity: _faceOpacity.value,
                              child: Transform.scale(
                                scale: _faceScale.value,
                                child: FaceIcon(
                                  iconId: faceIdForPalette(paletteId),
                                  size: 116,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Opacity(
                              opacity: _nameOpacity.value,
                              child: Transform.translate(
                                offset: Offset(0, _nameShift.value),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeBackground,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    themeLabel,
                                    style: TextStyle(
                                      color: accentTextColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 2,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Opacity(
                              opacity: _quoteOpacity.value,
                              child: Transform.translate(
                                offset: Offset(0, _nameShift.value),
                                child: Column(
                                  children: [
                                    Text(
                                      quote.chinese,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: ink.withValues(alpha: 0.78),
                                        fontSize: 13,
                                        letterSpacing: 2.4,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      quote.english,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: ink.withValues(alpha: 0.58),
                                        fontSize: 10.5,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Opacity(
                      opacity: _brandOpacity.value,
                      child: Transform.translate(
                        offset: Offset(0, _brandShift.value),
                        child: Text.rich(
                          TextSpan(
                            style: TextStyle(color: brandColor, height: 1.1),
                            children: [
                              const TextSpan(
                                text: '温故',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 2.4,
                                ),
                              ),
                              TextSpan(
                                text: ' · ',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: accentTextColor,
                                ),
                              ),
                              const TextSpan(
                                text: 'WooGood',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
