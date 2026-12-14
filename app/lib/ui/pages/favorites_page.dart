import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/favorites_repository.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// 收藏夹：单词、好词好句、文章、题目统一入口。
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
  question('题目');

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
  double _dragDx = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final all = widget.controller.favorites;
        final items = all.where(_filter.matches).toList();

        return GestureDetector(
          onHorizontalDragStart: (_) => _dragDx = 0,
          onHorizontalDragUpdate: (details) => _dragDx += details.delta.dx,
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            // 慢速滑动只有位移没有速度，所以两个条件满足一个就翻页。
            if (_dragDx.abs() < 30 && velocity.abs() < 80) return;
            final forward = _dragDx.abs() >= 30 ? _dragDx < 0 : velocity < 0;
            final values = _FavoriteFilter.values;
            final index = values.indexOf(_filter);
            final next = (index + (forward ? 1 : -1)).clamp(
              0,
              values.length - 1,
            );
            if (next != index) setState(() => _filter = values[next]);
          },
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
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
                    child: Row(
                      children: [
                        Text(
                          '我的收藏',
                          style: Theme.of(context).textTheme.titleLarge,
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
                        for (final filter in _FavoriteFilter.values)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: _FilterTab(
                                label: filter.label,
                                selected: _filter == filter,
                                onTap: () => setState(() => _filter = filter),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: items.isEmpty
                        ? _EmptyFavorites(
                            filtered: _filter != _FavoriteFilter.all,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.page,
                              0,
                              AppSpacing.page,
                              AppSpacing.cardLarge,
                            ),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) => _FavoriteTile(
                              item: items[index],
                              controller: widget.controller,
                              onOpen: () => _showDetail(items[index]),
                              onNote: () => _editNote(items[index]),
                              onDelete: () => _delete(items[index]),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showDetail(FavoriteItem item) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _FavoriteDetailDialog(
        item: item,
        controller: widget.controller,
        onEditNote: () {
          Navigator.of(context).pop();
          _editNote(item);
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
    required this.onDelete,
  });

  final FavoriteItem item;
  final AppController controller;
  final VoidCallback onOpen;
  final VoidCallback onNote;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _KindBadge(kind: item.kind),
              const SizedBox(width: 12),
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
              PopupMenuButton<String>(
                tooltip: '更多',
                onSelected: (value) {
                  if (value == 'note') onNote();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'note', child: Text('写笔记')),
                  PopupMenuItem(value: 'delete', child: Text('移出收藏')),
                ],
              ),
              if (item.kind == FavoriteKind.word)
                IconButton(
                  tooltip: '发音',
                  onPressed: () => controller.pronunciation.speak(
                    word: item.title,
                    url: '',
                    accent: 'us',
                  ),
                  icon: const Icon(Icons.volume_up, size: 20),
                ),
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
  });

  final FavoriteItem item;
  final AppController controller;
  final VoidCallback onEditNote;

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
              SelectableText(
                item.title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(height: 1.4),
              ),
              if (item.subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (item.content.isNotEmpty) ...[
                const Divider(height: 24),
                SelectableText(
                  item.content,
                  style: TextStyle(
                    fontSize: item.kind == FavoriteKind.article ? 15 : 14,
                    height: item.kind == FavoriteKind.article ? 1.8 : 1.6,
                  ),
                ),
              ],
              if (item.kind == FavoriteKind.question && item.extra.isNotEmpty)
                ..._questionDetail(context),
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
            Clipboard.setData(ClipboardData(text: _copyText()));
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
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
      ],
    );
  }

  List<Widget> _questionDetail(BuildContext context) {
    final answer = (item.extra['answer'] ?? '').toString();
    final evidence = (item.extra['evidence'] ?? '').toString();
    final explanation = (item.extra['explanation'] ?? '').toString();
    return [
      const Divider(height: 24),
      Text('答案：$answer', style: const TextStyle(fontWeight: FontWeight.w600)),
      if (evidence.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text('原文依据', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        SelectableText(
          evidence,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(fontStyle: FontStyle.italic, height: 1.6),
        ),
      ],
      if (explanation.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text('解析', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        SelectableText(explanation, style: const TextStyle(height: 1.6)),
      ],
    ];
  }

  String _copyText() {
    final buffer = StringBuffer(item.title);
    if (item.subtitle.isNotEmpty) buffer.write('\n${item.subtitle}');
    if (item.content.isNotEmpty) buffer.write('\n\n${item.content}');
    if (item.note.isNotEmpty) buffer.write('\n\n笔记：${item.note}');
    return buffer.toString();
  }
}
