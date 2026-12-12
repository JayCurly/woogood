import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../navigation/nav_section.dart';
import '../theme/app_spacing.dart';

/// 设置页里的「导航顺序」：调整侧边栏或底部导航的板块顺序。
class NavOrderCard extends StatelessWidget {
  const NavOrderCard({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final order = controller.navOrder;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.swap_vert,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('导航顺序', style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '调整侧边栏或底部导航的顺序。设置在左下角固定，不参与排序；此设置只影响本机。',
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
                          tooltip: MediaQuery.sizeOf(context).width < 520
                              ? '左移'
                              : '上移',
                          onPressed: index == 0
                              ? null
                              : () => _move(index, index - 1),
                          icon: Icon(
                            MediaQuery.sizeOf(context).width < 520
                                ? Icons.keyboard_arrow_left
                                : Icons.keyboard_arrow_up,
                            size: 20,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          tooltip: MediaQuery.sizeOf(context).width < 520
                              ? '右移'
                              : '下移',
                          onPressed: index == order.length - 1
                              ? null
                              : () => _move(index, index + 1),
                          icon: Icon(
                            MediaQuery.sizeOf(context).width < 520
                                ? Icons.keyboard_arrow_right
                                : Icons.keyboard_arrow_down,
                            size: 20,
                          ),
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
      },
    );
  }

  Future<void> _move(int from, int to) async {
    final order = [...controller.navOrder];
    final item = order.removeAt(from);
    order.insert(to, item);
    await controller.setNavOrder(order);
  }
}
