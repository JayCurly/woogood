import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/annotations_repository.dart';
import '../../data/favorites_repository.dart';
import '../../data/reading_repository.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/annotated_text.dart';
import '../widgets/favorite_button.dart';
import '../../services/exam_level.dart';
import '../../services/reading_types.dart';

class ReadingPage extends StatefulWidget {
  const ReadingPage({super.key, required this.controller, this.onSwipeSection});

  final AppController controller;

  /// 在子页面最边缘还要往外滑时，切到导航栏的上一/下一板块。
  final ValueChanged<int>? onSwipeSection;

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

  /// 按考试大纲给题型：四六级是仔细阅读/选词填空/长篇阅读，考研是阅读/完形/新题型。
  List<ReadingTypeSpec> get _availableTypes =>
      readingTypesFor(widget.controller.examLevel);

  ExerciseType? get _effectivePendingType {
    if (_pendingType == null) return null;
    final types = _availableTypes.map((spec) => spec.type);
    return types.contains(_pendingType) ? _pendingType : ExerciseType.reading;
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
        final types = _availableTypes;
        final pendingType = _effectivePendingType;

        if (article == null) {
          return _EmptyState(
            enabled: enabled,
            freeAvailable: controller.signedIn,
            generating: controller.generatingArticle,
            level: controller.examLevel,
            selectedType: pendingType,
            availableTypes: types,
            onSelectType: _selectPendingType,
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
          _restoreAttempt(article);
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1100;
            final articlePane = _ArticlePane(
              article: article,
              controller: widget.controller,
              showTranslation: _result != null,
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
              onRetry: _retry,
              onGenerate: _generate,
              generating: controller.generatingArticle,
              error: _error,
            );
            final toolbar = _Toolbar(
              article: article,
              articleCount: controller.recentArticles.length,
              level: controller.examLevel,
              selectedType: pendingType,
              availableTypes: types,
              onSelectType: _selectPendingType,
              onOpenHistory: _showHistory,
              onGenerate: _generate,
              generating: controller.generatingArticle,
            );

            // 宽屏：左右两栏各自滚动，滑原文不会带走题目。
            if (wide) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        toolbar,
                        const SizedBox(height: 16),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: _ScrollPane(child: articlePane),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 4,
                                child: _ScrollPane(child: questionPane),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // 窄屏：原文和题目分成两页，用分段按钮切换；左右滑动也能切。
            return GestureDetector(
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity.abs() < 80) return;
                final toNext = velocity < 0;
                if (toNext && _mobilePane == 0) {
                  setState(() => _mobilePane = 1);
                  return;
                }
                if (!toNext && _mobilePane == 1) {
                  setState(() => _mobilePane = 0);
                  return;
                }
                // 已经在最边缘，继续往外滑就换导航板块。
                widget.onSwipeSection?.call(toNext ? 1 : -1);
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        toolbar,
                        const SizedBox(height: 16),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(
                              value: 0,
                              label: Text('原文'),
                              icon: Icon(Icons.article_outlined, size: 16),
                            ),
                            ButtonSegment(
                              value: 1,
                              label: Text('题目'),
                              icon: Icon(Icons.quiz_outlined, size: 16),
                            ),
                          ],
                          selected: {_mobilePane},
                          onSelectionChanged: (selection) {
                            setState(() => _mobilePane = selection.first);
                          },
                        ),
                        const SizedBox(height: 12),
                        if (_mobilePane == 0) articlePane else questionPane,
                      ],
                    ),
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
    final type = _effectivePendingType ?? _randomType();
    setState(() => _error = null);
    try {
      final config = widget.controller.aiConfig;
      if (config?.isReadingUsable ?? false) {
        await widget.controller.generateArticle(type);
      } else {
        await widget.controller.freeGenerateArticle(type);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  ExerciseType _randomType() {
    final types = _availableTypes;
    return types[DateTime.now().millisecond % types.length].type;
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

  /// 重开页面或重启 App 时，把上次提交过的作答读回来，不用重做。
  Future<void> _restoreAttempt(ReadingArticle article) async {
    final attempt = await widget.controller.latestReadingAttempt(article.id);
    if (!mounted || attempt == null) return;
    if (_answeredArticleId != article.id || _result != null) return;
    final answers = List<int?>.filled(article.questions.length, null);
    for (var index = 0; index < answers.length; index++) {
      if (index < attempt.answers.length) {
        answers[index] = attempt.answers[index];
      }
    }
    setState(() {
      _answers
        ..clear()
        ..addAll(answers);
      _result = ReadingResult(
        correct: attempt.correct,
        total: attempt.total,
        answers: attempt.answers,
      );
      _stopwatch.stop();
    });
  }

  /// 想再练一次时清空作答，不影响已经记录的历史。
  void _retry() {
    final article = widget.controller.article;
    if (article == null) return;
    setState(() {
      _result = null;
      _error = null;
      _answers
        ..clear()
        ..addAll(List<int?>.filled(article.questions.length, null));
      _stopwatch
        ..reset()
        ..start();
    });
  }

  void _selectPendingType(ExerciseType? type) {
    setState(() => _pendingType = type);
    final label = type == null
        ? '随机'
        : readingTypeLabel(widget.controller.examLevel, type);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('下次生成：$label，点「换一篇」开始'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _showHistory() async {
    final articles = widget.controller.recentArticles;
    if (articles.isEmpty) return;

    // 先查每篇有没有做过，列表里直接标「未做 / 已做 x/y」。
    final attempts = <String, ReadingAttemptRecord>{};
    for (final article in articles) {
      final attempt = await widget.controller.latestReadingAttempt(article.id);
      if (attempt != null) attempts[article.id] = attempt;
    }
    if (!mounted) return;

    final selected = await showDialog<ReadingArticle>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('历史练习（最近 7 次）'),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
            child: Text(
              '做过的点开可以看当时的选项和对照翻译。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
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
                  final attempt = attempts[article.id];
                  return ListTile(
                    title: Text(
                      article.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${readingTypeLabel(widget.controller.examLevel, article.exerciseType)} · '
                      '${local.month}月${local.day}日 · '
                      '${article.questions.length} 题 · '
                      '${attempt == null ? '未做' : '已做 ${attempt.correct}/${attempt.total}'}',
                    ),
                    trailing: attempt == null
                        ? null
                        : const Icon(Icons.check_circle_outline, size: 18),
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
    required this.level,
    required this.selectedType,
    required this.availableTypes,
    required this.onSelectType,
    required this.onOpenHistory,
    required this.onGenerate,
    required this.generating,
  });

  final ReadingArticle article;
  final int articleCount;
  final ExamLevel level;
  final ExerciseType? selectedType;
  final List<ReadingTypeSpec> availableTypes;
  final ValueChanged<ExerciseType?> onSelectType;
  final VoidCallback onOpenHistory;
  final Future<void> Function()? onGenerate;
  final bool generating;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('每日练习', style: Theme.of(context).textTheme.titleLarge),
        Chip(
          label: Text(readingTypeLabel(level, article.exerciseType)),
          visualDensity: VisualDensity.compact,
        ),
        _TypeMenu(
          value: selectedType,
          types: availableTypes,
          onChanged: onSelectType,
        ),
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

/// 选「换一篇」时生成的题型。当前文章的类型由左边的 Chip 显示。
class _TypeMenu extends StatelessWidget {
  const _TypeMenu({
    required this.value,
    required this.types,
    required this.onChanged,
  });

  final ExerciseType? value;
  final List<ReadingTypeSpec> types;
  final ValueChanged<ExerciseType?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: '选择「换一篇」时生成的题型',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerColor),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tune, size: 15, color: scheme.primary),
            const SizedBox(width: 6),
            DropdownButtonHideUnderline(
              child: DropdownButton<ExerciseType?>(
                value: value,
                isDense: true,
                borderRadius: BorderRadius.circular(14),
                style: TextStyle(fontSize: 13, color: scheme.onSurface),
                icon: const Icon(Icons.expand_more, size: 18),
                hint: const Text('随机', style: TextStyle(fontSize: 13)),
                items: [
                  const DropdownMenuItem<ExerciseType?>(
                    value: null,
                    child: Text('随机'),
                  ),
                  for (final spec in types)
                    DropdownMenuItem<ExerciseType?>(
                      value: spec.type,
                      child: Text(spec.label),
                    ),
                ],
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 左右分栏时每栏自己的滚动区，互不影响。
class _ScrollPane extends StatefulWidget {
  const _ScrollPane({required this.child});

  final Widget child;

  @override
  State<_ScrollPane> createState() => _ScrollPaneState();
}

class _ScrollPaneState extends State<_ScrollPane> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      child: SingleChildScrollView(
        controller: _controller,
        padding: const EdgeInsets.only(bottom: 24, right: 4),
        child: widget.child,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.enabled,
    required this.freeAvailable,
    required this.generating,
    required this.level,
    required this.selectedType,
    required this.availableTypes,
    required this.onSelectType,
    required this.onGenerate,
    required this.error,
  });

  final bool enabled;
  final bool freeAvailable;
  final bool generating;
  final ExamLevel level;
  final ExerciseType? selectedType;
  final List<ReadingTypeSpec> availableTypes;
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
                enabled || freeAvailable ? '选择题型，生成今天的练习' : '练习功能未启用',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                enabled
                    ? '按学习目标提供题型（七选五只出现在考研英语里）；选「随机」则由系统挑一种。'
                    : freeAvailable
                    ? '没填自己的 AI Key 也能用：每天 2 次免费额度，由公共额度生成。'
                    : '到「设置 → AI 出题」开启阅读题，或注册登录后使用每日免费额度。',
                textAlign: TextAlign.center,
              ),
              if (enabled || freeAvailable) ...[
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final spec in availableTypes)
                      _TypeChip(
                        label: spec.label,
                        selected: selectedType == spec.type,
                        onTap: () => onSelectType(spec.type),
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
                    generating
                        ? '生成中…'
                        : enabled
                        ? '生成${selectedType == null ? '随机' : readingTypeLabel(level, selectedType!)}练习'
                        : '免费生成练习',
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
  const _ArticlePane({
    required this.article,
    required this.controller,
    this.showTranslation = false,
  });

  final ReadingArticle article;
  final AppController controller;
  final bool showTranslation;

  @override
  State<_ArticlePane> createState() => _ArticlePaneState();
}

class _ArticlePaneState extends State<_ArticlePane> {
  List<AnnotationItem> _annotations = const [];
  var _translating = false;

  Future<void> _generateTranslation() async {
    if (_translating) return;
    setState(() => _translating = true);
    try {
      await widget.controller.translateArticle(widget.article);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _translating = false);
    }
  }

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
          .showSnackBar(const SnackBar(content: Text('已收藏句子/段落')));
      return;
    }

    final word = await widget.controller.collectWord(
      text,
      sourceTitle: widget.article.title,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('已加入生词本：${word?.word ?? text}')));
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final controller = widget.controller;
    final extras = parseArticleBody(article.body);
    final displayBody = extras.body;
    final typeLabel = readingTypeLabel(
      controller.examLevel,
      article.exerciseType,
    );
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
                    subtitle: '$typeLabel · ${article.wordCount} 词',
                    content: displayBody,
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
              '$typeLabel · ${article.wordCount} 词 · '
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
              text: displayBody,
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
            if (widget.showTranslation) ...[
              const Divider(height: 32),
              if (extras.translations.isEmpty)
                _TranslationMissing(
                  busy: _translating,
                  onGenerate: _generateTranslation,
                )
              else
                _TranslationList(
                  paragraphs: splitParagraphs(displayBody),
                  translations: extras.translations,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 旧文章还没有译文时的入口：单独补一次翻译。
class _TranslationMissing extends StatelessWidget {
  const _TranslationMissing({required this.busy, required this.onGenerate});

  final bool busy;
  final Future<void> Function() onGenerate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.card),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.translate, size: 18, color: scheme.primary),
              const SizedBox(width: 6),
              Text('这篇还没有译文', style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '生成一次后，以后点开这篇文章都能长按段落看中文。会消耗一次 AI 额度。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: busy ? null : onGenerate,
            icon: busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome, size: 18),
            label: Text(busy ? '翻译中…' : '生成翻译'),
          ),
        ],
      ),
    );
  }
}

/// 答完题后的对照翻译：一段英文对应一段中文，长按看中文，松手还原。
class _TranslationList extends StatelessWidget {
  const _TranslationList({
    required this.paragraphs,
    required this.translations,
  });

  final List<String> paragraphs;
  final List<String> translations;

  @override
  Widget build(BuildContext context) {
    final count = paragraphs.length < translations.length
        ? paragraphs.length
        : translations.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.translate,
              size: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Text('对照翻译', style: Theme.of(context).textTheme.titleSmall),
            const Spacer(),
            Text('长按段落看中文', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 10),
        for (var index = 0; index < count; index++)
          _TranslationParagraph(
            english: paragraphs[index],
            chinese: translations[index],
            index: index + 1,
          ),
        if (translations.length < paragraphs.length)
          Text('其余段落暂无译文。', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _TranslationParagraph extends StatefulWidget {
  const _TranslationParagraph({
    required this.english,
    required this.chinese,
    required this.index,
  });

  final String english;
  final String chinese;
  final int index;

  @override
  State<_TranslationParagraph> createState() => _TranslationParagraphState();
}

class _TranslationParagraphState extends State<_TranslationParagraph> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPressStart: (_) => setState(() => _pressed = true),
      onLongPressEnd: (_) => setState(() => _pressed = false),
      onLongPressCancel: () => setState(() => _pressed = false),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: _pressed
              ? scheme.primary.withValues(alpha: 0.08)
              : scheme.surfaceContainerHighest.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _pressed
                ? scheme.primary.withValues(alpha: 0.35)
                : Colors.transparent,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '第 ${widget.index} 段',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              _pressed ? widget.chinese : widget.english,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: _pressed ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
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
    required this.onRetry,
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
  final VoidCallback onRetry;
  final Future<void> Function()? onGenerate;
  final bool generating;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final finished = result != null;
    final bank = parseArticleBody(article.body).bank;
    final compactOptions =
        article.exerciseType == ExerciseType.cloze ||
        article.exerciseType == ExerciseType.bankedCloze ||
        article.exerciseType == ExerciseType.matching;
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
            if (bank.isNotEmpty) ...[
              const SizedBox(height: 10),
              _WordBankBlock(bank: bank),
            ],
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
                  compact: compactOptions,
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
                if (finished)
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('重做一遍'),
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

class _WordBankBlock extends StatelessWidget {
  const _WordBankBlock({required this.bank});

  final Map<String, String> bank;

  @override
  Widget build(BuildContext context) {
    final entries = bank.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return Container(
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
          Text('词库（15 选 10）', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              for (final entry in entries)
                Text(
                  '${entry.key}. ${entry.value}',
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
            ],
          ),
        ],
      ),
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
        child: Text(
          // 选词填空/段落匹配的选项就是字母本身，不再重复成「A. A」。
          text.isEmpty || text == label ? label : '$label. $text',
          style: const TextStyle(fontSize: 13),
        ),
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
