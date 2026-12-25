import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../core/word_text.dart';
import '../../data/dictionary_repository.dart';
import '../theme/app_spacing.dart';

/// 离线查词页：搜索内置 ECDICT，可只收藏或加入复习队列。
class DictionaryLookupPage extends StatefulWidget {
  const DictionaryLookupPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<DictionaryLookupPage> createState() => _DictionaryLookupPageState();
}

class _DictionaryLookupPageState extends State<DictionaryLookupPage> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<DictionaryEntry> _results = const [];
  final Set<String> _inReview = <String>{};
  String? _error;
  var _loading = false;
  var _searched = false;
  var _requestId = 0;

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
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => _search(value),
    );
  }

  Future<void> _search(String raw) async {
    final query = raw.trim();
    final request = ++_requestId;
    if (query.isEmpty) {
      if (!mounted) return;
      setState(() {
        _results = const [];
        _inReview.clear();
        _error = null;
        _loading = false;
        _searched = false;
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
      final added = await widget.controller.toggleDictionaryWordFavorite(
        entry,
      );
      if (!mounted) return;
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
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                10,
                AppSpacing.page,
                4,
              ),
              child: TextField(
                controller: _query,
                textInputAction: TextInputAction.search,
                textAlignVertical: TextAlignVertical.center,
                onChanged: _onChanged,
                onSubmitted: _search,
                decoration: InputDecoration(
                  hintText: '查词：输入英文单词、前缀或中文意思',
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
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.controller,
                builder: (context, _) {
                  final trimmed = _query.text.trim();
                  if (trimmed.isEmpty) {
                    return _LookupHint(
                      icon: Icons.menu_book_outlined,
                      title: '离线查词',
                      body:
                          '输入英文单词/前缀，或输入中文意思（如「放弃」）查英文单词。\n'
                          '「收藏」只进单词收藏夹；「加入复习」才会进入复习队列。',
                    );
                  }
                  if (_error != null) {
                    return _LookupHint(
                      icon: Icons.error_outline,
                      title: '查词失败',
                      body: _error!,
                    );
                  }
                  if (_searched && _results.isEmpty) {
                    return const _LookupHint(
                      icon: Icons.search_off,
                      title: '没有找到这个词',
                      body: '检查一下拼写或中文意思，或者试试更短的关键词。',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      8,
                      AppSpacing.page,
                      AppSpacing.page,
                    ),
                    itemCount: _results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final entry = _results[index];
                      final favorited = widget.controller.isWordFavorited(
                        entry.word,
                      );
                      final inReview = _inReview.contains(
                        normalizeWord(entry.word),
                      );
                      return Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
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
                                        SelectableText(
                                          entry.word,
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        if (entry.phonetic.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            entry.phonetic,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                        if (entry.tags.trim().isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            _formatTags(entry.tags),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: scheme.primary,
                                                ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: '发音',
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => _speak(entry),
                                    icon: const Icon(
                                      Icons.volume_up_outlined,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                              if (entry.translation.trim().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                SelectableText(
                                  entry.translation.trim(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.6,
                                  ),
                                ),
                              ],
                              if (entry.definition.trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  entry.definition.trim(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.45,
                                  ),
                                ),
                              ],
                              if (entry.exchange.trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  '词形：${entry.exchange.trim()}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _toggleFavorite(entry),
                                    icon: Icon(
                                      favorited
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      size: 18,
                                    ),
                                    label: Text(favorited ? '已收藏' : '收藏'),
                                  ),
                                  const SizedBox(width: 4),
                                  TextButton.icon(
                                    onPressed: inReview
                                        ? null
                                        : () => _addToReview(entry),
                                    icon: Icon(
                                      inReview
                                          ? Icons.check_circle_outline
                                          : Icons.school_outlined,
                                      size: 18,
                                    ),
                                    label: Text(
                                      inReview ? '已在词库' : '加入复习',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTags(String raw) {
    const labels = {
      'zk': '中考',
      'gk': '高考',
      'cet4': '四级',
      'cet6': '六级',
      'ky': '考研',
      'toefl': '托福',
      'ielts': '雅思',
      'gre': 'GRE',
    };
    final parts = raw
        .split(RegExp(r'\s+'))
        .where((tag) => tag.isNotEmpty)
        .map((tag) => labels[tag.toLowerCase()] ?? tag)
        .toList();
    return parts.join(' · ');
  }
}

class _LookupHint extends StatelessWidget {
  const _LookupHint({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: scheme.primary.withValues(alpha: 0.55)),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
