import 'package:material_ui/material_ui.dart';

/// 主题 id → 开屏用的那张脸。
String faceIdForPalette(String paletteId) => switch (paletteId) {
  'wen' => 'wen',
  'woogood' => 'woo',
  'good' => 'good',
  _ => 'gu',
};

/// 主题 id → 开屏下面写的名字。
String faceLabelForPalette(String paletteId) => switch (paletteId) {
  'wen' => '温',
  'woogood' => 'Woo',
  'good' => 'Good',
  _ => '故',
};

/// 四个桌面图标的预览画法。
///
/// 几何和 Android 那边的矢量图（`tool/generate_icons.py` 生成）逐点一致，
/// 都基于 100×100 的坐标系，所以预览和真机上看到的形状是同一个。
class FaceIcon extends StatelessWidget {
  const FaceIcon({super.key, required this.iconId, this.size = 44});

  final String iconId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _FacePainter(iconId)),
    );
  }
}

const _wenBg = Color(0xFFFBF5E8);
const _wenHair = Color(0xFF9E5228);
const _wenEye = Color(0xFFE0CBA8);
const _wenPupil = Color(0xFF2B2116);
const _wenMouth = Color(0xFFBF7420);

const _guBg = Color(0xFFFAF7F1);
const _guInk = Color(0xFF2F5D50);
const _guMouth = Color(0xFFB4453A);

const _wooBg = Color(0xFF14161C);
const _wooHair = Color(0xFF7554F2);
const _wooEye = Color(0xFFECEAF5);
const _wooMouth = Color(0xFF22D3EE);

const _goodBg = Color(0xFF16120C);
const _goodHair = Color(0xFFD6A248);
const _goodEye = Color(0xFFF0E7D8);
const _goodMouth = Color(0xFFD9704F);

class _FacePainter extends CustomPainter {
  const _FacePainter(this.iconId);

  final String iconId;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);

    final bg = switch (iconId) {
      'wen' => _wenBg,
      'woo' => _wooBg,
      'good' => _goodBg,
      _ => _guBg,
    };

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 100),
        const Radius.circular(23),
      ),
      Paint()..color = bg,
    );

    switch (iconId) {
      case 'wen':
        _hair(canvas, _wenHair);
        _disc(canvas, 64, 58, 15.5, _wenEye);
        _disc(canvas, 66, 60, 5.7, _wenPupil);
        _disc(canvas, 31, 60, 10, _wenEye);
        _disc(canvas, 31, 62, 3.7, _wenPupil);
        _quad(canvas, 44, 77, 49, 82, 54, 77, _wenMouth, 5.2);
      case 'woo':
        _hair(canvas, _wooHair);
        _quad(canvas, 50, 61, 64, 47, 78, 61, _wooEye, 6.5);
        _disc(canvas, 31, 60, 10, _wooEye);
        _disc(canvas, 31, 61, 3.7, _wooBg);
        _disc(canvas, 49, 79.5, 4.6, _wooMouth);
      case 'good':
        _hair(canvas, _goodHair);
        _quad(canvas, 50, 61, 64, 47, 78, 61, _goodEye, 6.5);
        _quad(canvas, 22, 62, 31, 52, 40, 62, _goodEye, 6.5);
        canvas.drawPath(
          Path()
            ..moveTo(37, 75)
            ..lineTo(61, 75)
            ..quadraticBezierTo(61, 87, 49, 87)
            ..quadraticBezierTo(37, 87, 37, 75)
            ..close(),
          Paint()..color = _goodMouth,
        );
      default:
        // 故：墨印（眼盘实心、瞳孔挖白）+ 绿框老花镜 + 砖红抿嘴
        _hair(canvas, _guInk);
        _disc(canvas, 64, 58, 15.5, _guInk);
        _disc(canvas, 65, 59, 5.6, _guBg);
        _disc(canvas, 31, 60, 10, _guInk);
        _disc(canvas, 31, 61, 3.8, _guBg);
        _line(canvas, 41, 59, 48.5, 59, _guInk, 4.5);
        _line(canvas, 21, 59, 15, 59, _guInk, 4);
        _line(canvas, 79.5, 59, 85.5, 59, _guInk, 4);
        _line(canvas, 42, 78.5, 56, 78.5, _guMouth, 5.5);
    }
  }

  void _hair(Canvas canvas, Color color) {
    canvas.drawPath(
      Path()
        ..moveTo(22, 14)
        ..lineTo(36, 38)
        ..lineTo(50, 14)
        ..lineTo(64, 38)
        ..lineTo(78, 14),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _disc(Canvas canvas, double cx, double cy, double r, Color color) {
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = color);
  }

  void _line(
    Canvas canvas,
    double x1,
    double y1,
    double x2,
    double y2,
    Color color,
    double width,
  ) {
    canvas.drawLine(
      Offset(x1, y1),
      Offset(x2, y2),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  /// 起点 / 控制点 / 终点的二次曲线（和 SVG 的 Q 一致）。
  void _quad(
    Canvas canvas,
    double x0,
    double y0,
    double x1,
    double y1,
    double x2,
    double y2,
    Color color,
    double width,
  ) {
    canvas.drawPath(
      Path()
        ..moveTo(x0, y0)
        ..quadraticBezierTo(x1, y1, x2, y2),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_FacePainter oldDelegate) => oldDelegate.iconId != iconId;
}
