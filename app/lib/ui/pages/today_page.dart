import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/daily_post_repository.dart';
import '../../data/reading_repository.dart';
import '../../data/study_models.dart';
import '../../data/writing_repository.dart';
import '../../services/onboarding.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({
    super.key,
    required this.controller,
    required this.onStartReview,
    required this.onOpenReading,
    required this.onOpenWriting,
    required this.onOpenExternal,
    required this.onOpenForum,
    required this.onOpenStats,
  });

  final AppController controller;
  final VoidCallback onStartReview;
  final VoidCallback onOpenReading;
  final VoidCallback onOpenWriting;
  final VoidCallback onOpenExternal;
  final VoidCallback onOpenForum;
  final VoidCallback onOpenStats;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final summary = controller.summary;
        if (summary == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.page),
              children: [
                _GreetingCard(controller: controller),
                const SizedBox(height: AppSpacing.section),
                _OnboardingChecklist(controller: controller),
                _WordCard(summary: summary, onStartReview: onStartReview),
                const SizedBox(height: AppSpacing.section),
                _EchoCard(
                  signedIn: controller.signedIn,
                  topic: controller.forumTopicForToday,
                  topicZh: controller.forumTopicZhForToday,
                  onOpen: onOpenForum,
                ),
                const SizedBox(height: AppSpacing.section),
                _ExternalCard(
                  posts: controller.externalPosts,
                  onOpen: onOpenExternal,
                ),
                const SizedBox(height: AppSpacing.section),
                _StatsCard(
                  stats: controller.statistics,
                  onOpenStats: onOpenStats,
                ),
                const SizedBox(height: AppSpacing.section),
                _ReadingCard(
                  article: controller.article,
                  onOpen: onOpenReading,
                ),
                const SizedBox(height: AppSpacing.section),
                _WritingCard(
                  lesson: controller.writingLesson,
                  enabled: controller.aiConfig?.writingEnabled ?? false,
                  onOpen: onOpenWriting,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GreetingCard extends StatelessWidget {
  const _GreetingCard({required this.controller});

  final AppController controller;

  String _greeting(int hour) {
    if (hour >= 5 && hour < 12) return '早上好';
    if (hour >= 12 && hour < 18) return '下午好';
    return '晚上好';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = _greeting(now.hour);
    final nickname = controller.forumNickname?.trim() ?? '';
    final text = controller.signedIn && nickname.isNotEmpty
        ? '$greeting，$nickname'
        : greeting;
    final scheme = Theme.of(context).colorScheme;
    final isDay = now.hour >= 5 && now.hour < 18;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primary.withValues(alpha: 0.13),
              scheme.primary.withValues(alpha: 0.04),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
                  size: 19,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingChecklist extends StatelessWidget {
  const _OnboardingChecklist({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: OnboardingStore.checklistHidden,
      builder: (context, hidden, _) {
        if (hidden) return const SizedBox.shrink();
        final summary = controller.summary;
        final items = <(String, bool)>[
          ('导入错词，或等一次云同步', (summary?.totalWords ?? 0) > 0),
          ('完成第一次单词复习', (controller.statistics?.totalReviews ?? 0) > 0),
          (
            '有一篇阅读或写作素材',
            controller.article != null || controller.writingLesson != null,
          ),
          ('收藏一个单词或句子', controller.favorites.isNotEmpty),
        ];
        final done = items.where((item) => item.$2).length;
        if (done == items.length) return const SizedBox.shrink();
        final colors = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.section),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.card,
                12,
                AppSpacing.card,
                AppSpacing.small,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.waving_hand_outlined,
                        color: context.appColors.accent,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '上手清单 $done/${items.length}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: '不再显示',
                        visualDensity: VisualDensity.compact,
                        onPressed: OnboardingStore.hideChecklist,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Icon(
                            item.$2
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 18,
                            color: item.$2 ? colors.primary : colors.outline,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.$1,
                              style: TextStyle(
                                decoration: item.$2
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: item.$2 ? colors.outline : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ExternalCard extends StatelessWidget {
  const _ExternalCard({required this.posts, required this.onOpen});

  final List<ExternalPost> posts;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final today = '${now.year}-${two(now.month)}-${two(now.day)}';
    final todays = posts.where((post) => post.day == today).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final read = todays.where((post) => post.isRead).length;
    final newsCount = todays.where((post) => post.isNews).length;
    final featureCount = todays.length - newsCount;
    final lead = todays.isEmpty ? null : todays.first;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.newspaper, color: scheme.primary),
                  const SizedBox(width: 8),
                  Text('每日外刊', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(width: 8),
                  Text(
                    todays.isEmpty ? '今天还没发布' : '$read/${todays.length} 已读',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Text(
                    '${now.month}月${now.day}日',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (lead == null)
                Text(
                  '新闻与故事，读报纸的感觉。发布后这里会出现今天的头条。',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else ...[
                Text(
                  lead.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${lead.kindLabel} · ${lead.wordCount} 词 · 共 ${todays.length} 篇',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    todays.isEmpty
                        ? '新闻与栏目每日更新'
                        : featureCount > 0
                            ? '新闻 $newsCount 篇 · 栏目 $featureCount 篇'
                            : '新闻 $newsCount 篇',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: const Text('去读外刊'),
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

class _EchoCard extends StatelessWidget {
  const _EchoCard({
    required this.signedIn,
    required this.topic,
    required this.topicZh,
    required this.onOpen,
  });

  final bool signedIn;
  final String topic;
  final String topicZh;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.card),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.forum_outlined, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '回声 · Echo',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          signedIn ? '可发帖参与' : '游客可读',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '今日话题',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      topic.isEmpty ? '今日话题更新中…' : topic,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.4,
                      ),
                    ),
                    if (topic.isNotEmpty && topicZh.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        topicZh,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Icon(
                  Icons.chevron_right,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats, required this.onOpenStats});

  final StatisticsData? stats;
  final VoidCallback onOpenStats;

  @override
  Widget build(BuildContext context) {
    final stats = this.stats;
    final colors = context.appColors;
    final total = stats?.totalReviews ?? 0;
    final goodRate = total == 0
        ? 0
        : ((stats!.goodCount * 100) / total).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.insights_outlined, color: context.appColors.accent),
                const SizedBox(width: 8),
                Text('学习数据', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                TextButton(
                  onPressed: onOpenStats,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('查看统计'),
                      Icon(Icons.chevron_right, size: 18),
                    ],
                  ),
                ),
              ],
            ),
            if (stats == null || total == 0)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 4),
                child: Text(
                  '完成几次复习后，这里会显示连续天数、累计复习和评价占比。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _StatBlock(
                      label: '连续学习',
                      value: '${stats.streakDays}',
                      unit: '天',
                    ),
                  ),
                  Expanded(
                    child: _StatBlock(
                      label: '累计复习',
                      value: '$total',
                      unit: '次',
                    ),
                  ),
                  Expanded(
                    child: _StatBlock(
                      label: '认识占比',
                      value: '$goodRate',
                      unit: '%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 8,
                  child: Row(
                    children: [
                      for (final slice in [
                        (stats.againCount, colors.danger),
                        (stats.hardCount, colors.warning),
                        (stats.goodCount, colors.success),
                      ])
                        if (slice.$1 > 0)
                          Expanded(
                            flex: slice.$1,
                            child: ColoredBox(color: slice.$2),
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  _LegendDot(
                    color: colors.danger,
                    text: '不认识 ${stats.againCount}',
                  ),
                  _LegendDot(
                    color: colors.warning,
                    text: '模糊 ${stats.hardCount}',
                  ),
                  _LegendDot(
                    color: colors.success,
                    text: '认识 ${stats.goodCount}',
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(width: 2),
            Text(unit, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _ReadingCard extends StatelessWidget {
  const _ReadingCard({
    required this.article,
    required this.onOpen,
  });

  final ReadingArticle? article;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final article = this.article;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.article_outlined),
                const SizedBox(width: 8),
                Text('每日阅读', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 10),
            if (article == null)
              const Text('还没有文章。到「阅读」页生成一篇，或等另一台设备生成后同步过来。')
            else ...[
              Text(
                article.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                '${article.wordCount} 词 · ${article.questions.length} 道题',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.menu_book),
              label: Text(article == null ? '去阅读页' : '开始阅读'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WritingCard extends StatelessWidget {
  const _WritingCard({
    required this.lesson,
    required this.enabled,
    required this.onOpen,
  });

  final WritingLesson? lesson;
  final bool enabled;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final lesson = this.lesson;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.edit_note),
                const SizedBox(width: 8),
                Text('每日写作', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                if (!enabled)
                  Text('未启用', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 10),
            if (lesson == null)
              Text(
                enabled
                    ? '还没有写作素材。到「写作」页生成一份，或等另一台设备生成后同步过来。'
                    : '在设置中打开「同时启用写作素材」后，这里会显示每日主题与范文。',
              )
            else ...[
              Text(
                lesson.topic,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                '范文 ${lesson.wordCount} 词 · ${lesson.phrases.length} 条好词好句',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.edit_outlined),
              label: Text(lesson == null ? '去写作页' : '查看范文'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({required this.summary, required this.onStartReview});

  final TodaySummary summary;
  final VoidCallback onStartReview;

  @override
  Widget build(BuildContext context) {
    final finished = summary.isWordPlanFinished;
    final now = DateTime.now();
    const weekdays = ['一', '二', '三', '四', '五', '六', '日'];
    final title = finished
        ? '今天的单词计划已完成'
        : summary.reviewedToday > 0
        ? '今天还剩 ${summary.plannedWords} 个词'
        : '今天计划复习 ${summary.plannedWords} 个词';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${now.month}月${now.day}日 · 周${weekdays[now.weekday - 1]}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  onPressed: finished ? null : onStartReview,
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: Text(finished ? '已完成' : '开始复习'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '错词 ${summary.totalWords} · 已复习 ${summary.reviewedToday} · '
              '待复习 ${summary.dueWords} · 尚未开始 ${summary.newWords}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
