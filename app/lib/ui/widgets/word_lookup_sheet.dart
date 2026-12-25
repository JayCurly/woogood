import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../core/word_text.dart';
import '../../data/dictionary_repository.dart';

/// 弹出离线词典查词面板；用户点收藏后自动调用 controller.collectWord。
Future<void> showWordLookupSheet({
  required BuildContext context,
  required AppController controller,
  required String word,
  String? sourceTitle,
}) async {
  final trimmed = word.trim();
  if (trimmed.isEmpty) return;
  final entry = await controller.lookupOffline(trimmed);
  if (!context.mounted) return;
  var add = false;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => _WordLookupSheet(
      word: trimmed,
      entry: entry,
      onSpeak: () async {
        final ok = await controller.pronunciation.speak(
          word: trimmed,
          url: '',
          accent: 'us',
        );
        if (!ok && sheetContext.mounted) {
          ScaffoldMessenger.of(sheetContext).showSnackBar(
            const SnackBar(
              content: Text(
                '没有播放出声音：请检查网络，并在系统设置里启用英文文字转语音（TTS）语音包',
              ),
            ),
          );
        }
      },
      onFreeLookup: () => controller.freeLookupWord(trimmed),
      onAdd: () async {
        add = true;
        Navigator.of(sheetContext).pop();
      },
      onAddToReview: (entry) async {
        try {
          final word = await controller.addDictionaryWordToReview(entry);
          if (word == null) return false;
          if (sheetContext.mounted) {
            Navigator.of(sheetContext).pop();
          }
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('已加入复习队列：${word.word}')),
            );
          }
          return true;
        } catch (error) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('没能加入复习队列：$error')),
            );
          }
          return false;
        }
      },
    ),
  );
  if (!context.mounted || !add) return;
  await controller.collectWord(trimmed, sourceTitle: sourceTitle ?? '');
  if (!context.mounted) return;
  final auto = controller.autoAddFavoriteWordToReview;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(auto ? '已收藏并加入复习队列：$trimmed' : '已收藏到单词收藏夹：$trimmed'),
    ),
  );
}

class _WordLookupSheet extends StatefulWidget {
  const _WordLookupSheet({
    required this.word,
    required this.entry,
    required this.onAdd,
    required this.onSpeak,
    required this.onFreeLookup,
    required this.onAddToReview,
  });

  final String word;
  final DictionaryEntry? entry;
  final Future<void> Function() onAdd;
  final Future<void> Function() onSpeak;
  final Future<DictionaryEntry?> Function() onFreeLookup;
  final Future<bool> Function(DictionaryEntry entry) onAddToReview;

  @override
  State<_WordLookupSheet> createState() => _WordLookupSheetState();
}

class _WordLookupSheetState extends State<_WordLookupSheet> {
  DictionaryEntry? _entry;
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  Future<void> _freeLookup() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final entry = await widget.onFreeLookup();
      if (!mounted) return;
      setState(() {
        _entry = entry;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entry = _entry;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.word,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              if (entry != null)
                IconButton(
                  tooltip: '朗读',
                  onPressed: widget.onSpeak,
                  icon: const Icon(Icons.volume_up),
                ),
            ],
          ),
          if (entry == null) ...[
            const SizedBox(height: 8),
            Text('离线词典里没有这个词。', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 6),
            Text(
              '可以用每日免费积分让 AI 补一份音标和释义（登录后可用，每词 1 分）。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: _busy ? null : _freeLookup,
              icon: _busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome, size: 18),
              label: Text(_busy ? '查询中…' : 'AI 查词（免费积分）'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: scheme.error, fontSize: 12),
              ),
            ],
          ] else ...[
            if (entry.phonetic.isNotEmpty)
              Text(
                entry.phonetic,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            const SizedBox(height: 10),
            if (entry.translation.isNotEmpty)
              Text(
                entry.translation,
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
            if (entry.definition.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                entry.definition,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: widget.onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('收藏单词'),
              ),
              if (entry != null)
                OutlinedButton.icon(
                  onPressed: () => widget.onAddToReview(entry),
                  icon: const Icon(Icons.school_outlined, size: 18),
                  label: const Text('加入复习'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 编辑页随手查词：底部面板里搜索离线词典，可朗读、插入正文、收藏或加入复习。
Future<void> showDictionaryHelperSheet({
  required BuildContext context,
  required AppController controller,
  ValueChanged<String>? onInsertWord,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: _DictionaryHelperSheet(
        controller: controller,
        onInsertWord: onInsertWord,
      ),
    ),
  );
}

class _DictionaryHelperSheet extends StatefulWidget {
  const _DictionaryHelperSheet({
    required this.controller,
    this.onInsertWord,
  });

  final AppController controller;
  final ValueChanged<String>? onInsertWord;

  @override
  State<_DictionaryHelperSheet> createState() => _DictionaryHelperSheetState();
}

class _DictionaryHelperSheetState extends State<_DictionaryHelperSheet> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<DictionaryEntry> _results = const [];
  var _loading = false;
  var _searched = false;
  var _requestId = 0;
  String? _error;
  final Set<String> _inReview = <String>{};

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _requestId += 1;
    _debounce = Timer(const Duration(milliseconds: 250), () => _search(value));
  }

  Future<void> _search(String raw) async {
    final query = raw.trim();
    final request = ++_requestId;
    if (query.isEmpty) {
      if (!mounted) return;
      setState(() {
        _results = const [];
        _inReview.clear();
        _loading = false;
        _searched = false;
        _error = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await widget.controller.searchDictionary(query);
      final inReview = <String>{};
      for (final entry in results) {
        if (await widget.controller.isWordInLibrary(entry.word)) {
          inReview.add(normalizeWord(entry.word));
        }
      }
      if (!mounted || request != _requestId) return;
      setState(() {
        _results = results;
        _inReview
          ..clear()
          ..addAll(inReview);
        _loading = false;
        _searched = true;
      });
    } catch (error) {
      if (!mounted || request != _requestId) return;
      setState(() {
        _loading = false;
        _searched = true;
        _error = '$error';
      });
    }
  }

  Future<void> _toggleFavorite(DictionaryEntry entry) async {
    try {
      final added = await widget.controller.toggleDictionaryWordFavorite(entry);
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(added ? '已收藏到单词收藏夹' : '已取消收藏'),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('收藏失败：$error')));
    }
  }

  Future<void> _addToReview(DictionaryEntry entry) async {
    try {
      final word = await widget.controller.addDictionaryWordToReview(entry);
      if (!mounted) return;
      if (word == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('这个单词没能加入复习队列')),
        );
        return;
      }
      setState(() => _inReview.add(normalizeWord(entry.word)));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已加入复习队列：${word.word}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('没能加入复习队列：$error')));
    }
  }

  Future<void> _speak(DictionaryEntry entry) async {
    final ok = await widget.controller.pronunciation.speak(
      word: entry.word,
      url: '',
      accent: 'us',
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('没有播放出声音：请检查网络或系统 TTS 语音包')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final height = MediaQuery.sizeOf(context).height * 0.68;
    return SizedBox(
      height: height,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _query,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    textAlignVertical: TextAlignVertical.center,
                    onChanged: _onChanged,
                    onSubmitted: _search,
                    decoration: InputDecoration(
                      hintText: '查英文单词、前缀或中文意思',
                      isDense: false,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _query.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: '清空',
                              onPressed: () {
                                _debounce?.cancel();
                                _query.clear();
                                _search('');
                              },
                              icon: const Icon(Icons.clear),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: _query.text.trim().isEmpty
                ? Center(
                    child: Text(
                      '输入英文或中文意思查词，不用离开编辑页。',
                      style: theme.textTheme.bodySmall,
                    ),
                  )
                : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('查词失败：$_error'),
                    ),
                  )
                : _searched && _results.isEmpty
                ? Center(
                    child: Text(
                      '离线词典里没有找到，检查一下拼写或中文意思。',
                      style: theme.textTheme.bodySmall,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: _results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final entry = _results[index];
                      final favorited = widget.controller.isWordFavorited(
                        entry.word,
                      );
                      final inReview = _inReview.contains(
                        normalizeWord(entry.word),
                      );
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.32,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.word,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      if (entry.phonetic.isNotEmpty)
                                        Text(
                                          entry.phonetic,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: '朗读',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _speak(entry),
                                  icon: const Icon(
                                    Icons.volume_up_outlined,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                            if (entry.translation.trim().isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  entry.translation.trim(),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 2,
                              children: [
                                if (widget.onInsertWord != null)
                                  TextButton(
                                    onPressed: () {
                                      widget.onInsertWord!(entry.word);
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text('插入正文'),
                                  ),
                                TextButton(
                                  onPressed: () => _toggleFavorite(entry),
                                  child: Text(favorited ? '已收藏' : '收藏'),
                                ),
                                TextButton(
                                  onPressed: inReview
                                      ? null
                                      : () => _addToReview(entry),
                                  child: Text(inReview ? '已在词库' : '加入复习'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
