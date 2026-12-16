import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/favorites_repository.dart';
import '../../data/study_models.dart';
import '../../services/free_credits.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/favorite_button.dart';
import 'recycle_bin_page.dart';

class WordsPage extends StatefulWidget {
  const WordsPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<WordsPage> createState() => _WordsPageState();
}

class _WordsPageState extends State<WordsPage> {
  final _searchController = TextEditingController();
  _WordSort _sort = _WordSort.added;
  var _descending = true;
  var _selecting = false;
  final Set<String> _selected = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final accent = widget.controller.settings?.audioAccent ?? 'uk';
      for (final item in widget.controller.words.take(20)) {
        widget.controller.pronunciation.prepare(
          item.word.word,
          accent: accent,
        );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _beginSelection(String id) {
    setState(() {
      _selecting = true;
      _selected.add(id);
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

  void _selectAll(List<WordListItem> words) {
    setState(() {
      _selected
        ..clear()
        ..addAll(words.map((item) => item.word.id));
    });
  }

  Future<void> _deleteSelected() async {
    if (_selected.isEmpty) return;
    final count = _selected.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除错词'),
        content: Text('把选中的 $count 个词放进回收站？30 天内可以恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await widget.controller.deleteWords(_selected.toList());
      if (!mounted) return;
      _exitSelection();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已放进回收站：$count 个词')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('没能删除：$error，稍后再试一次？')));
    }
  }

  Future<void> _openRecycleBin() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => RecycleBinPage(controller: widget.controller),
      ),
    );
    if (!mounted) return;
    widget.controller.searchWords(_searchController.text);
  }

  List<WordListItem> _sorted(List<WordListItem> words) {
    final list = [...words];
    list.sort((a, b) {
      final result = switch (_sort) {
        _WordSort.added => a.word.createdAt.compareTo(b.word.createdAt),
        _WordSort.errors =>
          (a.word.appWrongCount + a.word.shanbayUnknownTotal).compareTo(
            b.word.appWrongCount + b.word.shanbayUnknownTotal,
          ),
      };
      return _descending ? -result : result;
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final words = _sorted(widget.controller.words);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    10,
                    AppSpacing.page,
                    4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _searchController,
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: '搜索错词库',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          prefixIcon: const Icon(Icons.search, size: 18),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: '清空',
                                  onPressed: () {
                                    _searchController.clear();
                                    widget.controller.searchWords('');
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.clear),
                                ),
                        ),
                        onChanged: (value) {
                          setState(() {});
                          widget.controller.searchWords(value);
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _CompactWordAction(
                              icon: Icons.add,
                              label: '添加',
                              tooltip: '手动添加一个错词',
                              onTap: widget.controller.busy ? null : _addWord,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _CompactWordAction(
                              icon: Icons.file_upload_outlined,
                              label: 'CSV',
                              tooltip: '导入扇贝导出的 CSV',
                              onTap: widget.controller.busy ? null : _importCsv,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _CompactWordAction(
                              icon: Icons.auto_fix_high,
                              label: '补全',
                              tooltip: '用 AI 补全缺失的音标和释义',
                              onTap: widget.controller.busy
                                  ? null
                                  : _fillDefinitions,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _CompactWordAction(
                              icon: Icons.sell_outlined,
                              label: '标签',
                              tooltip: '按词典标签导入单词到复习队列',
                              onTap: widget.controller.busy
                                  ? null
                                  : _importByTags,
                            ),
                          ),
                        ],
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
                      Text(
                        '共 ${words.length} 个词 · 长按多选',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: _selecting ? '正在多选' : '多选删除',
                        visualDensity: VisualDensity.compact,
                        onPressed: _selecting
                            ? null
                            : () => setState(() {
                                _selecting = true;
                                _selected.clear();
                              }),
                        icon: const Icon(Icons.checklist, size: 18),
                      ),
                      IconButton(
                        tooltip: '回收站',
                        visualDensity: VisualDensity.compact,
                        onPressed: _openRecycleBin,
                        icon: const Icon(Icons.delete_outline, size: 18),
                      ),
                      DropdownButton<_WordSort>(
                        value: _sort,
                        underline: const SizedBox.shrink(),
                        isDense: true,
                        style: Theme.of(context).textTheme.bodySmall,
                        items: const [
                          DropdownMenuItem(
                            value: _WordSort.added,
                            child: Text('按加入时间'),
                          ),
                          DropdownMenuItem(
                            value: _WordSort.errors,
                            child: Text('按错误次数'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _sort = value);
                        },
                      ),
                      IconButton(
                        tooltip: _descending ? '逆序（点击改正序）' : '正序（点击改逆序）',
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            setState(() => _descending = !_descending),
                        icon: Icon(
                          _descending
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (_selecting)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      0,
                      AppSpacing.page,
                      8,
                    ),
                    child: Row(
                      children: [
                        TextButton.icon(
                          onPressed: _exitSelection,
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text('取消'),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '已选 ${_selected.length} 个',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => _selectAll(words),
                          child: const Text('全选'),
                        ),
                        FilledButton.icon(
                          onPressed: _selected.isEmpty ? null : _deleteSelected,
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('删除'),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: words.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 52,
                                color: Theme.of(context).colorScheme.primary
                                    .withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 12),
                              const Text('还没有错词'),
                              const SizedBox(height: 4),
                              Text(
                                '导入 CSV、用「补全」补齐释义，或手动添加一个词。',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.page,
                            0,
                            AppSpacing.page,
                            AppSpacing.page,
                          ),
                          itemCount: words.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) => _WordTile(
                            item: words[index],
                            accent:
                                widget.controller.settings?.audioAccent ?? 'uk',
                            selecting: _selecting,
                            selected: _selected.contains(words[index].word.id),
                            onLongPress: () =>
                                _beginSelection(words[index].word.id),
                            onTap: _selecting
                                ? () => _toggleSelected(words[index].word.id)
                                : null,
                            favorite: FavoriteButton(
                              controller: widget.controller,
                              draft: FavoriteDraft(
                                kind: FavoriteKind.word,
                                refId: words[index].word.id,
                                title: words[index].word.word,
                                subtitle: words[index].word.phonetic,
                                content: words[index].summary,
                                extra: {
                                  'note': words[index].word.note,
                                  'source': 'library',
                                },
                              ),
                            ),
                            onSpeak: () async {
                              final word = words[index].word;
                              final accent =
                                  widget.controller.settings?.audioAccent ??
                                  'uk';
                              final ok = await widget.controller.pronunciation
                                  .speak(
                                    word: word.word,
                                    url: accent == 'uk'
                                        ? word.audioUkUrl
                                        : word.audioUsUrl,
                                    accent: accent,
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
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _addWord() async {
    final result = await showDialog<(String, String)?>(
      context: context,
      builder: (context) => const _AddWordDialog(),
    );
    if (result == null || !mounted) return;

    try {
      final word = await widget.controller.addWord(result.$1, note: result.$2);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(word == null ? '这个词好像不太对，换一个试试？' : '已保存 ${word.word}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('没能添加：$error')));
    }
  }

  Future<void> _importByTags() async {
    final result = await showDialog<({int added, int skipped})>(
      context: context,
      builder: (context) =>
          _DictionaryTagImportDialog(controller: widget.controller),
    );
    if (result == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '已导入 ${result.added} 个单词到复习队列，跳过 ${result.skipped} 个已在词库',
        ),
      ),
    );
  }

  Future<void> _fillDefinitions() async {
    final controller = widget.controller;
    final missing = controller.words
        .where((item) => item.word.phonetic.isEmpty || item.word.translation.isEmpty)
        .toList(growable: false);
    if (missing.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('每个词都有音标和释义啦')),
      );
      return;
    }

    final count = missing.length > FreeCreditRules.maxEnrichBatch
        ? FreeCreditRules.maxEnrichBatch
        : missing.length;
    final hint = controller.signedIn
        ? '登录账号时优先用免费积分，每词 1 分；用自己的 Key 不扣分。'
        : '还没有登录，将使用你自己配置的 AI Key。';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('补全释义'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('有 ${missing.length} 个词缺音标或中文释义，本次补全 $count 个。'),
              const SizedBox(height: 8),
              Text(hint, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('开始补全'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final navigator = Navigator.of(context, rootNavigator: true);
    var closed = false;
    void closeProgress() {
      if (closed) return;
      closed = true;
      navigator.pop();
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text('正在补全 $count 个词，请稍候…')),
          ],
        ),
      ),
    );

    try {
      final updated = await controller.fillMissingDefinitions();
      closeProgress();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated == 0
                ? '这次没补到新内容，稍后再试？'
                : '补全完成：更新 $updated 个词',
          ),
        ),
      );
    } catch (error) {
      closeProgress();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('这次没补全：$error，稍后再试？')));
    }
  }

  Future<void> _importCsv() async {
    try {
      final preview = await widget.controller.pickCsvPreview();
      if (preview == null || !mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => _ImportPreviewDialog(preview: preview),
      );
      if (confirmed != true || !mounted) return;

      final result = await widget.controller.confirmImport(preview);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '导入完成：新增 ${result.wordsCreated} 词，更新 ${result.recordsChanged} 条记录，跳过 ${result.rowsSkipped} 行。',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('这次没导入成功：$error')));
    }
  }
}

class _CompactWordAction extends StatelessWidget {
  const _CompactWordAction({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final color = enabled
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).disabledColor;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: color.withValues(alpha: enabled ? 0.5 : 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.0,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({
    required this.item,
    required this.accent,
    required this.favorite,
    required this.onSpeak,
    this.selecting = false,
    this.selected = false,
    this.onLongPress,
    this.onTap,
  });

  final WordListItem item;
  final String accent;
  final Widget favorite;
  final VoidCallback onSpeak;
  final bool selecting;
  final bool selected;
  final VoidCallback? onLongPress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final word = item.word;
    final primary = Theme.of(context).colorScheme.primary;
    return Card(
      color: selected ? primary.withValues(alpha: 0.06) : null,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (selecting) ...[
                    Icon(
                      selected ? Icons.check_circle : Icons.circle_outlined,
                      size: 20,
                      color: selected
                          ? primary
                          : Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      word.word,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  _DueBadge(dueAt: item.state.dueAt),
                  if (!selecting) ...[
                    IconButton(
                      tooltip: accent == 'uk' ? '播放英音' : '播放美音',
                      onPressed: onSpeak,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.volume_up_outlined, size: 20),
                    ),
                    favorite,
                  ],
                ],
              ),
              if (word.phonetic.isNotEmpty)
                Text(
                  word.phonetic,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const SizedBox(height: 8),
              Text(
                item.summary.isEmpty ? '词库中暂无释义' : item.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(height: 1.5),
              ),
              const SizedBox(height: 8),
              Text(
                '扇贝 ${word.shanbayUnknownTotal} · '
                'App 错 ${word.appWrongCount} · '
                '复习 ${word.appReviewCount}',
                style: TextStyle(fontSize: 11.5, color: context.appColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DueBadge extends StatelessWidget {
  const _DueBadge({required this.dueAt});

  final DateTime dueAt;

  @override
  Widget build(BuildContext context) {
    final due = dueAt.toLocal();
    final difference = due.difference(DateTime.now());
    final String label;
    final Color color;
    if (difference.isNegative) {
      label = '待复习';
      color = context.appColors.danger;
    } else if (difference.inDays < 1) {
      label = '今天';
      color = context.appColors.warning;
    } else if (difference.inDays <= 3) {
      label = '${difference.inDays} 天后';
      color = Theme.of(context).colorScheme.primary;
    } else {
      label = '${due.month}/${due.day}';
      color = context.appColors.muted;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        // 用统一的淡底函数：深色主题自动提高透明度，夜里才看得见
        color: context.appColors.soft(color),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _AddWordDialog extends StatefulWidget {
  const _AddWordDialog();

  @override
  State<_AddWordDialog> createState() => _AddWordDialogState();
}

class _AddWordDialogState extends State<_AddWordDialog> {
  final _wordController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _wordController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('手动添加错词'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _wordController,
              autofocus: true,
              decoration: const InputDecoration(labelText: '单词'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(labelText: '个人笔记（可选）'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context)
              .pop((_wordController.text.trim(), _noteController.text.trim())),
          child: const Text('保存'),
        ),
      ],
    );
  }
}

class _ImportPreviewDialog extends StatelessWidget {
  const _ImportPreviewDialog({required this.preview});

  final ImportPreview preview;

  @override
  Widget build(BuildContext context) {
    final shownRows = preview.rows.take(15).toList();
    return AlertDialog(
      title: Text('导入预览：${preview.fileName}'),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '有效 ${preview.rows.length} 行，无效 ${preview.errors.length} 行。',
              ),
              const SizedBox(height: 12),
              if (preview.errors.isNotEmpty) ...[
                Text('无法导入的行', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                ...preview.errors.take(8).map((error) => Text('• $error')),
                const SizedBox(height: 12),
              ],
              if (shownRows.isNotEmpty) ...[
                Text(
                  '前 ${shownRows.length} 行',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                ...shownRows.map(
                  (row) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      '${row.word}  ·  ${row.sourceDate}  ·  不认识 ${row.unknownCount} 次',
                    ),
                  ),
                ),
                if (preview.rows.length > shownRows.length)
                  Text('……其余 ${preview.rows.length - shownRows.length} 行未显示'),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: preview.isValid
              ? () => Navigator.of(context).pop(true)
              : null,
          child: const Text('确认导入'),
        ),
      ],
    );
  }
}

class _DictionaryTagImportDialog extends StatefulWidget {
  const _DictionaryTagImportDialog({required this.controller});

  final AppController controller;

  @override
  State<_DictionaryTagImportDialog> createState() =>
      _DictionaryTagImportDialogState();
}

class _DictionaryTagImportDialogState
    extends State<_DictionaryTagImportDialog> {
  static const _tags = [
    ('cet4', '四级'),
    ('cet6', '六级'),
    ('ky', '考研'),
    ('ielts', '雅思'),
    ('toefl', '托福'),
    ('gre', 'GRE'),
    ('gk', '高考'),
    ('zk', '中考'),
  ];
  final Set<String> _selected = {'cet4'};
  var _limit = 100;
  int? _count;
  var _counting = false;
  var _importing = false;
  String? _error;
  var _requestId = 0;

  @override
  void initState() {
    super.initState();
    _updateCount();
  }

  Future<void> _updateCount() async {
    final request = ++_requestId;
    if (_selected.isEmpty) {
      setState(() {
        _count = 0;
        _counting = false;
      });
      return;
    }
    setState(() {
      _counting = true;
      _error = null;
    });
    try {
      final count = await widget.controller.dictionaryTagCount(
        _selected.toList(),
      );
      if (!mounted || request != _requestId) return;
      setState(() {
        _count = count;
        _counting = false;
      });
    } catch (error) {
      if (!mounted || request != _requestId) return;
      setState(() {
        _counting = false;
        _error = '$error';
      });
    }
  }

  Future<void> _import() async {
    if (_selected.isEmpty || _importing) return;
    setState(() {
      _importing = true;
      _error = null;
    });
    try {
      final result = await widget.controller.importWordsByTags(
        _selected.toList(),
        limit: _limit,
      );
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _importing = false;
        _error = '$error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('按词典标签导入单词'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '从内置 ECDICT 离线词库按考试标签选词，直接加入复习队列；词库里已有的词会自动跳过。',
                style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final tag in _tags)
                    FilterChip(
                      label: Text(tag.$2),
                      selected: _selected.contains(tag.$1),
                      onSelected: _importing
                          ? null
                          : (selected) {
                              setState(() {
                                if (selected) {
                                  _selected.add(tag.$1);
                                } else {
                                  _selected.remove(tag.$1);
                                }
                              });
                              _updateCount();
                            },
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text('导入数量', style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final option in const [
                    (50, '50 个'),
                    (100, '100 个'),
                    (200, '200 个'),
                    (0, '全部'),
                  ])
                    ChoiceChip(
                      label: Text(option.$2),
                      selected: _limit == option.$1,
                      onSelected: _importing
                          ? null
                          : (_) => setState(() => _limit = option.$1),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _counting
                    ? '正在统计词库…'
                    : _count == null
                    ? '选择标签查看匹配数量'
                    : '词库中匹配 $_count 个词（已存在的导入时会跳过）',
                style: theme.textTheme.bodySmall,
              ),
              if (_limit == 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '全部导入可能较多，同步到云端会稍慢。',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _importing ? null : () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _selected.isEmpty || _importing ? null : _import,
          child: Text(_importing ? '导入中…' : '导入'),
        ),
      ],
    );
  }
}

enum _WordSort { added, errors }
