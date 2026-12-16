import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../navigation/nav_section.dart';
import '../theme/app_spacing.dart';

/// 设置页里的「导航顺序」。
///
/// 手机端只排底部 5 个图标（一行，长按拖动），统计固定在右上角；
/// 电脑端是侧边栏，用上下箭头调整 6 个板块。
class NavOrderCard extends StatelessWidget {
  const NavOrderCard({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final wide = MediaQuery.sizeOf(context).width >= 520;
        return wide ? _desktop(context) : _mobile(context);
      },
    );
  }

  Widget _mobile(BuildContext context) {
    final order = controller.navOrder
        .where(
          (section) =>
              section != NavSection.stats && section != NavSection.favorites,
        )
        .toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context),
            const SizedBox(height: 6),
            Text(
              '长按图标拖动换位。收藏和学习统计固定在右上角，不参与排序；此设置只影响本机。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth / order.length;
                return SizedBox(
                  height: 64,
                  child: ReorderableListView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    onReorderItem: _reorderMobile,
                    children: [
                      for (var index = 0; index < order.length; index++)
                        SizedBox(
                          key: ValueKey(order[index].id),
                          width: width,
                          child: ReorderableDelayedDragStartListener(
                            index: index,
                            child: _NavChip(section: order[index]),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () =>
                    controller.setNavOrder(NavSection.defaultOrder),
                icon: const Icon(Icons.restart_alt, size: 18),
                label: const Text('恢复默认'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _desktop(BuildContext context) {
    final order = controller.navOrder;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context),
            const SizedBox(height: 6),
            Text(
              '调整侧边栏的顺序。设置在左下角固定，不参与排序；此设置只影响本机。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            for (var index = 0; index < order.length; index++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                visualDensity: VisualDensity.compact,
                leading: Icon(
                  order[index].icon,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(order[index].label),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: '上移',
                      onPressed: index == 0
                          ? null
                          : () => _move(index, index - 1),
                      icon: const Icon(Icons.keyboard_arrow_up, size: 20),
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      tooltip: '下移',
                      onPressed: index == order.length - 1
                          ? null
                          : () => _move(index, index + 1),
                      icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () =>
                    controller.setNavOrder(NavSection.defaultOrder),
                icon: const Icon(Icons.restart_alt, size: 18),
                label: const Text('恢复默认'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.swap_vert, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text('导航顺序', style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }

  Future<void> _reorderMobile(int oldIndex, int newIndex) async {
    final order = controller.navOrder
        .where(
          (section) =>
              section != NavSection.stats && section != NavSection.favorites,
        )
        .toList();
    if (newIndex == oldIndex) return;
    final item = order.removeAt(oldIndex);
    order.insert(newIndex, item);
    await controller.setNavOrder([
      ...order,
      NavSection.favorites,
      NavSection.stats,
    ]);
  }

  Future<void> _move(int from, int to) async {
    final order = [...controller.navOrder];
    final item = order.removeAt(from);
    order.insert(to, item);
    await controller.setNavOrder(order);
  }
}

class _NavChip extends StatelessWidget {
  const _NavChip({required this.section});

  final NavSection section;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(section.icon, size: 24, color: primary),
        const SizedBox(height: 6),
        Text(
          section.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11),
        ),
      ],
    );
  }
}
