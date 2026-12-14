import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/favorites_repository.dart';
import '../../data/study_models.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// 回收站：软删除的错词和收藏，30 天内可以恢复或彻底删除。
class RecycleBinPage extends StatefulWidget {
  const RecycleBinPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<RecycleBinPage> createState() => _RecycleBinPageState();
}

enum _BinTab { words, favorites }

class _RecycleBinPageState extends State<RecycleBinPage> {
  var _tab = _BinTab.words;
  var _loading = true;
  var _busy = false;
  var _selecting = false;
  final Set<String> _selected = <String>{};
  List<WordListItem> _words = const [];
  List<FavoriteItem> _favorites = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _switchTab(_BinTab tab) {
    setState(() {
      _tab = tab;
      _selecting = false;
      _selected.clear();
    });
  }

  void _exitSelection() {
    setState(() {
      _selecting = false;
      _selected.clear();
    });
  }

  void _toggle(String id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  void _begin(String id) {
    setState(() {
      _selecting = true;
      _selected.add(id);
    });
  }

  List<String> _visibleIds() {
    return _tab == _BinTab.words
        ? _words.map((item) => item.word.id).toList()
        : _favorites.map((item) => item.id).toList();
  }

  Future<void> _restoreSelected() async {
    if (_selected.isEmpty) return;
    final ids = _selected.toList();
    setState(() => _busy = true);
    try {
      for (final id in ids) {
        if (_tab == _BinTab.words) {
          await widget.controller.restoreWord(id);
        } else {
          await widget.controller.restoreFavorite(id);
        }
      }
      await _load();
      _exitSelection();
      _toast('已恢复 ${ids.length} 条');
    } catch (error) {
      _toast('没能恢复：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _purgeSelected() async {
    if (_selected.isEmpty) return;
    final count = _selected.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('彻底删除'),
        content: Text('选中的 $count 条会从云端和本机一起删除，无法恢复。确定吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('彻底删除'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final ids = _selected.toList();
    setState(() => _busy = true);
    try {
      for (final id in ids) {
        if (_tab == _BinTab.words) {
          await widget.controller.purgeWord(id);
        } else {
          await widget.controller.purgeFavorite(id);
        }
      }
      await _load();
      _exitSelection();
      _toast('已彻底删除 $count 条');
    } catch (error) {
      _toast('$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final words = await widget.controller.recycleWords();
      final favorites = await widget.controller.recycleFavorites();
      if (!mounted) return;
      setState(() {
        _words = words;
        _favorites = favorites;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _toast('读取回收站失败：$error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _tab == _BinTab.words ? _words.length : _favorites.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('回收站'),
        actions: [
          if (_selecting)
            TextButton(onPressed: _exitSelection, child: const Text('取消'))
          else ...[
            TextButton(
              onPressed: _loading ? null : _load,
              child: const Text('刷新'),
            ),
            TextButton(
              onPressed: () => setState(() {
                _selecting = true;
                _selected.clear();
              }),
              child: const Text('多选'),
            ),
          ],
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  12,
                  AppSpacing.page,
                  4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _TabButton(
                            label: '错词 ${_words.length}',
                            selected: _tab == _BinTab.words,
                            onTap: () => _switchTab(_BinTab.words),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _TabButton(
                            label: '收藏 ${_favorites.length}',
                            selected: _tab == _BinTab.favorites,
                            onTap: () => _switchTab(_BinTab.favorites),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '删除的内容会保留 30 天，恢复后复习进度和笔记都还在。'
                      '彻底删除会同时删掉云端和本机，无法恢复。',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (_selecting) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '已选 ${_selected.length} 条',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          TextButton(
                            onPressed: () => setState(() {
                              _selected
                                ..clear()
                                ..addAll(_visibleIds());
                            }),
                            child: const Text('全选'),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: _busy || _selected.isEmpty
                                ? null
                                : _restoreSelected,
                            icon: const Icon(Icons.restore, size: 18),
                            label: const Text('恢复'),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Theme.of(context)
                                  .colorScheme
                                  .error,
                            ),
                            onPressed: _busy || _selected.isEmpty
                                ? null
                                : _purgeSelected,
                            child: const Text('彻底删除'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : count == 0
                    ? _EmptyBin(isWords: _tab == _BinTab.words)
                    : _tab == _BinTab.words
                    ? ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          8,
                          AppSpacing.page,
                          AppSpacing.page,
                        ),
                        itemCount: _words.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = _words[index];
                          return _BinTile(
                            title: item.word.word,
                            subtitle: item.summary,
                            deletedAt: item.word.deletedAt,
                            busy: _busy,
                            selecting: _selecting,
                            selected: _selected.contains(item.word.id),
                            onToggle: () => _toggle(item.word.id),
                            onLongPress: () => _begin(item.word.id),
                            onRestore: () => _restoreWord(item),
                            onPurge: () => _purgeWord(item),
                          );
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          8,
                          AppSpacing.page,
                          AppSpacing.page,
                        ),
                        itemCount: _favorites.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = _favorites[index];
                          return _BinTile(
                            title: item.title,
                            subtitle: '${item.kind.label} · ${item.subtitle}',
                            deletedAt: item.updatedAt,
                            busy: _busy,
                            selecting: _selecting,
                            selected: _selected.contains(item.id),
                            onToggle: () => _toggle(item.id),
                            onLongPress: () => _begin(item.id),
                            onRestore: () => _restoreFavorite(item),
                            onPurge: () => _purgeFavorite(item),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _restoreWord(WordListItem item) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.controller.restoreWord(item.word.id);
      await _load();
      _toast('已恢复 ${item.word.word}');
    } catch (error) {
      _toast('恢复失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreFavorite(FavoriteItem item) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.controller.restoreFavorite(item.id);
      await _load();
      _toast('已恢复收藏');
    } catch (error) {
      _toast('恢复失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _purgeWord(WordListItem item) async {
    final ok = await _confirmPurge(item.word.word);
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await widget.controller.purgeWord(item.word.id);
      await _load();
      _toast('已彻底删除');
    } catch (error) {
      _toast('$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _purgeFavorite(FavoriteItem item) async {
    final ok = await _confirmPurge(item.title);
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await widget.controller.purgeFavorite(item.id);
      await _load();
      _toast('已彻底删除');
    } catch (error) {
      _toast('$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _confirmPurge(String title) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('彻底删除'),
        content: Text('「$title」会从云端和本机一起删除，无法恢复。确定吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('彻底删除'),
          ),
        ],
      ),
    );
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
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
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: selected ? primary.withValues(alpha: 0.10) : null,
          border: Border.all(
            color: selected ? primary : Theme.of(context).dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: selected ? primary : null,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _BinTile extends StatelessWidget {
  const _BinTile({
    required this.title,
    required this.subtitle,
    required this.deletedAt,
    required this.busy,
    required this.onRestore,
    required this.onPurge,
    this.selecting = false,
    this.selected = false,
    this.onToggle,
    this.onLongPress,
  });

  final String title;
  final String subtitle;
  final DateTime? deletedAt;
  final bool busy;
  final VoidCallback onRestore;
  final VoidCallback onPurge;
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
        onTap: selecting ? onToggle : null,
        onLongPress: selecting ? null : onLongPress,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (selecting) ...[
                    Icon(
                      selected ? Icons.check_circle : Icons.circle_outlined,
                      size: 22,
                      color: selected
                          ? primary
                          : Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: context.appColors.muted,
                  ),
                ),
              ],
              const SizedBox(height: 2),
              Text(
                _deletedLabel(deletedAt),
                style: TextStyle(fontSize: 11, color: context.appColors.muted),
              ),
              if (!selecting) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: busy ? null : onRestore,
                      child: const Text('恢复'),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: busy ? null : onPurge,
                      child: const Text('彻底删除'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _deletedLabel(DateTime? value) {
    if (value == null) return '已删除';
    final local = value.toLocal();
    final days = DateTime.now().difference(local).inDays;
    final date = '${local.month}月${local.day}日';
    if (days <= 0) return '$date 删除（今天）';
    return '$date 删除（$days 天前，30 天后不再显示）';
  }
}

class _EmptyBin extends StatelessWidget {
  const _EmptyBin({required this.isWords});

  final bool isWords;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.delete_outline,
            size: 48,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 10),
          Text(isWords ? '没有删除的错词' : '没有删除的收藏'),
          const SizedBox(height: 4),
          Text(
            '删除后会先放在这里，30 天内都能找回。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
