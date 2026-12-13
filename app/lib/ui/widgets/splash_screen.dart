import 'package:material_ui/material_ui.dart';

import 'face_icon.dart';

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
  });

  final String paletteId;
  final Color background;
  final Color ink;
  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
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
    required this.animation,
  });

  final String paletteId;
  final Color background;
  final Color ink;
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

  /// 名字：18% 起，比脸晚一点。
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

  /// 收尾：82% 开始整体淡出。
  Animation<double> get _exit => Tween<double>(begin: 1, end: 0).animate(
    CurvedAnimation(
      parent: animation,
      curve: const Interval(0.82, 1, curve: Curves.easeIn),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final label = faceLabelForPalette(paletteId);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Opacity(
          opacity: _exit.value,
          child: ColoredBox(
            color: background,
            child: Center(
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
                  const SizedBox(height: 26),
                  Opacity(
                    opacity: _nameOpacity.value,
                    child: Transform.translate(
                      offset: Offset(0, _nameShift.value),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          letterSpacing: label.length > 1 ? 3 : 2,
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
