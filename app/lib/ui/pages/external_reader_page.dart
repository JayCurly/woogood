import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/annotations_repository.dart';
import '../../data/daily_post_repository.dart';
import '../../data/dictionary_repository.dart';
import '../../data/favorites_repository.dart';
import '../../data/reading_repository.dart';
import '../../services/article_speech.dart';
import '../../services/reading_vocab.dart';
import '../theme/app_spacing.dart';
import '../widgets/annotated_text.dart';
import '../widgets/bilingual_annotated_paragraphs.dart';
import '../widgets/favorite_button.dart';

/// 外刊阅读页：可批注、收藏、查词、看译文、朗读。
class ExternalReaderPage extends StatefulWidget {
  const ExternalReaderPage({
    super.key,
    required this.post,
    required this.controller,
  });

  final ExternalPost post;
  final AppController controller;

  @override
  State<ExternalReaderPage> createState() => _ExternalReaderPageState();
}

class _ExternalReaderPageState extends State<ExternalReaderPage> {
  List<AnnotationItem> _annotations = const [];
  var _showChinese = false;
  var _segmentMode = false;
  var _intensive = false;
  late final ArticleSpeechController _speech;
  late final List<KeyWordItem> _keyWords;
  String? _shownSpeechError;

  String _sourceLabel(String source) {
    final parts = source.split(' · ');
    if (parts.length >= 3 && parts.last.startsWith('http')) {
      return parts.take(parts.length - 1).join(' · ');
    }
    return source;
  }

  String? _sourceUrl(String source) {
    final parts = source.split(' · ');
    if (parts.isEmpty) return null;
    final last = parts.last.trim();
    return last.startsWith('http') ? last : null;
  }

  Future<void> _copySource(String source) async {
    final url = _sourceUrl(source);
    if (url == null) return;
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('原文链接已复制')));
  }

  ExternalPost get _post => widget.post;

  @override
  void initState() {
    super.initState();
    _keyWords = parseKeyWords(_post.vocab);
    _speech = ArticleSpeechController()..addListener(_onSpeechChanged);
    _loadAnnotations();
    widget.controller.markExternalRead(_post.id);
  }

  void _toggleIntensive() {
    setState(() => _intensive = !_intensive);
  }

  Map<String, String> _personalMap() {
    final map = <String, String>{};
    for (final item in widget.controller.words) {
      final word = item.word.word.toLowerCase().trim();
      if (word.isEmpty) continue;
      final meaning = item.summary.trim().isEmpty
          ? item.word.translation.trim()
          : item.summary.trim();
      map[word] = meaning;
    }
    return map;
  }

  Iterable<String> _wordCandidates(String raw) sync* {
    yield raw;
    if (raw.endsWith("'s")) yield raw.substring(0, raw.length - 2);
    if (raw.endsWith('ies')) yield '${raw.substring(0, raw.length - 3)}y';
    if (raw.endsWith('es')) yield raw.substring(0, raw.length - 2);
    if (raw.endsWith('s')) yield raw.substring(0, raw.length - 1);
    if (raw.endsWith('ed')) {
      yield raw.substring(0, raw.length - 2);
      yield raw.substring(0, raw.length - 1);
    }
    if (raw.endsWith('ing')) {
      yield raw.substring(0, raw.length - 3);
      yield '${raw.substring(0, raw.length - 3)}e';
    }
  }

  static const _maxPersonalPerParagraph = 4;

  List<({String word, String meaning, int start, int end})> _matchPersonal(
    String text,
    Map<String, String> personal,
  ) {
    final result = <({String word, String meaning, int start, int end})>[];
    final seen = <String>{};
    for (final match in RegExp(r"[A-Za-z][A-Za-z'-]+").allMatches(text)) {
      final raw = match.group(0)!.toLowerCase().replaceAll('’', "'");
      for (final candidate in _wordCandidates(raw)) {
        final meaning = personal[candidate];
        if (meaning == null) continue;
        if (seen.add(candidate)) {
          result.add((
            word: match.group(0)!,
            meaning: meaning,
            start: match.start,
            end: match.end,
          ));
        }
        break;
      }
    }
    return result;
  }

  Iterable<({int start, int end})> _rangesOf(String text, String word) sync* {
    final lowerText = text.toLowerCase();
    final lowerWord = word.toLowerCase();
    if (lowerWord.isEmpty) return;
    var from = 0;
    while (true) {
      final index = lowerText.indexOf(lowerWord, from);
      if (index < 0) break;
      yield (start: index, end: index + lowerWord.length);
      from = index + lowerWord.length;
    }
  }

  List<TextHighlight> _paragraphHighlights(
    int index,
    ParagraphSpan span,
    Map<String, String> personal,
  ) {
    if (!_intensive) return const [];
    final result = <TextHighlight>[];
    final personalItems = _matchPersonal(
      span.text,
      personal,
    ).take(_maxPersonalPerParagraph).toList();
    for (final item in personalItems) {
      result.add(
        TextHighlight(
          start: item.start,
          end: item.end,
          kind: TextHighlightKind.unknownWord,
        ),
      );
    }
    for (final item in _keyWords.where((k) => k.paragraph == index)) {
      for (final range in _rangesOf(span.text, item.word)) {
        final overlaps = personalItems.any(
          (p) => range.start < p.end && range.end > p.start,
        );
        if (overlaps) continue;
        result.add(
          TextHighlight(
            start: range.start,
            end: range.end,
            kind: TextHighlightKind.keyWord,
          ),
        );
      }
    }
    return result;
  }

  String _shortMeaning(String meaning) {
    final cleaned = meaning.replaceAll(RegExp(r'\s+'), ' ').trim();
    return cleaned.length > 28 ? '${cleaned.substring(0, 28)}…' : cleaned;
  }

  Widget _paragraphFooter(
    BuildContext context,
    int index,
    ParagraphSpan span,
    Map<String, String> personal,
  ) {
    if (!_intensive) return const SizedBox.shrink();
    final allPersonal = _matchPersonal(span.text, personal);
    final personalItems = allPersonal.take(_maxPersonalPerParagraph).toList();
    final keyItems = _keyWords
        .where((item) => item.paragraph == index)
        .take(5)
        .toList();
    if (personalItems.isEmpty && keyItems.isEmpty) {
      return const SizedBox.shrink();
    }
    final extraPersonal = allPersonal.length - personalItems.length;
    final lines = <String>[
      if (personalItems.isNotEmpty)
        '生词：${personalItems.map((item) => '${item.word} ${_shortMeaning(item.meaning)}').join(' · ')}'
            '${extraPersonal > 0 ? ' 等 ${allPersonal.length} 个' : ''}',
      if (keyItems.isNotEmpty)
        '重点词：${keyItems.map((item) => '${item.word} ${_shortMeaning(item.meaning)}').join(' · ')}',
    ];
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 6),
      child: Text(
        lines.join('\n'),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 12,
          height: 1.45,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _speech.removeListener(_onSpeechChanged);
    _speech.dispose();
    super.dispose();
  }

  void _onSpeechChanged() {
    if (!mounted) return;
    final error = _speech.error;
    if (error != null && error != _shownSpeechError) {
      _shownSpeechError = error;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            duration: const Duration(seconds: 4),
            showCloseIcon: true,
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
    }
    setState(() {});
  }

  Future<void> _loadAnnotations() async {
    final items = await widget.controller.annotationsFor('external', _post.id);
    if (!mounted) return;
    setState(() => _annotations = items);
  }

  Future<void> _annotate(
    int start,
    int end,
    String text,
    AnnotationStyle style,
  ) async {
    await widget.controller.addAnnotation(
      refType: 'external',
      refId: _post.id,
      start: start,
      end: end,
      text: text,
      style: style,
    );
    await _loadAnnotations();
  }

  Future<void> _clear(int start, int end) async {
    await widget.controller.removeAnnotationsInRange(
      'external',
      _post.id,
      start,
      end,
    );
    await _loadAnnotations();
  }

  Future<void> _collect(String text, int start, int end) async {
    if (!RegExp(r'\s').hasMatch(text.trim())) {
      await widget.controller.collectWord(
        text,
        sourceTitle: _post.title,
      );
      if (!mounted) return;
      final auto = widget.controller.autoAddFavoriteWordToReview;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auto ? '已收藏并加入复习队列：$text' : '已收藏到单词收藏夹：$text',
          ),
        ),
      );
      return;
    }
    final added = await widget.controller.toggleFavorite(
      FavoriteDraft(
        kind: FavoriteKind.sentence,
        refId: '${_post.id}:$start:$end',
        title: _post.title,
        subtitle: '外刊 · ${_post.kindLabel}',
        content: text,
        extra: {'source': 'external', 'day': _post.day},
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(added ? '已收藏句子' : '已取消收藏')));
  }

  Future<void> _lookup(String word) async {
    final entry = await widget.controller.lookupOffline(word);
    if (!mounted) return;
    var add = false;
    final controller = widget.controller;
    final title = _post.title;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => _WordSheet(
        word: word,
        entry: entry,
        onSpeak: () async {
          final ok = await controller.pronunciation.speak(
            word: word,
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
        onFreeLookup: () => controller.freeLookupWord(word),
        onAdd: () async {
          add = true;
          Navigator.of(sheetContext).pop();
        },
      ),
    );
    if (!mounted) return;
    if (!add) return;
    await controller.collectWord(word, sourceTitle: title);
    if (!mounted) return;
    final auto = controller.autoAddFavoriteWordToReview;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(auto ? '已收藏并加入复习队列：$word' : '已收藏到单词收藏夹：$word'),
      ),
    );
  }

  Future<void> _toggleSpeech() async {
    final status = _speech.status;
    if (status == ArticleSpeechStatus.playing) {
      await _speech.pause();
    } else if (status == ArticleSpeechStatus.paused) {
      await _speech.resume();
    } else {
      _shownSpeechError = null;
      final extras = parseArticleBody(_post.body);
      await _speech.start(extras.body);
    }
  }

  @override
  Widget build(BuildContext context) {
    final extras = parseArticleBody(_post.body);
    final canSpeak = Platform.isAndroid;
    final spans = splitParagraphSpans(extras.body);
    final personalMap = _personalMap();
    final showTranslation =
        (_showChinese || _segmentMode) && extras.translations.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text('外刊 · ${_post.kindLabel}'),
        actions: [
          if (canSpeak)
            IconButton(
              tooltip: _speech.status == ArticleSpeechStatus.playing
                  ? '暂停朗读'
                  : _speech.status == ArticleSpeechStatus.paused
                  ? '继续朗读'
                  : '朗读全文',
              onPressed: _toggleSpeech,
              icon: Icon(
                _speech.status == ArticleSpeechStatus.playing
                    ? Icons.pause_circle_outline
                    : _speech.status == ArticleSpeechStatus.paused
                    ? Icons.play_circle_outline
                    : Icons.volume_up,
              ),
            ),
          FavoriteButton(
            controller: widget.controller,
            draft: FavoriteDraft(
              kind: FavoriteKind.article,
              refId: _post.id,
              title: _post.title,
              subtitle: '外刊 · ${_post.kindLabel} · ${_post.day}',
              content: extras.body,
              extra: {
                'source': 'external',
                'day': _post.day,
                'translations': List<String>.from(extras.translations),
              },
            ),
          ),
          if (extras.translations.isNotEmpty)
            InkResponse(
              onTap: () => setState(() {
                _showChinese = !_showChinese;
                _segmentMode = false;
              }),
              onLongPress: () => setState(() {
                if (_segmentMode) {
                  _segmentMode = false;
                } else {
                  _segmentMode = true;
                  _showChinese = false;
                }
              }),
              radius: 24,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Icon(
                  _showChinese ? Icons.translate : Icons.translate_outlined,
                ),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              if (_speech.isActive)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(
                    value: _speech.progress.clamp(0.0, 1.0),
                  ),
                ),
              Text(
                _post.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_post.day} · ${_post.wordCount} 词 · ${_sourceLabel(_post.source)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _toggleIntensive,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      _intensive ? Icons.menu_book : Icons.menu_book_outlined,
                      size: 16,
                    ),
                    label: Text(
                      _intensive ? '收起' : '精读',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  if (_sourceUrl(_post.source) != null)
                    IconButton(
                      tooltip: '复制原文链接',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _copySource(_post.source),
                      icon: const Icon(Icons.link, size: 18),
                    ),
                ],
              ),
              const Divider(height: 28),
              if (_intensive || showTranslation)
                BilingualAnnotatedParagraphs(
                  spans: spans,
                  translations: showTranslation ? extras.translations : const [],
                  annotations: _annotations,
                  translateAll: _showChinese && showTranslation,
                  onAnnotate: _annotate,
                  onCollect: _collect,
                  onClear: _clear,
                  onLookup: _lookup,
                  highlightsBuilder: _intensive
                      ? (index, span) =>
                            _paragraphHighlights(index, span, personalMap)
                      : null,
                  footerBuilder: _intensive
                      ? (context, index, span) => _paragraphFooter(
                          context,
                          index,
                          span,
                          personalMap,
                        )
                      : null,
                )
              else
                AnnotatedText(
                  text: extras.body,
                  annotations: _annotations,
                  fontSize: 16.5,
                  height: 1.9,
                  onAnnotate: _annotate,
                  onCollect: _collect,
                  onClear: _clear,
                  onLookup: _lookup,
                ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _showChinese
                          ? '中文显示在每段英文下方，英文仍可划词和批注；再点右上角可收起中文。'
                          : _segmentMode
                          ? '点每段右侧「译」展开中文，英文保留，可继续划词和批注；再次长按可退出。'
                          : '选中文字可高亮、划线、复制或收藏；右上角翻译短按中文、长按分段。',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  // 电脑端保留显式按钮；手机端用长按右上角翻译按钮。
                  if (extras.translations.isNotEmpty &&
                      MediaQuery.sizeOf(context).width >= 600)
                    TextButton(
                      onPressed: () => setState(() {
                        _segmentMode = !_segmentMode;
                        _showChinese = false;
                      }),
                      child: Text(_segmentMode ? '关闭分段翻译' : '分段翻译'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WordSheet extends StatefulWidget {
  const _WordSheet({
    required this.word,
    required this.entry,
    required this.onAdd,
    required this.onSpeak,
    required this.onFreeLookup,
  });

  final String word;
  final DictionaryEntry? entry;
  final Future<void> Function() onAdd;
  final Future<void> Function() onSpeak;
  final Future<DictionaryEntry?> Function() onFreeLookup;

  @override
  State<_WordSheet> createState() => _WordSheetState();
}

class _WordSheetState extends State<_WordSheet> {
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
          Row(
            children: [
              FilledButton.icon(
                onPressed: widget.onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('收藏单词'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
