import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 主题小图标：底色用主题背景，边框用主色，角落用强调色。
class ThemeMark extends StatelessWidget {
  const ThemeMark({super.key, required this.palette, this.size = 34});

  final AppPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(color: palette.primary, width: 1.6),
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              palette.mark,
              style: TextStyle(
                color: palette.primary,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.48,
                height: 1,
              ),
            ),
          ),
          Positioned(
            right: size * 0.10,
            bottom: size * 0.10,
            child: Container(
              width: size * 0.16,
              height: size * 0.16,
              decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(size * 0.03),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
