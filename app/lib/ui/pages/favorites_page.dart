import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/favorites_repository.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'favorite_reader_page.dart';

/// 收藏夹：单词、好词好句、文章、练习统一入口。
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

/// 收藏页的筛选分组：短语和句子合并为一个板块。
enum _FavoriteFilter {
  all('全部'),
  word('单词'),
  sentence('句子'),
  article('文章'),
  question('练习');

  const _FavoriteFilter(this.label);

  final String label;

  bool matches(FavoriteItem item) {
    switch (this) {
      case _FavoriteFilter.all:
        return true;
      case _FavoriteFilter.word:
        return item.kind == FavoriteKind.word;
      case _FavoriteFilter.sentence:
        return item.kind == FavoriteKind.phrase ||
            item.kind == FavoriteKind.sentence;
      case _FavoriteFilter.article:
        return item.kind == FavoriteKind.article;
      case _FavoriteFilter.question:
        return item.kind == FavoriteKind.question;
    }
  }
}

class _FavoritesPageState extends State<FavoritesPage> {
  _FavoriteFilter _filter = _FavoriteFilter.all;
  final _pageController = PageController();
  var _selecting = false;
  var _addingReview = false;
  final Set<String> _selected = <String>{};

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _beginSelection(FavoriteItem item) {
    setState(() {
      _selecting = true;
      _selected
        ..clear()
        ..add(item.id);
    });
  }

  void _toggleSelected(String id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  void _exitSelection() {
    setState(() {
      _selecting = false;
      _selected.clear();
    });
  }

  Future<void> _addSelectedToReview() async {
    if (_selected.isEmpty || _addingReview) return;
    final items = widget.controller.favorites
        .where((item) => _selected.contains(item.id))
        .toList();
    setState(() => _addingReview = true);
    try {
      final result = await widget.controller.addFavoriteWordsToReview(items);
      if (!mounted) return;
      _exitSelection();
      final parts = <String>[];
      if (result.added > 0) parts.add('已加入 ${result.added} 个单词');
      if (result.already > 0) parts.add('${result.already} 个已在复习队列');
      if (result.added == 0 && result.already == 0) {
        parts.add('选中的内容里没有收藏的单词');
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(parts.join('，'))),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('没能加入复习队列：$error')));
    } finally {
      if (mounted) setState(() => _addingReview = false);
    }
  }

  Future<void> _addWordToReview(FavoriteItem item) async {
    try {
      final result = await widget.controller.addFavoriteWordsToReview([item]);
      if (!mounted) return;
      final message = result.added > 0
          ? '已加入复习队列：${item.title}'
          : result.already > 0
          ? '${item.title} 已经在复习队列里了'
          : '这个单词没能加入复习队列';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('没能加入复习队列：$error')));
    }
  }

  Future<void> _deleteSelected() async {
    if (_selected.isEmpty) return;
    final count = _selected.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('移出收藏'),
        content: Text('把选中的 $count 条放进回收站？30 天内可以恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('移出收藏'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await widget.controller.removeFavorites(_selected.toList());
      if (!mounted) return;
      _exitSelection();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('已放进回收站：$count 条')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('没能删除：$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final all = widget.controller.favorites;
        final values = _FavoriteFilter.values;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.page,
                    AppSpacing.page,
                    AppSpacing.small,
                  ),
                  child: _selecting
                      ? Row(
                          children: [
                            IconButton(
                              tooltip: '取消',
                              visualDensity: VisualDensity.compact,
                              onPressed: _exitSelection,
                              icon: const Icon(Icons.close),
                            ),
                            Text(
                              '已选 ${_selected.length} 条',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () => setState(() {
                                _selected
                                  ..clear()
                                  ..addAll(
                                    all
                                        .where(_filter.matches)
                                        .map((item) => item.id),
                                  );
                              }),
                              child: const Text('全选'),
                            ),
                            TextButton.icon(
                              onPressed: _selected.isEmpty || _addingReview
                                  ? null
                                  : _addSelectedToReview,
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              icon: const Icon(Icons.school_outlined, size: 18),
                              label: const Text('加入复习'),
                            ),
                            FilledButton.icon(
                              onPressed: _selected.isEmpty
                                  ? null
                                  : _deleteSelected,
                              icon: const Icon(Icons.delete_outline, size: 18),
                              label: const Text('删除'),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Text(
                              '我的收藏',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: '多选',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => setState(() {
                                _selecting = true;
                                _selected.clear();
                              }),
                              icon: const Icon(Icons.checklist, size: 20),
                            ),
                          ],
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.page,
                  ),
                  child: Row(
                    children: [
                      for (var index = 0; index < values.length; index++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: _FilterTab(
                              label: values[index].label,
                              selected: _filter == values[index],
                              onTap: () {
                                setState(() => _filter = values[index]);
                                _pageController.animateToPage(
                                  index,
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOut,
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: values.length,
                    onPageChanged: (index) =>
                        setState(() => _filter = values[index]),
                    itemBuilder: (context, index) {
                      final filter = values[index];
                      final items = all.where(filter.matches).toList();
                      final Widget body;
                      if (items.isEmpty) {
                        body = _EmptyFavorites(
                          filtered: filter != _FavoriteFilter.all,
                        );
                      } else {
                        body = ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.page,
                            0,
                            AppSpacing.page,
                            AppSpacing.cardLarge,
                          ),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, itemIndex) => _FavoriteTile(
                            item: items[itemIndex],
                            controller: widget.controller,
                            selecting: _selecting,
                            selected: _selected.contains(items[itemIndex].id),
                            onToggle: () => _toggleSelected(items[itemIndex].id),
                            onLongPress: () => _beginSelection(items[itemIndex]),
                            onOpen: () => _showDetail(items[itemIndex]),
                            onNote: () => _editNote(items[itemIndex]),
                            onAddReview: () =>
                                _addWordToReview(items[itemIndex]),
                            onDelete: () => _delete(items[itemIndex]),
                          ),
                        );
                      }
                      if (filter != _FavoriteFilter.word) return body;
                      final auto =
                          widget.controller.autoAddFavoriteWordToReview;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.page,
                              0,
                              AppSpacing.page,
                              6,
                            ),
                            child: Text(
                              auto
                                  ? '当前设置：收藏单词会自动加入复习队列'
                                  : '当前设置：收藏单词只进收藏夹，不自动加入复习队列',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          Expanded(child: body),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showDetail(FavoriteItem item) async {
    await widget.controller.ensureExternalFavoriteTranslation(item);
    if (!mounted) return;
    var current = item;
    for (final favorite in widget.controller.favorites) {
      if (favorite.id == item.id) {
        current = favorite;
        break;
      }
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _FavoriteDetailDialog(
        item: current,
        controller: widget.controller,
        onOpenFull: () {
          Navigator.of(dialogContext).push(
            MaterialPageRoute<void>(
              builder: (_) => FavoriteReaderPage(
                controller: widget.controller,
                item: current,
                onEditNote: () => _editNote(current),
              ),
            ),
          );
        },
        onEditNote: () {
          Navigator.of(dialogContext).pop();
          _editNote(current);
        },
      ),
    );
  }

  Future<void> _editNote(FavoriteItem item) async {
    final controller = TextEditingController(text: item.note);
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('收藏笔记'),
        content: SizedBox(
          width: 460,
          child: TextField(
            controller: controller,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText: '记下为什么收藏它、易错的点、自己的联想……',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (note == null) return;
    await widget.controller.updateFavoriteNote(item.id, note);
  }

  Future<void> _delete(FavoriteItem item) async {
    await widget.controller.removeFavorite(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('已从收藏夹移除')));
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: selected ? primary.withValues(alpha: 0.10) : null,
          border: Border.all(
            color: selected ? primary : Theme.of(context).dividerColor,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            color: selected ? primary : null,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({
    required this.item,
    required this.controller,
    required this.onOpen,
    required this.onNote,
    required this.onAddReview,
    required this.onDelete,
    this.selecting = false,
    this.selected = false,
    this.onToggle,
    this.onLongPress,
  });

  final FavoriteItem item;
  final AppController controller;
  final VoidCallback onOpen;
  final VoidCallback onNote;
  final VoidCallback onAddReview;
  final VoidCallback onDelete;
  final bool selecting;
  final bool selected;
  final VoidCallback? onToggle;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Card(
      color: selected ? primary.withValues(alpha: 0.06) : null,
      child: InkWell(
        onTap: selecting ? onToggle : onOpen,
        onLongPress: selecting ? null : onLongPress,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (selecting)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    size: 22,
                    color: selected
                        ? primary
                        : Theme.of(context).colorScheme.outline,
                  ),
                )
              else
                _KindBadge(kind: item.kind),
              if (!selecting) const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                    if (item.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    if (item.content.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                    if (item.note.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.edit_note,
                            size: 15,
                            color: context.appColors.muted,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.note,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: context.appColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (!selecting) ...[
                PopupMenuButton<String>(
                  tooltip: '更多',
                  onSelected: (value) {
                    if (value == 'review') onAddReview();
                    if (value == 'note') onNote();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
                    if (item.kind == FavoriteKind.word)
                      const PopupMenuItem(
                        value: 'review',
                        child: Text('加入复习队列'),
                      ),
                    const PopupMenuItem(value: 'note', child: Text('写笔记')),
                    const PopupMenuItem(value: 'delete', child: Text('移出收藏')),
                  ],
                ),
                if (item.kind == FavoriteKind.word)
                  IconButton(
                    tooltip: '发音',
                    onPressed: () async {
                      final ok = await controller.pronunciation.speak(
                        word: item.title,
                        url: '',
                        accent: 'us',
                      );
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              '没有播放出声音：请检查网络，并在系统设置里启用英文文字转语音（TTS）语音包',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.volume_up, size: 20),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KindBadge extends StatelessWidget {
  const _KindBadge({required this.kind});

  final FavoriteKind kind;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(_iconOf(kind), size: 19, color: primary),
    );
  }
}

IconData _iconOf(FavoriteKind kind) {
  switch (kind) {
    case FavoriteKind.word:
      return Icons.school_outlined;
    case FavoriteKind.phrase:
    case FavoriteKind.sentence:
      return Icons.format_quote;
    case FavoriteKind.article:
      return Icons.article_outlined;
    case FavoriteKind.question:
      return Icons.quiz_outlined;
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border,
              size: 60,
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: 0.5),
            ),
            const SizedBox(height: 14),
            Text(
              filtered ? '这一类还没有收藏' : '收藏夹还是空的',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              filtered ? '切换上方的分类，或者先去收藏几条内容。' : '复习单词、看范文、做题时，点一下书签图标就会出现在这里。',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteDetailDialog extends StatelessWidget {
  const _FavoriteDetailDialog({
    required this.item,
    required this.controller,
    required this.onEditNote,
    required this.onOpenFull,
  });

  final FavoriteItem item;
  final AppController controller;
  final VoidCallback onEditNote;
  final VoidCallback onOpenFull;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(_iconOf(item.kind), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.kind.label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 660,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FavoriteSnapshotView(item: item, controller: controller),
              if (item.note.isNotEmpty) ...[
                const Divider(height: 24),
                Text('我的笔记', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                SelectableText(item.note, style: const TextStyle(height: 1.6)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: favoritePlainText(item)));
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('已复制到剪贴板')));
          },
          icon: const Icon(Icons.copy, size: 16),
          label: const Text('复制'),
        ),
        TextButton.icon(
          onPressed: onEditNote,
          icon: const Icon(Icons.edit_note, size: 18),
          label: const Text('笔记'),
        ),
        TextButton.icon(
          onPressed: onOpenFull,
          icon: const Icon(Icons.open_in_full, size: 16),
          label: const Text('展开全文'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
      ],
    );
  }
}
