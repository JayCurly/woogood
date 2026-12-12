import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import 'reading_page.dart';
import 'writing_page.dart';

/// 「读写」页：把阅读和写作放在同一个标签里，避免底部导航过长。
class ReadingWritingPage extends StatelessWidget {
  const ReadingWritingPage({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.surface,
            child: const TabBar(
              tabs: [
                Tab(text: '阅读', icon: Icon(Icons.article_outlined, size: 18)),
                Tab(text: '写作', icon: Icon(Icons.edit_note, size: 18)),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                ReadingPage(controller: controller),
                WritingPage(controller: controller),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
