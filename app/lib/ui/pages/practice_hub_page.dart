import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../theme/app_spacing.dart';
import 'reading_page.dart';
import 'writing_page.dart';

/// 「练习」页：阅读题和写作合并，用分段按钮或左右滑动切换。
class PracticeHubPage extends StatefulWidget {
  const PracticeHubPage({
    super.key,
    required this.controller,
    this.onSwipeSection,
  });

  final AppController controller;

  /// 在最左侧/最右侧继续往外滑时，切换到相邻导航板块。
  final ValueChanged<int>? onSwipeSection;

  @override
  State<PracticeHubPage> createState() => PracticeHubPageState();
}

class PracticeHubPageState extends State<PracticeHubPage> {
  var _tab = 0;

  /// 供「今日」页跳转时指定打开阅读还是写作。
  void selectTab(int tab) {
    if (tab != _tab) setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
                    label: Text('阅读题'),
                    icon: Icon(Icons.article_outlined, size: 16),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('写作'),
                    icon: Icon(Icons.edit_note, size: 16),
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
                ReadingPage(controller: widget.controller),
                WritingPage(controller: widget.controller),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
