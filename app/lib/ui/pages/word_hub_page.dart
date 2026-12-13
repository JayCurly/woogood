import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../theme/app_spacing.dart';
import 'review_page.dart';
import 'words_page.dart';

/// 「单词」页：用紧凑的分段按钮在复习和错词库之间切换。
class WordHubPage extends StatefulWidget {
  const WordHubPage({
    super.key,
    required this.controller,
    this.active = true,
    this.onSwipeSection,
  });

  final AppController controller;

  /// 外层导航是否停在「单词」。只有停在这里时，复习页才接管键盘快捷键。
  final bool active;

  /// 在复习/错词库最边缘继续往外滑时，切换导航板块。
  final ValueChanged<int>? onSwipeSection;

  @override
  State<WordHubPage> createState() => _WordHubPageState();
}

class _WordHubPageState extends State<WordHubPage> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // 左滑进错词库、右滑回复习；已经在最边缘时继续滑就换导航板块。
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() < 80) return;
        final toNext = velocity < 0;
        if (toNext && _tab == 0) {
          setState(() => _tab = 1);
          return;
        }
        if (!toNext && _tab == 1) {
          setState(() => _tab = 0);
          return;
        }
        widget.onSwipeSection?.call(toNext ? 1 : -1);
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              12,
              AppSpacing.page,
              4,
            ),
            child: Center(
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('复习'),
                    icon: Icon(Icons.school_outlined, size: 16),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('错词库'),
                    icon: Icon(Icons.menu_book_outlined, size: 16),
                  ),
                ],
                selected: {_tab},
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  setState(() => _tab = selection.first);
                },
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _tab,
              children: [
                ReviewPage(
                  controller: widget.controller,
                  active: widget.active && _tab == 0,
                  onOpenLibrary: () => setState(() => _tab = 1),
                ),
                WordsPage(controller: widget.controller),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
