import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/icon_switch.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'theme_mark.dart';

/// 设置页里的「应用图标」区块：四套预设，手动选，不跟主题走。
class IconPickerCard extends StatelessWidget {
  const IconPickerCard({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final supported = IconSwitch.supported;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.apps_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('应用图标', style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  supported
                      ? '单独选一个桌面图标，换主题不会跟着变。部分手机需要几秒或重启桌面才刷新。'
                      : 'Windows 的 exe 图标在编译时固定，这里的选择只在 Android 上生效。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 480 ? 4 : 2;
                    final width =
                        (constraints.maxWidth - 12 * (columns - 1)) / columns;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final id in IconSwitch.options)
                          SizedBox(
                            width: width,
                            child: _IconTile(
                              iconId: id,
                              selected: controller.iconId == id,
                              onTap: supported
                                  ? () => controller.setAppIcon(id)
                                  : null,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.iconId,
    required this.selected,
    required this.onTap,
  });

  final String iconId;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.byId(IconSwitch.paletteIdOf(iconId));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? palette.primary : palette.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            ThemeMark(palette: palette, size: 44),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  IconSwitch.labelOf(iconId),
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.check_circle, size: 14, color: palette.primary),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
