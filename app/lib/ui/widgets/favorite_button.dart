import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/favorites_repository.dart';

/// 统一的书签按钮：单词、好词好句、文章、题目都用它。
///
/// 点击后立即写入本地收藏夹并刷新列表，不打断当前阅读或答题。
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.controller,
    required this.draft,
    this.showLabel = false,
    this.size = 20,
  });

  final AppController controller;
  final FavoriteDraft draft;
  final bool showLabel;
  final double size;

  Future<void> _toggle(BuildContext context) async {
    final added = await controller.toggleFavorite(draft);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(added ? '已加入收藏' : '已取消收藏'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final active = controller.isFavorite(draft.kind, draft.refId);
        final icon = Icon(
          active ? Icons.bookmark : Icons.bookmark_border,
          size: size,
          color: active ? Theme.of(context).colorScheme.primary : null,
        );
        final tooltip = active ? '取消收藏' : '收藏';

        if (!showLabel) {
          return IconButton(
            tooltip: tooltip,
            onPressed: () => _toggle(context),
            icon: icon,
            visualDensity: VisualDensity.compact,
          );
        }

        return TextButton.icon(
          onPressed: () => _toggle(context),
          icon: icon,
          label: Text(active ? '已收藏' : '收藏'),
        );
      },
    );
  }
}
