import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/favorites_repository.dart';
import '../../data/reading_repository.dart';
import '../../services/forum_models.dart';
import '../theme/app_spacing.dart';
import '../widgets/forum_image_grid.dart';
import '../widgets/lookupable_text.dart';
import '../widgets/word_lookup_sheet.dart';

/// 收藏内容全文页：文章、论坛帖子、写作素材、整套练习都按各自结构展示。
class FavoriteReaderPage extends StatefulWidget {
  const FavoriteReaderPage({
    super.key,
    required this.controller,
    required this.item,
    this.onEditNote,
  });

  final AppController controller;
  final FavoriteItem item;
  final VoidCallback? onEditNote;

  @override
  State<FavoriteReaderPage> createState() => _FavoriteReaderPageState();
}

class _FavoriteReaderPageState extends State<FavoriteReaderPage> {
  var _refreshing = false;

  Future<void> _refreshForumSnapshot(FavoriteItem current) async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      await widget.controller.refreshForumFavoriteSnapshot(current);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已同步帖子最新译文和评论')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        var current = widget.item;
        for (final favorite in controller.favorites) {
          if (favorite.id == widget.item.id) {
            current = favorite;
            break;
          }
        }
        final isForum = (current.extra['source'] ?? '').toString() == 'forum';
        return Scaffold(
          appBar: AppBar(
            title: Text('${current.kind.label}全文'),
            actions: [
              if (isForum)
                IconButton(
                  tooltip: '刷新收藏快照',
                  onPressed: _refreshing
                      ? null
                      : () => _refreshForumSnapshot(current),
                  icon: _refreshing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync, size: 20),
                ),
              IconButton(
                tooltip: '复制',
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: favoritePlainText(current)),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已复制到剪贴板')),
                  );
                },
                icon: const Icon(Icons.copy, size: 20),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  FavoriteSnapshotView(
                    item: current,
                    controller: controller,
                  ),
                  if (current.note.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.card),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '我的笔记',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 6),
                            SelectableText(
                              current.note,
                              style: const TextStyle(height: 1.6),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (widget.onEditNote != null) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: widget.onEditNote,
                        icon: const Icon(Icons.edit_note, size: 18),
                        label: Text(current.note.isEmpty ? '写笔记' : '编辑笔记'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 生成可复制的纯文本；题目整套和写作素材也会带上所有附加内容。
String favoritePlainText(FavoriteItem item) {
  final buffer = StringBuffer(item.title);
  if (item.subtitle.isNotEmpty) buffer.write('\n${item.subtitle}');
  final source = (item.extra['source'] ?? '').toString();
  if (source == 'reading_set') {
    final data = _ReadingSetData.fromExtra(item.extra, item.content);
    buffer.write('\n\n${data.plainText()}');
  } else if (source == 'writing') {
    final data = _WritingData.fromExtra(item.extra, item.content);
    buffer.write('\n\n${data.plainText()}');
  } else if (source == 'forum') {
    buffer.write('\n\n${_forumPlainText(item)}');
  } else {
    final instructions = (item.extra['instructions'] ?? '').toString().trim();
    if (instructions.isNotEmpty) buffer.write('\n\n$instructions');
    if (item.content.isNotEmpty) buffer.write('\n\n${item.content}');
    if (item.kind == FavoriteKind.question) {
      final answer = (item.extra['answer'] ?? '').toString();
      final evidence = (item.extra['evidence'] ?? '').toString();
      final explanation = (item.extra['explanation'] ?? '').toString();
      if (answer.isNotEmpty) buffer.write('\n\n答案：$answer');
      if (evidence.isNotEmpty) buffer.write('\n原文依据：$evidence');
      if (explanation.isNotEmpty) buffer.write('\n解析：$explanation');
    }
  }
  if (item.note.isNotEmpty) buffer.write('\n\n笔记：${item.note}');
  return buffer.toString();
}

/// 收藏快照的展示主体，用于收藏详情小窗和全文页。
class FavoriteSnapshotView extends StatelessWidget {
  const FavoriteSnapshotView({
    super.key,
    required this.item,
    this.controller,
  });

  final FavoriteItem item;
  final AppController? controller;

  @override
  Widget build(BuildContext context) {
    final source = (item.extra['source'] ?? '').toString();
    if (source == 'reading_set') {
      return _ReadingSetFavoriteView(item: item);
    }
    if (source == 'writing') {
      return _WritingFavoriteView(item: item);
    }
    if (source == 'forum') {
      return _ForumFavoriteView(item: item, controller: controller);
    }
    if (source == 'external' || source == 'reading') {
      return _ArticleFavoriteView(item: item);
    }
    return _GenericFavoriteView(item: item);
  }
}

class _GenericFavoriteView extends StatelessWidget {
  const _GenericFavoriteView({required this.item});

  final FavoriteItem item;

  @override
  Widget build(BuildContext context) {
    final instructions = (item.extra['instructions'] ?? '').toString().trim();
    final answer = (item.extra['answer'] ?? '').toString().trim();
    final evidence = (item.extra['evidence'] ?? '').toString().trim();
    final explanation = (item.extra['explanation'] ?? '').toString().trim();
    final translations = _stringList(item.extra['translations']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          item.title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.4),
        ),
        if (item.subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(item.subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
        if (instructions.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(instructions, style: Theme.of(context).textTheme.bodySmall),
        ],
        if (item.content.isNotEmpty) ...[
          const Divider(height: 24),
          SelectableText(
            item.content,
            style: const TextStyle(fontSize: 16, height: 1.8),
          ),
        ],
        if (item.kind == FavoriteKind.question && answer.isNotEmpty) ...[
          const Divider(height: 24),
          Text('答案：$answer', style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
        if (evidence.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text('原文依据', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          SelectableText(
            evidence,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              height: 1.6,
            ),
          ),
        ],
        if (explanation.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text('解析', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          SelectableText(explanation, style: const TextStyle(height: 1.6)),
        ],
        if (translations.isNotEmpty) ...[
          const Divider(height: 24),
          Text('中文翻译', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          for (final line in translations)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SelectableText(line, style: const TextStyle(height: 1.6)),
            ),
        ],
      ],
    );
  }
}

class _ArticleFavoriteView extends StatefulWidget {
  const _ArticleFavoriteView({required this.item});

  final FavoriteItem item;

  @override
  State<_ArticleFavoriteView> createState() => _ArticleFavoriteViewState();
}

class _ArticleFavoriteViewState extends State<_ArticleFavoriteView> {
  var _showTranslation = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final item = widget.item;
    final instructions = (item.extra['instructions'] ?? '').toString().trim();
    final translations = _stringList(item.extra['translations']);
    final source = (item.extra['source'] ?? '').toString();
    final paragraphs = splitParagraphs(item.content);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          item.title,
          style: theme.textTheme.headlineSmall?.copyWith(height: 1.4),
        ),
        if (item.subtitle.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(item.subtitle, style: theme.textTheme.bodySmall),
        ],
        if (instructions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(instructions, style: theme.textTheme.bodySmall),
        ],
        const Divider(height: 24),
        if (translations.isNotEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(
                () => _showTranslation = !_showTranslation,
              ),
              icon: const Icon(Icons.translate, size: 18),
              label: Text(_showTranslation ? '收起中文翻译' : '查看中文翻译'),
            ),
          ),
        if (_showTranslation && translations.isNotEmpty)
          for (var i = 0; i < paragraphs.length; i++) ...[
            SelectableText(
              paragraphs[i],
              style: const TextStyle(fontSize: 16, height: 1.75),
            ),
            if (i < translations.length)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 12),
                child: SelectableText(
                  translations[i],
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.65,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              const SizedBox(height: 12),
          ]
        else
          SelectableText(
            item.content,
            style: const TextStyle(fontSize: 16, height: 1.85),
          ),
        if (source == 'external' && translations.isEmpty) ...[
          const SizedBox(height: 12),
          Text(
            '这条收藏没有保存外刊翻译；如果本机缓存还在，重新打开收藏时会自动补全。',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _ForumFavoriteView extends StatefulWidget {
  const _ForumFavoriteView({required this.item, this.controller});

  final FavoriteItem item;
  final AppController? controller;

  @override
  State<_ForumFavoriteView> createState() => _ForumFavoriteViewState();
}

class _ForumFavoriteViewState extends State<_ForumFavoriteView> {
  var _translationExpanded = true;
  var _feedbackExpanded = true;

  Future<void> _lookupWord(String word) async {
    final controller = widget.controller;
    if (controller == null) return;
    await showWordLookupSheet(
      context: context,
      controller: controller,
      word: word,
      sourceTitle: widget.item.title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final data = _ForumSnapshotData.fromItem(item);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          item.title,
          style: theme.textTheme.headlineSmall?.copyWith(height: 1.4),
        ),
        if (item.subtitle.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(item.subtitle, style: theme.textTheme.bodySmall),
        ],
        if (data.topic.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              '今日话题：${data.topic}'
              '${data.topicTranslation.isNotEmpty ? '\n${data.topicTranslation}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.primary,
                height: 1.4,
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        LookupableText(
          text: data.body,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.75),
          onLookup: widget.controller == null ? null : _lookupWord,
        ),
        if (data.images.isNotEmpty) ...[
          const SizedBox(height: 12),
          ForumImageGrid(images: data.images),
        ],
        if (data.postTranslation.isNotEmpty) ...[
          const SizedBox(height: 12),
          _CollapsibleFavoriteCard(
            title: 'AI 译文',
            expanded: _translationExpanded,
            onToggle: () => setState(
              () => _translationExpanded = !_translationExpanded,
            ),
            backgroundColor: scheme.primary.withValues(alpha: 0.06),
            titleStyle: theme.textTheme.bodySmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
            child: SelectableText(
              data.postTranslation,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
            ),
          ),
        ],
        if (data.feedback.isNotEmpty) ...[
          const SizedBox(height: 16),
          _CollapsibleFavoriteCard(
            title: 'AI 写作建议（仅自己可见）',
            expanded: _feedbackExpanded,
            onToggle: () =>
                setState(() => _feedbackExpanded = !_feedbackExpanded),
            backgroundColor: scheme.secondaryContainer.withValues(alpha: 0.35),
            titleStyle: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
            child: SelectableText(
              data.feedback,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
          ),
        ],
        if (data.comments.isNotEmpty) ...[
          const Divider(height: 28),
          Text(
            '评论 ${data.comments.length}',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final comment in data.comments)
            _FavoriteCommentCard(
              comment: comment,
              onLookup: widget.controller == null ? null : _lookupWord,
            ),
        ],
      ],
    );
  }
}

class _CollapsibleFavoriteCard extends StatelessWidget {
  const _CollapsibleFavoriteCard({
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.backgroundColor,
    required this.titleStyle,
    required this.child,
  });

  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final Color backgroundColor;
  final TextStyle? titleStyle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(child: Text(title, style: titleStyle)),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: scheme.primary,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const SizedBox(height: 6),
            child,
          ],
        ],
      ),
    );
  }
}

class _ForumSnapshotComment {
  const _ForumSnapshotComment({
    required this.nickname,
    required this.body,
    required this.translation,
    required this.likeCount,
    required this.createdAt,
    this.replyToNickname = '',
  });

  final String nickname;
  final String body;
  final String translation;
  final int likeCount;
  final DateTime? createdAt;
  final String replyToNickname;
}

class _ForumSnapshotData {
  const _ForumSnapshotData({
    required this.body,
    required this.postTranslation,
    required this.feedback,
    required this.comments,
    this.topic = '',
    this.topicTranslation = '',
    this.images = const [],
  });

  final String body;
  final String postTranslation;
  final String feedback;
  final List<_ForumSnapshotComment> comments;
  final String topic;
  final String topicTranslation;
  final List<ForumImage> images;

  factory _ForumSnapshotData.fromItem(FavoriteItem item) {
    final extra = item.extra;
    final structured =
        extra.containsKey('comments') ||
        extra.containsKey('postTranslation') ||
        extra.containsKey('snapshotAt');
    if (!structured) {
      final marker = '\n\n${AppController.forumFeedbackHeader}\n';
      final index = item.content.indexOf(marker);
      return _ForumSnapshotData(
        body: index >= 0 ? item.content.substring(0, index) : item.content,
        postTranslation: '',
        feedback: index >= 0
            ? item.content.substring(index + marker.length).trim()
            : '',
        comments: const [],
      );
    }
    final comments = <_ForumSnapshotComment>[];
    final rawComments = extra['comments'];
    final images = <ForumImage>[];
    final rawImages = extra['images'];
    if (rawImages is List) {
      for (final raw in rawImages) {
        if (raw is! Map) continue;
        final image = ForumImage.fromMap(Map<String, dynamic>.from(raw));
        if (!image.isEmpty) images.add(image);
      }
    }
    if (rawComments is List) {
      for (final raw in rawComments) {
        if (raw is! Map) continue;
        comments.add(
          _ForumSnapshotComment(
            nickname: (raw['nickname'] ?? '').toString(),
            body: (raw['body'] ?? '').toString(),
            translation: (raw['translation'] ?? '').toString().trim(),
            likeCount: (raw['likeCount'] as num?)?.toInt() ?? 0,
            createdAt: DateTime.tryParse(
              (raw['createdAt'] ?? '').toString(),
            )?.toLocal(),
            replyToNickname: (raw['replyToNickname'] ?? '')
                .toString()
                .trim(),
          ),
        );
      }
    }
    return _ForumSnapshotData(
      body: item.content,
      postTranslation: (extra['postTranslation'] ?? '').toString().trim(),
      feedback: (extra['feedback'] ?? '').toString().trim(),
      comments: comments,
      topic: (extra['topic'] ?? '').toString().trim(),
      topicTranslation: (extra['topicTranslation'] ?? '').toString().trim(),
      images: images,
    );
  }
}

class _FavoriteCommentCard extends StatelessWidget {
  const _FavoriteCommentCard({required this.comment, this.onLookup});

  final _ForumSnapshotComment comment;
  final Future<void> Function(String word)? onLookup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final time = comment.createdAt;
    final timeText = time == null
        ? ''
        : '${time.month.toString().padLeft(2, '0')}-'
              '${time.day.toString().padLeft(2, '0')} '
              '${time.hour.toString().padLeft(2, '0')}:'
              '${time.minute.toString().padLeft(2, '0')}';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${comment.nickname}${timeText.isEmpty ? '' : ' · $timeText'}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              if (comment.likeCount > 0)
                Text(
                  '赞 ${comment.likeCount}',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (comment.replyToNickname.isNotEmpty) ...[
            Text(
              '回复 @${comment.replyToNickname}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 2),
          ],
          LookupableText(
            text: comment.body,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            onLookup: onLookup,
          ),
          if (comment.translation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                comment.translation,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _forumPlainText(FavoriteItem item) {
  final data = _ForumSnapshotData.fromItem(item);
  final buffer = StringBuffer();
  if (data.topic.isNotEmpty) {
    buffer.write('今日话题：${data.topic}');
    if (data.topicTranslation.isNotEmpty) {
      buffer.write('\n中文翻译：${data.topicTranslation}');
    }
    buffer.write('\n\n');
  }
  buffer.write(data.body);
  if (data.images.isNotEmpty) {
    buffer.write('\n\n[图片 ${data.images.length} 张]');
  }
  if (data.postTranslation.isNotEmpty) {
    buffer.write('\n\nAI 译文：\n${data.postTranslation}');
  }
  if (data.feedback.isNotEmpty) {
    buffer.write('\n\nAI 写作建议（仅自己可见）：\n${data.feedback}');
  }
  if (data.comments.isNotEmpty) {
    buffer.write('\n\n评论 ${data.comments.length}：');
    for (final comment in data.comments) {
      final replyPrefix = comment.replyToNickname.isEmpty
          ? ''
          : '回复 @${comment.replyToNickname}：';
      buffer.write('\n\n${comment.nickname}：$replyPrefix${comment.body}');
      if (comment.translation.isNotEmpty) {
        buffer.write('\n译文：${comment.translation}');
      }
    }
  }
  return buffer.toString();
}

class _WritingData {
  const _WritingData({
    required this.promptCn,
    required this.essay,
    required this.phrases,
    required this.tips,
  });

  final String promptCn;
  final String essay;
  final List<Map<String, String>> phrases;
  final List<String> tips;

  factory _WritingData.fromExtra(Map<String, Object?> extra, String fallbackEssay) {
    final phrases = <Map<String, String>>[];
    final rawPhrases = extra['phrases'];
    if (rawPhrases is List) {
      for (final item in rawPhrases) {
        if (item is! Map) continue;
        phrases.add({
          'en': (item['en'] ?? '').toString().trim(),
          'zh': (item['zh'] ?? '').toString().trim(),
          'note': (item['note'] ?? '').toString().trim(),
        });
      }
    }
    return _WritingData(
      promptCn: (extra['promptCn'] ?? '').toString().trim(),
      essay: (extra['essay'] ?? fallbackEssay).toString().trim(),
      phrases: phrases,
      tips: _stringList(extra['tips']),
    );
  }

  int get wordCount => RegExp(r"[A-Za-z][A-Za-z'-]*").allMatches(essay).length;

  String plainText() {
    final buffer = StringBuffer();
    if (promptCn.isNotEmpty) buffer.writeln('题目要求：$promptCn');
    if (essay.isNotEmpty) buffer.writeln('\n范文（$wordCount 词）：\n$essay');
    if (phrases.isNotEmpty) {
      buffer.writeln('\n好词好句：');
      for (final phrase in phrases) {
        final en = phrase['en'] ?? '';
        final zh = phrase['zh'] ?? '';
        final note = phrase['note'] ?? '';
        if (en.isEmpty) continue;
        buffer.writeln('- $en${zh.isEmpty ? '' : '：$zh'}${note.isEmpty ? '' : '（$note）'}');
      }
    }
    if (tips.isNotEmpty) {
      buffer.writeln('\n写作提示：');
      for (var i = 0; i < tips.length; i++) {
        buffer.writeln('${i + 1}. ${tips[i]}');
      }
    }
    return buffer.toString().trim();
  }
}

class _WritingFavoriteView extends StatelessWidget {
  const _WritingFavoriteView({required this.item});

  final FavoriteItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = _WritingData.fromExtra(item.extra, item.content);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  '${item.subtitle.isNotEmpty ? item.subtitle : '写作范文'} · ${data.wordCount} 词',
                  style: theme.textTheme.bodySmall,
                ),
                if (data.promptCn.isNotEmpty) ...[
                  const Divider(height: 26),
                  Text('题目要求', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 6),
                  SelectableText(
                    data.promptCn,
                    style: const TextStyle(height: 1.6),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('范文', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                SelectableText(
                  data.essay,
                  style: const TextStyle(fontSize: 16, height: 1.8),
                ),
              ],
            ),
          ),
        ),
        if (data.phrases.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.cardLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('好词好句', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  for (var index = 0; index < data.phrases.length; index++) ...[
                    _PhraseBlock(phrase: data.phrases[index]),
                    if (index != data.phrases.length - 1)
                      const Divider(height: 20),
                  ],
                ],
              ),
            ),
          ),
        ],
        if (data.tips.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.cardLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('写作提示', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  for (var index = 0; index < data.tips.length; index++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${index + 1}. ${data.tips[index]}',
                        style: const TextStyle(height: 1.6),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PhraseBlock extends StatelessWidget {
  const _PhraseBlock({required this.phrase});

  final Map<String, String> phrase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final en = phrase['en'] ?? '';
    final zh = phrase['zh'] ?? '';
    final note = phrase['note'] ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          en,
          style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4),
        ),
        if (zh.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(zh, style: theme.textTheme.bodyMedium),
        ],
        if (note.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(note, style: theme.textTheme.bodySmall?.copyWith(height: 1.45)),
        ],
      ],
    );
  }
}

class _ReadingSetData {
  const _ReadingSetData({
    required this.instructions,
    required this.body,
    required this.exerciseType,
    required this.typeLabel,
    required this.wordCount,
    required this.bank,
    required this.translations,
    required this.questions,
  });

  final String instructions;
  final String body;
  final String exerciseType;
  final String typeLabel;
  final int wordCount;
  final Map<String, String> bank;
  final List<String> translations;
  final List<_ReadingQuestionData> questions;

  factory _ReadingSetData.fromExtra(Map<String, Object?> extra, String fallbackBody) {
    final bank = <String, String>{};
    final rawBank = extra['bank'];
    if (rawBank is Map) {
      for (final entry in rawBank.entries) {
        bank[entry.key.toString()] = entry.value.toString();
      }
    }
    final questions = <_ReadingQuestionData>[];
    final rawQuestions = extra['questions'];
    if (rawQuestions is List) {
      for (final item in rawQuestions) {
        if (item is! Map) continue;
        questions.add(_ReadingQuestionData.fromMap(item));
      }
    }
    final type = (extra['exerciseType'] ?? '').toString();
    final typeLabel = (extra['typeLabel'] ?? '').toString().trim();
    return _ReadingSetData(
      instructions: (extra['instructions'] ?? '').toString().trim(),
      body: (extra['body'] ?? fallbackBody).toString().trim(),
      exerciseType: type,
      typeLabel: typeLabel.isEmpty ? ExerciseType.byId(type).label : typeLabel,
      wordCount: (extra['wordCount'] as num?)?.toInt() ?? 0,
      bank: bank,
      translations: _stringList(extra['translations']),
      questions: questions,
    );
  }

  String plainText() {
    final buffer = StringBuffer();
    if (instructions.isNotEmpty) buffer.writeln(instructions);
    if (body.isNotEmpty) buffer.writeln('\n$body');
    if (bank.isNotEmpty) {
      final entries = bank.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      buffer.writeln('\n词库：');
      for (final entry in entries) {
        buffer.writeln('${entry.key}. ${entry.value}');
      }
    }
    if (translations.isNotEmpty) {
      buffer.writeln('\n中文翻译：');
      for (final line in translations) {
        buffer.writeln(line);
      }
    }
    if (questions.isNotEmpty) {
      buffer.writeln('\n题目与解析：');
      for (var i = 0; i < questions.length; i++) {
        final q = questions[i];
        buffer.writeln('${i + 1}. ${q.stem.isEmpty ? '第 ${i + 1} 题' : q.stem}');
        for (var j = 0; j < q.options.length; j++) {
          buffer.writeln('${String.fromCharCode(65 + j)}. ${q.options[j]}');
        }
        buffer.writeln('答案：${q.answerLetter}');
        if (q.evidence.isNotEmpty) buffer.writeln('原文依据：${q.evidence}');
        if (q.explanation.isNotEmpty) buffer.writeln('解析：${q.explanation}');
        buffer.writeln();
      }
    }
    return buffer.toString().trim();
  }
}

class _ReadingQuestionData {
  const _ReadingQuestionData({
    required this.stem,
    required this.options,
    required this.answerIndex,
    required this.evidence,
    required this.explanation,
  });

  final String stem;
  final List<String> options;
  final int answerIndex;
  final String evidence;
  final String explanation;

  String get answerLetter =>
      answerIndex >= 0 && answerIndex < 26 ? String.fromCharCode(65 + answerIndex) : '';

  factory _ReadingQuestionData.fromMap(Map<dynamic, dynamic> row) {
    final rawOptions = row['options'];
    return _ReadingQuestionData(
      stem: (row['stem'] ?? '').toString().trim(),
      options: rawOptions is List
          ? [for (final option in rawOptions) option.toString()]
          : const [],
      answerIndex: (row['answerIndex'] as num?)?.toInt() ?? 0,
      evidence: (row['evidence'] ?? '').toString().trim(),
      explanation: (row['explanation'] ?? '').toString().trim(),
    );
  }
}

class _ReadingSetFavoriteView extends StatefulWidget {
  const _ReadingSetFavoriteView({required this.item});

  final FavoriteItem item;

  @override
  State<_ReadingSetFavoriteView> createState() => _ReadingSetFavoriteViewState();
}

class _ReadingSetFavoriteViewState extends State<_ReadingSetFavoriteView> {
  var _showTranslation = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final data = _ReadingSetData.fromExtra(widget.item.extra, widget.item.content);
    final paragraphs = splitParagraphs(data.body);
    final bankEntries = data.bank.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final sharedOptions = data.exerciseType == ExerciseType.newType.id &&
            data.questions.isNotEmpty &&
            data.questions.every((q) => q.options.length == data.questions.first.options.length)
        ? data.questions.first.options
        : const <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  widget.item.title,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '${widget.item.subtitle.isNotEmpty ? widget.item.subtitle : data.typeLabel}'
                  '${data.wordCount > 0 ? ' · ${data.wordCount} 词' : ''} · 整套题',
                  style: theme.textTheme.bodySmall,
                ),
                if (data.instructions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(data.instructions, style: theme.textTheme.bodySmall),
                ],
                const Divider(height: 24),
                if (data.translations.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => setState(
                        () => _showTranslation = !_showTranslation,
                      ),
                      icon: const Icon(Icons.translate, size: 18),
                      label: Text(_showTranslation ? '收起中文翻译' : '查看中文翻译'),
                    ),
                  ),
                ],
                if (_showTranslation && data.translations.isNotEmpty)
                  for (var i = 0; i < paragraphs.length; i++) ...[
                    SelectableText(
                      paragraphs[i],
                      style: const TextStyle(fontSize: 16, height: 1.75),
                    ),
                    if (i < data.translations.length)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 12),
                        child: SelectableText(
                          data.translations[i],
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.65,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 12),
                  ]
                else
                  SelectableText(
                    data.body,
                    style: const TextStyle(fontSize: 16, height: 1.85),
                  ),
              ],
            ),
          ),
        ),
        if (bankEntries.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.card),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('词库', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      for (final entry in bankEntries)
                        Text(
                          '${entry.key}. ${entry.value}',
                          style: const TextStyle(fontSize: 13, height: 1.45),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        if (data.questions.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.cardLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('题目与解析', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  if (sharedOptions.isNotEmpty) ...[
                    for (var i = 0; i < sharedOptions.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: SelectableText(
                          '${String.fromCharCode(65 + i)}. ${sharedOptions[i]}',
                          style: const TextStyle(fontSize: 13, height: 1.45),
                        ),
                      ),
                    const Divider(height: 20),
                  ],
                  for (var index = 0; index < data.questions.length; index++) ...[
                    _ReadingQuestionBlock(
                      index: index,
                      question: data.questions[index],
                      showOptions: sharedOptions.isEmpty,
                    ),
                    if (index != data.questions.length - 1)
                      const Divider(height: 22),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ReadingQuestionBlock extends StatelessWidget {
  const _ReadingQuestionBlock({
    required this.index,
    required this.question,
    required this.showOptions,
  });

  final int index;
  final _ReadingQuestionData question;
  final bool showOptions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          question.stem.isEmpty ? '第 ${index + 1} 题' : question.stem,
          style: const TextStyle(fontWeight: FontWeight.w600, height: 1.45),
        ),
        if (showOptions) ...[
          const SizedBox(height: 6),
          for (var i = 0; i < question.options.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 5),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: i == question.answerIndex
                    ? scheme.primary.withValues(alpha: 0.10)
                    : null,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${String.fromCharCode(65 + i)}. ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Expanded(
                    child: SelectableText(
                      question.options[i],
                      style: const TextStyle(fontSize: 13, height: 1.45),
                    ),
                  ),
                  if (i == question.answerIndex) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.check_circle, size: 15, color: scheme.primary),
                  ],
                ],
              ),
            ),
        ],
        const SizedBox(height: 6),
        Text(
          '答案：${question.answerLetter}',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: scheme.primary,
          ),
        ),
        if (question.evidence.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            '原文依据：${question.evidence}',
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              height: 1.55,
            ),
          ),
        ],
        if (question.explanation.isNotEmpty) ...[
          const SizedBox(height: 6),
          SelectableText(
            question.explanation,
            style: const TextStyle(fontSize: 13, height: 1.55),
          ),
        ],
      ],
    );
  }
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item.toString().trim().isNotEmpty) item.toString().trim(),
  ];
}
