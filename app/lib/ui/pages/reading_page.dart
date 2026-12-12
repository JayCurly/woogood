import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/annotations_repository.dart';
import '../../data/favorites_repository.dart';
import '../../data/reading_repository.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/annotated_text.dart';
import '../widgets/favorite_button.dart';

class ReadingPage extends StatefulWidget {
  const ReadingPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage> {
  final _stopwatch = Stopwatch();
  final List<int?> _answers = [];
  String? _answeredArticleId;
  ReadingResult? _result;
  String? _error;
  var _mobilePane = 0;
  ExerciseType? _pendingType = ExerciseType.reading;

  @override
  void dispose() {
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final article = controller.article;
        final config = controller.aiConfig;
        final enabled = config?.isReadingUsable ?? false;

        if (article == null) {
          return _EmptyState(
            enabled: enabled,
            generating: controller.generatingArticle,
            selectedType: _pendingType,
            onSelectType: (type) => setState(() => _pendingType = type),
            onGenerate: _generate,
            error: _error,
          );
        }

        if (_answeredArticleId != article.id) {
          _answeredArticleId = article.id;
          _result = null;
          _answers
            ..clear()
            ..addAll(List<int?>.filled(article.questions.length, null));
          _stopwatch
            ..reset()
            ..start();
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1100;
            final articlePane = _ArticlePane(
              article: article,
              controller: widget.controller,
            );
            final questionPane = _QuestionPane(
              article: article,
              controller: widget.controller,
              answers: _answers,
              result: _result,
              onSelect: (index, value) {
                setState(() => _answers[index] = value);
              },
              onSubmit: _submit,
              onGenerate: enabled ? _generate : null,
              generating: controller.generatingArticle,
              error: _error,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Toolbar(
                        article: article,
                        articleCount: controller.recentArticles.length,
                        onOpenHistory: _showHistory,
                        onGenerate: enabled ? _generate : null,
                        generating: controller.generatingArticle,
                      ),
                      const SizedBox(height: 16),
                      wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 5, child: articlePane),
                                const SizedBox(width: 24),
                                Expanded(flex: 4, child: questionPane),
                              ],
                            )
                          : Column(
                              children: [
                                SegmentedButton<int>(
                                  segments: const [
                                    ButtonSegment(
                                      value: 0,
                                      label: Text('原文'),
                                      icon: Icon(
                                        Icons.article_outlined,
                                        size: 16,
                                      ),
                                    ),
                                    ButtonSegment(
                                      value: 1,
                                      label: Text('题目'),
                                      icon: Icon(Icons.quiz_outlined, size: 16),
                                    ),
                                  ],
                                  selected: {_mobilePane},
                                  onSelectionChanged: (selection) {
                                    setState(
                                      () => _mobilePane = selection.first,
                                    );
                                  },
                                ),
                                const SizedBox(height: 12),
                                if (_mobilePane == 0)
                                  articlePane
                                else
                                  questionPane,
                              ],
                            ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _generate() async {
    final type = _pendingType ?? _randomType();
    setState(() => _error = null);
    try {
      await widget.controller.generateArticle(type);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    }
  }

  ExerciseType _randomType() {
    final types = ExerciseType.values;
    return types[DateTime.now().millisecond % types.length];
  }

  Future<void> _submit() async {
    final article = widget.controller.article;
    if (article == null) return;
    if (_answers.any((answer) => answer == null)) {
      setState(() => _error = '还有题目没有作答。');
      return;
    }
    _stopwatch.stop();
    final result = await widget.controller.submitReading(
      article: article,
      answers: _answers.cast<int>(),
      durationMs: _stopwatch.elapsedMilliseconds,
    );
    if (!mounted) return;
    setState(() {
      _result = result;
      _error = null;
    });
  }

  Future<void> _showHistory() async {
    final articles = widget.controller.recentArticles;
    if (articles.isEmpty) return;

    final selected = await showDialog<ReadingArticle>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('历史练习（最近 7 次）'),
        children: [
          SizedBox(
            width: 560,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: articles.length,
                itemBuilder: (context, index) {
                  final article = articles[index];
                  final local = article.createdAt.toLocal();
                  return ListTile(
                    title: Text(
                      article.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${article.exerciseType.label} · '
                      '${local.month}月${local.day}日 · '
                      '${article.questions.length} 题',
                    ),
                    onTap: () => Navigator.of(context).pop(article),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );

    if (selected == null || !mounted) return;
    await widget.controller.openArticle(selected);
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.article,
    required this.articleCount,
    required this.onOpenHistory,
    required this.onGenerate,
    required this.generating,
  });

  final ReadingArticle article;
  final int articleCount;
  final VoidCallback onOpenHistory;
  final Future<void> Function()? onGenerate;
  final bool generating;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('每日练习', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(width: 10),
        Chip(label: Text(article.exerciseType.label)),
        const Spacer(),
        if (articleCount > 1)
          TextButton.icon(
            onPressed: onOpenHistory,
            icon: const Icon(Icons.history, size: 18),
            label: const Text('历史'),
          ),
        if (onGenerate != null)
          OutlinedButton.icon(
            onPressed: generating ? null : onGenerate,
            icon: const Icon(Icons.auto_awesome, size: 18),
            label: Text(generating ? '生成中…' : '换一篇'),
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.enabled,
    required this.generating,
    required this.selectedType,
    required this.onSelectType,
    required this.onGenerate,
    required this.error,
  });

  final bool enabled;
  final bool generating;
  final ExerciseType? selectedType;
  final ValueChanged<ExerciseType?> onSelectType;
  final Future<void> Function() onGenerate;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.article_outlined,
                size: 60,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                enabled ? '选择题型，生成今天的练习' : '练习功能未启用',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                enabled ? '阅读 40 分、完形 10 分、七选五 10 分，三种客观题都可以练。选「随机」则由系统挑一种。' : '到「设置 → AI 出题」确认「阅读题」已开启，并填好 Base URL、API Key 和模型名。此功能默认关闭，不启用不产生费用。',
                textAlign: TextAlign.center,
              ),
              if (enabled) ...[
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final type in ExerciseType.values)
                      _TypeChip(
                        label: type.label,
                        selected: selectedType == type,
                        onTap: () => onSelectType(type),
                      ),
                    _TypeChip(
                      label: '随机',
                      selected: selectedType == null,
                      onTap: () => onSelectType(null),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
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
                    generating ? '生成中…' : '生成${selectedType?.label ?? '随机'}练习',
                  ),
                ),
              ],
              if (error != null) ...[
                const SizedBox(height: 16),
                _ErrorBanner(message: error!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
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
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: selected ? primary.withValues(alpha: 0.10) : null,
          border: Border.all(
            color: selected ? primary : Theme.of(context).dividerColor,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? primary : Theme.of(context).colorScheme.onSurface,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 18, color: scheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: scheme.onErrorContainer,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticlePane extends StatefulWidget {
  const _ArticlePane({required this.article, required this.controller});

  final ReadingArticle article;
  final AppController controller;

  @override
  State<_ArticlePane> createState() => _ArticlePaneState();
}

class _ArticlePaneState extends State<_ArticlePane> {
  List<AnnotationItem> _annotations = const [];

  @override
  void initState() {
    super.initState();
    _loadAnnotations();
  }

  @override
  void didUpdateWidget(covariant _ArticlePane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.article.id != widget.article.id) {
      _loadAnnotations();
    }
  }

  Future<void> _loadAnnotations() async {
    final items = await widget.controller.annotationsFor(
      'article',
      widget.article.id,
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
      refType: 'article',
      refId: widget.article.id,
      start: start,
      end: end,
      text: text,
      style: style,
    );
    await _loadAnnotations();
  }

  Future<void> _clear(int start, int end) async {
    await widget.controller.removeAnnotationsInRange(
      'article',
      widget.article.id,
      start,
      end,
    );
    await _loadAnnotations();
  }

  Future<void> _collectSelection(String text, int start, int end) async {
    if (RegExp(r'\s').hasMatch(text.trim())) {
      await widget.controller.collectSentence(
        text: text,
        sourceTitle: widget.article.title,
        refType: 'article',
        refId: widget.article.id,
        start: start,
        end: end,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('??????/??')));
      return;
    }

    final word = await widget.controller.collectWord(
      text,
      sourceTitle: widget.article.title,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('??????????${word?.word ?? text}')));
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final controller = widget.controller;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    article.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                FavoriteButton(
                  controller: controller,
                  size: 22,
                  draft: FavoriteDraft(
                    kind: FavoriteKind.article,
                    refId: article.id,
                    title: article.title,
                    subtitle:
                        '${article.exerciseType.label} · ${article.wordCount} 词',
                    content: article.body,
                    extra: {
                      'source': 'reading',
                      'instructions': article.instructions,
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${article.exerciseType.label} · ${article.wordCount} 词 · '
              '${article.createdAt.toLocal().month}月${article.createdAt.toLocal().day}日生成',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (article.instructions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                article.instructions,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const Divider(height: 24),
            AnnotatedText(
              text: article.body,
              annotations: _annotations,
              fontSize: 16,
              height: 1.85,
              onAnnotate: _annotate,
              onCollect: _collectSelection,
              onClear: _clear,
            ),
            const SizedBox(height: 10),
            Text(
              '选中文字后可以高亮、划线，或加入生词本。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionPane extends StatelessWidget {
  const _QuestionPane({
    required this.article,
    required this.controller,
    required this.answers,
    required this.result,
    required this.onSelect,
    required this.onSubmit,
    required this.onGenerate,
    required this.generating,
    required this.error,
  });

  final ReadingArticle article;
  final AppController controller;
  final List<int?> answers;
  final ReadingResult? result;
  final void Function(int questionIndex, int value) onSelect;
  final Future<void> Function() onSubmit;
  final Future<void> Function()? onGenerate;
  final bool generating;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final finished = result != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('答题', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                if (finished)
                  Chip(
                    label: Text('${result!.correct}/${result!.total}'),
                    backgroundColor:
                        (result!.correct * 2 >= result!.total
                                ? context.appColors.success
                                : context.appColors.warning)
                            .withValues(alpha: 0.16),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (article.exerciseType == ExerciseType.newType)
              _NewTypeQuestions(
                article: article,
                controller: controller,
                answers: answers,
                submitted: finished,
                onSelect: onSelect,
              )
            else
              for (var index = 0; index < article.questions.length; index++)
                _QuestionBlock(
                  index: index,
                  article: article,
                  controller: controller,
                  question: article.questions[index],
                  selected: answers[index],
                  submitted: finished,
                  compact: article.exerciseType == ExerciseType.cloze,
                  onSelect: (value) => onSelect(index, value),
                ),
            const SizedBox(height: 8),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ErrorBanner(message: error!),
              ),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (!finished)
                  FilledButton.icon(
                    onPressed: onSubmit,
                    icon: const Icon(Icons.check),
                    label: const Text('提交答案'),
                  ),
                if (finished && onGenerate != null)
                  OutlinedButton.icon(
                    onPressed: generating ? null : onGenerate,
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(generating ? '生成中…' : '再来一组'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 七选五：选项共用一组 A–G，每个空选一个字母。
class _NewTypeQuestions extends StatelessWidget {
  const _NewTypeQuestions({
    required this.article,
    required this.controller,
    required this.answers,
    required this.submitted,
    required this.onSelect,
  });

  final ReadingArticle article;
  final AppController controller;
  final List<int?> answers;
  final bool submitted;
  final void Function(int index, int value) onSelect;

  @override
  Widget build(BuildContext context) {
    final options = article.questions.isEmpty
        ? const <String>[]
        : article.questions.first.options;
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < options.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${String.fromCharCode(65 + index)}. ${options[index]}',
                    style: const TextStyle(fontSize: 13, height: 1.45),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var index = 0; index < article.questions.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    article.questions[index].stem,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                DropdownButton<int>(
                  value: answers[index],
                  hint: const Text('选择'),
                  items: [
                    for (var i = 0; i < options.length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(String.fromCharCode(65 + i)),
                      ),
                  ],
                  onChanged: submitted
                      ? null
                      : (value) {
                          if (value != null) onSelect(index, value);
                        },
                ),
                if (submitted) ...[
                  const SizedBox(width: 10),
                  Icon(
                    answers[index] == article.questions[index].answerIndex
                        ? Icons.check_circle
                        : Icons.cancel,
                    size: 18,
                    color:
                        answers[index] == article.questions[index].answerIndex
                        ? context.appColors.success
                        : context.appColors.danger,
                  ),
                ],
                FavoriteButton(
                  controller: controller,
                  draft: FavoriteDraft(
                    kind: FavoriteKind.question,
                    refId: article.questions[index].id,
                    title: article.questions[index].stem,
                    subtitle:
                        '${article.title} · 答案 '
                        '${article.questions[index].answerLetter}',
                    content: [
                      for (
                        var i = 0;
                        i < article.questions[index].options.length;
                        i++
                      )
                        '${String.fromCharCode(65 + i)}. '
                            '${article.questions[index].options[i]}',
                    ].join('\n'),
                    extra: {
                      'answer': article.questions[index].answerLetter,
                      'evidence': article.questions[index].evidence,
                      'explanation': article.questions[index].explanation,
                      'article': article.title,
                    },
                  ),
                ),
              ],
            ),
          ),
        if (submitted)
          for (var index = 0; index < article.questions.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${index + 1}. 答案 '
                '${article.questions[index].answerLetter}：'
                '${article.questions[index].explanation}',
                style: const TextStyle(fontSize: 12, height: 1.5),
              ),
            ),
        if (submitted) const SizedBox(height: 4),
        if (submitted) Text('', style: TextStyle(color: primary)),
      ],
    );
  }
}

class _QuestionBlock extends StatelessWidget {
  const _QuestionBlock({
    required this.index,
    required this.article,
    required this.controller,
    required this.question,
    required this.selected,
    required this.submitted,
    required this.compact,
    required this.onSelect,
  });

  final int index;
  final ReadingArticle article;
  final AppController controller;
  final ReadingQuestion question;
  final int? selected;
  final bool submitted;
  final bool compact;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  question.stem.isEmpty ? '${index + 1}.' : question.stem,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
              FavoriteButton(
                controller: controller,
                draft: FavoriteDraft(
                  kind: FavoriteKind.question,
                  refId: question.id,
                  title: question.stem.isEmpty
                      ? '第 ${index + 1} 题'
                      : question.stem,
                  subtitle: '${article.title} · 答案 ${question.answerLetter}',
                  content: [
                    for (var i = 0; i < question.options.length; i++)
                      '${String.fromCharCode(65 + i)}. ${question.options[i]}',
                  ].join('\n'),
                  extra: {
                    'answer': question.answerLetter,
                    'evidence': question.evidence,
                    'explanation': question.explanation,
                    'article': article.title,
                    'type': question.type,
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (compact)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (
                  var optionIndex = 0;
                  optionIndex < question.options.length;
                  optionIndex++
                )
                  _CompactOption(
                    label: String.fromCharCode(65 + optionIndex),
                    text: question.options[optionIndex],
                    selected: selected == optionIndex,
                    correct: submitted && question.answerIndex == optionIndex,
                    wrong:
                        submitted &&
                        selected == optionIndex &&
                        selected != question.answerIndex,
                    onTap: submitted ? null : () => onSelect(optionIndex),
                    primary: primary,
                  ),
              ],
            )
          else
            for (
              var optionIndex = 0;
              optionIndex < question.options.length;
              optionIndex++
            )
              _OptionTile(
                label: String.fromCharCode(65 + optionIndex),
                text: question.options[optionIndex],
                selected: selected == optionIndex,
                correct: submitted && question.answerIndex == optionIndex,
                wrong:
                    submitted &&
                    selected == optionIndex &&
                    selected != question.answerIndex,
                onTap: submitted ? null : () => onSelect(optionIndex),
                primary: primary,
              ),
          if (submitted) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '答案：${question.answerLetter}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (question.evidence.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      '原文依据：${question.evidence}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(fontStyle: FontStyle.italic),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    question.explanation,
                    style: const TextStyle(fontSize: 13, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompactOption extends StatelessWidget {
  const _CompactOption({
    required this.label,
    required this.text,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
    required this.primary,
  });

  final String label;
  final String text;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback? onTap;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final background = correct
        ? context.appColors.success.withValues(alpha: 0.14)
        : wrong
        ? context.appColors.danger.withValues(alpha: 0.12)
        : selected
        ? primary.withValues(alpha: 0.08)
        : null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected || correct
                ? primary.withValues(alpha: 0.5)
                : Theme.of(context).dividerColor,
          ),
        ),
        child: Text('$label. $text', style: const TextStyle(fontSize: 13)),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.text,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
    required this.primary,
  });

  final String label;
  final String text;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback? onTap;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final Color? background = correct
        ? context.appColors.success.withValues(alpha: 0.14)
        : wrong
        ? context.appColors.danger.withValues(alpha: 0.12)
        : selected
        ? primary.withValues(alpha: 0.08)
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected || correct
                  ? primary.withValues(alpha: 0.5)
                  : Theme.of(context).dividerColor,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$label.',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? primary : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(text, style: const TextStyle(height: 1.45))),
            ],
          ),
        ),
      ),
    );
  }
}
