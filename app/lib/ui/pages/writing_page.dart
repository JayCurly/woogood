import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/annotations_repository.dart';
import '../../data/favorites_repository.dart';
import '../../data/writing_repository.dart';
import '../theme/app_spacing.dart';
import '../widgets/annotated_text.dart';
import '../widgets/favorite_button.dart';

/// 整套写作练习收藏：进入练习收藏夹，不拆出单独的「范文收藏」。
FavoriteDraft _writingSetFavoriteDraft(WritingLesson lesson) {
  return FavoriteDraft(
    kind: FavoriteKind.question,
    refId: 'writing:${lesson.id}',
    title: lesson.topic,
    subtitle: '写作整套 · ${lesson.wordCount} 词',
    content: lesson.essay,
    extra: {
      'source': 'writing',
      'promptCn': lesson.promptCn,
      'essay': lesson.essay,
      'wordCount': lesson.wordCount,
      'phrases': [
        for (final phrase in lesson.phrases)
          {
            'en': phrase.english,
            'zh': phrase.chinese,
            'note': phrase.note,
          },
      ],
      'tips': List<String>.from(lesson.tips),
    },
  );
}

/// 写作页：每日主题、范文、好词好句和写作提示。
class WritingPage extends StatefulWidget {
  const WritingPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<WritingPage> createState() => _WritingPageState();
}

class _WritingPageState extends State<WritingPage> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final config = controller.aiConfig;
        final lesson = controller.writingLesson;
        final enabled = config?.isWritingUsable ?? false;

        if (lesson == null) {
          return _WritingEmpty(
            enabled: enabled,
            freeAvailable: controller.signedIn,
            generating: controller.generatingWriting,
            onGenerate: _generate,
            error: _error,
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        '每日写作',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(width: 12),
                      if (controller.writingHistory.length > 1)
                        Text(
                          '共 ${controller.writingHistory.length} 篇',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      const Spacer(),
                      FavoriteButton(
                        controller: controller,
                        size: 22,
                        draft: _writingSetFavoriteDraft(lesson),
                      ),
                      if (controller.writingHistory.length > 1)
                        TextButton.icon(
                          onPressed: _showHistory,
                          icon: const Icon(Icons.history, size: 18),
                          label: const Text('历史'),
                        ),
                      if (enabled || controller.signedIn)
                        OutlinedButton.icon(
                          onPressed: controller.generatingWriting
                              ? null
                              : _generate,
                          icon: controller.generatingWriting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.auto_awesome, size: 18),
                          label: Text(
                            controller.generatingWriting ? '生成中…' : '换一篇',
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _LessonCard(lesson: lesson, controller: controller),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _generate() async {
    setState(() => _error = null);
    try {
      await widget.controller.createWriting();
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _showHistory() async {
    final lessons = widget.controller.writingHistory;
    if (lessons.isEmpty) return;
    final selected = await showDialog<WritingLesson>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('历史写作（最近 7 次）'),
        children: [
          SizedBox(
            width: 520,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: lessons.length,
                itemBuilder: (context, index) {
                  final lesson = lessons[index];
                  final local = lesson.createdAt.toLocal();
                  return ListTile(
                    title: Text(lesson.topic),
                    subtitle: Text(
                      '${local.month}月${local.day}日 · ${lesson.wordCount} 词 · '
                      '${lesson.phrases.length} 条表达',
                    ),
                    onTap: () => Navigator.of(context).pop(lesson),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
    if (selected == null || !mounted) return;
    widget.controller.openWriting(selected);
  }
}

class _WritingEmpty extends StatelessWidget {
  const _WritingEmpty({
    required this.enabled,
    required this.freeAvailable,
    required this.generating,
    required this.onGenerate,
    required this.error,
  });

  final bool enabled;
  final bool freeAvailable;
  final bool generating;
  final Future<void> Function() onGenerate;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.edit_note,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                enabled ? '还没有写作素材' : '写作功能未启用',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                enabled
                    ? '生成一份今日写作练习：主题、题目、范文、好词好句和写作提示。'
                    : freeAvailable
                    ? '没填自己的 AI Key 也能用：每天有免费积分（写作一次 5 分），积分用完才用自己的 Key。'
                    : '到「设置 → AI 出题」开启写作素材，或注册登录后使用每日免费积分。',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (enabled || freeAvailable)
                FilledButton.icon(
                  onPressed: generating ? null : onGenerate,
                  icon: generating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(
                    generating
                        ? '生成中…'
                        : enabled
                        ? '生成今日写作素材'
                        : '免费生成写作素材',
                  ),
                ),
              if (error != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 18,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onErrorContainer,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.lesson, required this.controller});

  final WritingLesson lesson;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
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
                  lesson.topic,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  '${lesson.wordCount} 词 · '
                  '${lesson.createdAt.toLocal().month}月${lesson.createdAt.toLocal().day}日',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Divider(height: 26),
                Text('题目要求', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                SelectableText(
                  lesson.promptCn,
                  style: const TextStyle(height: 1.6),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _EssayCard(lesson: lesson, controller: controller),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('好词好句', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                for (var index = 0; index < lesson.phrases.length; index++) ...[
                  _PhraseTile(
                    phrase: lesson.phrases[index],
                    controller: controller,
                    draft: FavoriteDraft(
                      kind: FavoriteKind.phrase,
                      refId: '${lesson.id}#$index',
                      title: lesson.phrases[index].english,
                      subtitle: lesson.phrases[index].chinese,
                      content: lesson.phrases[index].note,
                      extra: {'topic': lesson.topic},
                    ),
                  ),
                  if (index != lesson.phrases.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
        if (lesson.tips.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.cardLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('写作提示', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  for (var index = 0; index < lesson.tips.length; index++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${index + 1}. ${lesson.tips[index]}',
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

/// 范文默认隐藏：用毛玻璃盖住正文，点眼睛或「显示范文」后再阅读。
class _EssayCard extends StatefulWidget {
  const _EssayCard({required this.lesson, required this.controller});

  final WritingLesson lesson;
  final AppController controller;

  @override
  State<_EssayCard> createState() => _EssayCardState();
}

class _EssayCardState extends State<_EssayCard> {
  var _revealed = false;
  List<AnnotationItem> _annotations = const [];

  @override
  void initState() {
    super.initState();
    _loadAnnotations();
  }

  @override
  void didUpdateWidget(covariant _EssayCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lesson.id != widget.lesson.id) {
      _revealed = false;
      _loadAnnotations();
    }
  }

  Future<void> _loadAnnotations() async {
    final items = await widget.controller.annotationsFor(
      'essay',
      widget.lesson.id,
    );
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
      refType: 'essay',
      refId: widget.lesson.id,
      start: start,
      end: end,
      text: text,
      style: style,
    );
    await _loadAnnotations();
  }

  Future<void> _clear(int start, int end) async {
    await widget.controller.removeAnnotationsInRange(
      'essay',
      widget.lesson.id,
      start,
      end,
    );
    await _loadAnnotations();
  }

  Future<void> _collectSelection(String text, int start, int end) async {
    if (RegExp(r'\s').hasMatch(text.trim())) {
      await widget.controller.collectSentence(
        text: text,
        sourceTitle: widget.lesson.topic,
        refType: 'essay',
        refId: widget.lesson.id,
        start: start,
        end: end,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已收藏句子/段落')));
      return;
    }

    await widget.controller.collectWord(
      text,
      sourceTitle: widget.lesson.topic,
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
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.cardLarge,
                AppSpacing.cardLarge,
                AppSpacing.cardLarge,
                0,
              ),
              child: Row(
                children: [
                  Text('范文', style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  IconButton(
                    tooltip: _revealed ? '隐藏范文' : '显示范文',
                    onPressed: () => setState(() => _revealed = !_revealed),
                    icon: Icon(
                      _revealed
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                  IconButton(
                    tooltip: '复制范文',
                    onPressed: () => _copy(context, lesson.essay),
                    icon: const Icon(Icons.copy, size: 18),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.cardLarge,
                AppSpacing.small,
                AppSpacing.cardLarge,
                AppSpacing.cardLarge,
              ),
              child: Stack(
                children: [
                  IgnorePointer(
                    ignoring: !_revealed,
                    child: AnnotatedText(
                      text: lesson.essay,
                      annotations: _annotations,
                      fontSize: 16,
                      height: 1.8,
                      onAnnotate: _annotate,
                      onCollect: _collectSelection,
                      onClear: _clear,
                    ),
                  ),
                  if (!_revealed)
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: BackdropFilter(
                          filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: Container(
                            color: scheme.surface.withValues(alpha: 0.42),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _copy(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('范文已复制')));
  }
}

/// 一条好词好句：英文、中文、用法说明分三层，避免中文挤成小灰字。
class _PhraseTile extends StatelessWidget {
  const _PhraseTile({
    required this.phrase,
    required this.controller,
    required this.draft,
  });

  final WritingPhrase phrase;
  final AppController controller;
  final FavoriteDraft draft;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  phrase.english,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
                if (phrase.chinese.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    phrase.chinese,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
                if (phrase.note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 14,
                        color: scheme.primary.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          phrase.note,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          FavoriteButton(controller: controller, draft: draft),
        ],
      ),
    );
  }
}
