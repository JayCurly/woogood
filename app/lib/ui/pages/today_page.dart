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
    required this.onOpenStats,
  });

  final AppController controller;
  final VoidCallback onStartReview;
  final VoidCallback onOpenReading;
  final VoidCallback onOpenWriting;
  final VoidCallback onOpenExternal;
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
                _OnboardingChecklist(controller: controller),
                _PlanCard(summary: summary, onStartReview: onStartReview),
                const SizedBox(height: AppSpacing.section),
                _MetricsGrid(summary: summary),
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
                  readingEnabled: summary.readingEnabled,
                  reservedMinutes: summary.dailyMinutes - summary.wordMinutes,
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
                    '新闻 3 篇 · 故事 1 篇',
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

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.summary});

  final TodaySummary summary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 780 ? 4 : 2;
        final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: width,
              child: _MetricCard(
                title: '错词总数',
                value: '${summary.totalWords}',
                icon: Icons.menu_book,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            SizedBox(
              width: width,
              child: _MetricCard(
                title: '今日已复习',
                value: '${summary.reviewedToday}',
                icon: Icons.check_circle_outline,
                color: context.appColors.success,
              ),
            ),
            SizedBox(
              width: width,
              child: _MetricCard(
                title: '已到期',
                value: '${summary.dueWords}',
                icon: Icons.schedule,
                color: context.appColors.warning,
              ),
            ),
            SizedBox(
              width: width,
              child: _MetricCard(
                title: '尚未开始',
                value: '${summary.newWords}',
                icon: Icons.fiber_new,
                color: context.appColors.accent,
              ),
            ),
          ],
        );
      },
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
    required this.readingEnabled,
    required this.reservedMinutes,
    required this.onOpen,
  });

  final ReadingArticle? article;
  final bool readingEnabled;
  final int reservedMinutes;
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
                if (reservedMinutes > 0 && readingEnabled)
                  Text(
                    '预留 $reservedMinutes 分钟',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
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

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.summary, required this.onStartReview});

  final TodaySummary summary;
  final VoidCallback onStartReview;

  @override
  Widget build(BuildContext context) {
    final finished = summary.isWordPlanFinished;
    final now = DateTime.now();
    const weekdays = ['一', '二', '三', '四', '五', '六', '日'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${now.month}月${now.day}日 · 周${weekdays[now.weekday - 1]}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            Text(
              finished ? '今天的单词计划已完成' : '今天计划复习 ${summary.plannedWords} 个词',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              finished
                  ? '没有到期或可新增的单词，可以休息，也可以继续阅读。'
                  : '预计约 ${summary.estimatedMinutes} 分钟；单词时间预算 ${summary.wordMinutes} 分钟。',
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: finished ? null : onStartReview,
              icon: const Icon(Icons.play_arrow),
              label: Text(finished ? '今日已完成' : '开始复习'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;

  /// 语义色：总览 = 主色，已完成 = 成功，待办 = 警告，新内容 = 强调。
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.soft(color),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: Theme.of(context).textTheme.headlineSmall),
                  Text(title, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
