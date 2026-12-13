import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/favorites_repository.dart';
import '../../data/study_models.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/favorite_button.dart';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
                    AppSpacing.page,
                    AppSpacing.page,
                    AppSpacing.small,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: '搜索单词',
                          prefixIcon: const Icon(Icons.search),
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
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: widget.controller.busy ? null : _addWord,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('手动添加'),
                          ),
                          OutlinedButton.icon(
                            onPressed: widget.controller.busy
                                ? null
                                : _importDefinitions,
                            icon: const Icon(
                              Icons.text_snippet_outlined,
                              size: 18,
                            ),
                            label: const Text('导入释义'),
                          ),
                          FilledButton.icon(
                            onPressed: widget.controller.busy
                                ? null
                                : _importCsv,
                            icon: const Icon(
                              Icons.file_upload_outlined,
                              size: 18,
                            ),
                            label: const Text('导入 CSV'),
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
                        '共 ${words.length} 个词',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Spacer(),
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
                                '导入 CSV、释义，或手动添加一个词。',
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
                            onSpeak: () {
                              final word = words[index].word;
                              final accent =
                                  widget.controller.settings?.audioAccent ??
                                  'uk';
                              widget.controller.pronunciation.speak(
                                word: word.word,
                                url: accent == 'uk'
                                    ? word.audioUkUrl
                                    : word.audioUsUrl,
                                accent: accent,
                              );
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
        SnackBar(content: Text(word == null ? '请输入有效单词' : '已保存 ${word.word}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('添加失败：$error')));
    }
  }

  Future<void> _importDefinitions() async {
    try {
      final payload = await widget.controller.pickDefinitions();
      if (payload == null || !mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('导入释义：${payload.source}'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('可导入 ${payload.entries.length} 个单词的释义。'),
                if (payload.errors.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    '有 ${payload.errors.length} 条被跳过：',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  ...payload.errors
                      .take(5)
                      .map(
                        (error) => Text(
                          '• $error',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                ],
                const SizedBox(height: 10),
                const Text('只会替换已存在单词的释义，不会新增单词。'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: payload.isValid
                  ? () => Navigator.of(context).pop(true)
                  : null,
              child: const Text('确认导入'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;

      final result = await widget.controller.applyDefinitions(payload);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '释义导入完成：更新 ${result.wordsMatched} 个词、${result.sensesWritten} 条释义，'
            '${result.wordsMissing} 个词不在错词库中。',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('释义导入失败：$error')));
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
          .showSnackBar(SnackBar(content: Text('导入失败：$error')));
    }
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({
    required this.item,
    required this.accent,
    required this.favorite,
    required this.onSpeak,
  });

  final WordListItem item;
  final String accent;
  final Widget favorite;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final word = item.word;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    word.word,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                _DueBadge(dueAt: item.state.dueAt),
                IconButton(
                  tooltip: accent == 'uk' ? '播放英音' : '播放美音',
                  onPressed: onSpeak,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.volume_up_outlined, size: 20),
                ),
                favorite,
              ],
            ),
            if (word.phonetic.isNotEmpty)
              Text(word.phonetic, style: Theme.of(context).textTheme.bodySmall),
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

enum _WordSort { added, errors }
