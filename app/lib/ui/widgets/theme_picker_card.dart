import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'theme_mark.dart';

/// 设置页里的「外观」区块：在温故与 WooGood 之间切换。
class ThemePickerCard extends StatelessWidget {
  const ThemePickerCard({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.palette_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('外观', style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '温故取自中文名，温润安静，作为默认主题；WooGood 取自英文名，冷峻有力。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 640 ? 4 : 2;
                    final width =
                        (constraints.maxWidth - 12 * (columns - 1)) / columns;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final palette in AppPalette.all)
                          SizedBox(
                            width: width,
                            child: _PaletteTile(
                              palette: palette,
                              selected: controller.themeId == palette.id,
                              onTap: () => controller.setTheme(palette.id),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const Divider(height: 32),
                Row(
                  children: [
                    Text('字体大小', style: Theme.of(context).textTheme.titleSmall),
                    const Spacer(),
                    Text(
                      '${(controller.textScale * 100).round()}%',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Slider(
                  value: controller.textScale,
                  min: 0.9,
                  max: 1.4,
                  divisions: 10,
                  label: '${(controller.textScale * 100).round()}%',
                  onChanged: controller.setTextScale,
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '温故而知新，可以为师矣。\nThe quick brown fox jumps over the lazy dog.',
                    style: const TextStyle(height: 1.7),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '拖动后所有页面文字立即放大；只影响本机，电脑和手机可分别设置。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PaletteTile extends StatelessWidget {
  const _PaletteTile({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? palette.primary : palette.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  child: ThemeMark(palette: palette, size: 34),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        palette.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        palette.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: palette.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                // 固定预留勾的位置，选中与否都不改变文字宽度，避免某个主题多出一行。
                SizedBox(
                  width: 18,
                  child: selected
                      ? Icon(
                          Icons.check_circle,
                          size: 18,
                          color: palette.primary,
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final color in [
                  palette.background,
                  palette.surface,
                  palette.primary,
                  palette.accent,
                  palette.danger,
                ])
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: palette.divider),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
