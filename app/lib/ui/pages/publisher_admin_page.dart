import 'dart:async';
import 'dart:math' show max;

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/daily_post_repository.dart';
import '../../services/app_config.dart';
import '../../services/forum_models.dart';
import '../theme/app_spacing.dart';
import 'feedback_page.dart';

/// 发布者管理：外刊每日数量、今日/明日篇目、免费积分参数。只有发布者账号可见。
class PublisherAdminPage extends StatefulWidget {
  const PublisherAdminPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<PublisherAdminPage> createState() => _PublisherAdminPageState();
}

class _PublisherAdminPageState extends State<PublisherAdminPage> {
  final _news = TextEditingController();
  final _features = TextEditingController();
  final _dailyBase = TextEditingController();
  final _activeBonus = TextEditingController();
  final _globalCap = TextEditingController();
  final _feedbackBonus = TextEditingController();
  final _batteryCap = TextEditingController();
  final _firstPostBonus = TextEditingController();
  final _interactionBonus = TextEditingController();
  final _interactionDailyLimit = TextEditingController();
  var _loaded = false;
  var _saving = false;
  var _forumTopicAuto = true;
  var _externalAutoEnabled = true;
  var _externalAutoTime = '06:30';
  final Set<String> _topicBusy = <String>{};

  @override
  void initState() {
    super.initState();
    _fill(widget.controller.appConfig);
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    try {
      final config = await widget.controller.loadAppConfig();
      if (mounted) _fill(config);
      await widget.controller.refreshExternalPosts();
      await widget.controller.loadTodayActiveCount();
      await widget.controller.loadPublisherForumTopics();
      await widget.controller.loadPublisherAiUsage();
    } catch (_) {
      // 离线时继续用本机配置和缓存。
    }
  }

  void _fill(AppConfig config) {
    _loaded = true;
    _news.text = '${config.newsCount}';
    _features.text = '${config.featureCount}';
    _dailyBase.text = '${config.dailyBase}';
    _activeBonus.text = '${config.activeBonus}';
    _globalCap.text = '${config.globalCap}';
    _feedbackBonus.text = '${config.feedbackBonus}';
    _batteryCap.text = '${config.batteryCap}';
    _firstPostBonus.text = '${config.firstPostBonus}';
    _interactionBonus.text = '${config.interactionBonus}';
    _interactionDailyLimit.text = '${config.interactionDailyLimit}';
    _forumTopicAuto = config.forumTopicAuto;
    _externalAutoEnabled = config.externalAutoEnabled;
    _externalAutoTime = config.externalAutoTime;
  }

  @override
  void dispose() {
    _news.dispose();
    _features.dispose();
    _dailyBase.dispose();
    _activeBonus.dispose();
    _globalCap.dispose();
    _feedbackBonus.dispose();
    _batteryCap.dispose();
    _firstPostBonus.dispose();
    _interactionBonus.dispose();
    _interactionDailyLimit.dispose();
    super.dispose();
  }

  int _read(TextEditingController controller, int fallback) {
    return int.tryParse(controller.text.trim()) ?? fallback;
  }

  Future<void> _pickExternalTime() async {
    final parts = _externalAutoTime.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 6,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '') ?? 30,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !mounted) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    setState(() => _externalAutoTime = '$hh:$mm');
  }

  String _autoStatusText() {
    final config = widget.controller.appConfig;
    final status = config.externalAutoLastStatus.trim();
    if (status.isEmpty) return '还没有自动运行记录。';
    String label = status;
    if (status.startsWith('complete')) {
      label = '已完成';
    } else if (status.startsWith('partial')) {
      label = '已生成部分，等待下次检查补全';
    } else if (status.startsWith('waiting')) {
      label = '等待补全';
    } else if (status.startsWith('error')) {
      label = '失败：${status.substring('error:'.length)}';
    }
    final at = config.externalAutoLastRunAt;
    final time = at == null
        ? ''
        : ' · ${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')} '
              '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    return '上次自动运行：${config.externalAutoLastDay}$time · $label';
  }

  Future<void> _save() async {
    if (_saving) return;
    final config = AppConfig(
      newsCount: _read(_news, 5).clamp(1, 10),
      featureCount: _read(_features, 1).clamp(0, 5),
      dailyBase: _read(_dailyBase, 20).clamp(0, 200),
      activeBonus: _read(_activeBonus, 10).clamp(0, 100),
      globalCap: _read(_globalCap, 300).clamp(0, 5000),
      feedbackBonus: _read(_feedbackBonus, 5).clamp(0, 100),
      batteryCap: _read(_batteryCap, 30).clamp(0, 500),
      firstPostBonus: _read(_firstPostBonus, 10).clamp(0, 100),
      interactionBonus: _read(_interactionBonus, 5).clamp(0, 100),
      interactionDailyLimit: _read(_interactionDailyLimit, 3).clamp(0, 20),
      forumTopicAuto: _forumTopicAuto,
      externalAutoEnabled: _externalAutoEnabled,
      externalAutoTime: _externalAutoTime,
    );
    setState(() => _saving = true);
    try {
      await widget.controller.saveAppConfig(config);
      final fresh = await widget.controller.loadAppConfig();
      if (!mounted) return;
      _fill(fresh);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已保存，积分参数当天立即生效')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('保存没成功：$error')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deletePost(ExternalPost post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除这篇外刊'),
        content: Text('「${post.title}」会从云端和本机删除，其他设备刷新后也会消失。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await widget.controller.deleteExternalPost(post);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已删除')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('没删掉：$error')));
    }
  }

  Future<void> _regeneratePost(ExternalPost post) async {
    try {
      await widget.controller.regenerateExternalPost(post);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已替换成新的一篇')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('这次没换成：$error')));
    }
  }

  Future<void> _fillMissing(String day) async {
    try {
      final count = await widget.controller.publishMissingExternalPosts(day);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(count > 0 ? '已补全 $count 篇缺少的篇目' : '这一天已经齐了'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('补全失败：$error')));
    }
  }

  String _missingLabel(int news, int features) {
    final parts = <String>[
      if (news > 0) '新闻 $news 篇',
      if (features > 0) '栏目 $features 篇',
    ];
    if (parts.isEmpty) return '补全缺少篇目';
    return '补全缺少篇目（${parts.join('、')}）';
  }

  Future<void> _editTopic(
    String day,
    String? current,
    String currentZh,
  ) async {
    final input = TextEditingController(text: current ?? '');
    final inputZh = TextEditingController(text: currentZh.trim());
    String? error;
    var saving = false;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('编辑每日话题'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: input,
                    maxLength: 240,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: '英文话题',
                      hintText:
                          '例如：What is one habit that has made your life better?',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: inputZh,
                    maxLength: 240,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: '中文翻译',
                      hintText: '例如：哪一个习惯让你的生活变得更好？',
                      border: const OutlineInputBorder(),
                      errorText: error,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final text = input.text.trim();
                      final textZh = inputZh.text.trim();
                      if (text.isEmpty) {
                        setDialogState(() => error = '话题不能为空');
                        return;
                      }
                      if (textZh.isEmpty) {
                        setDialogState(() => error = '中文翻译不能为空');
                        return;
                      }
                      setDialogState(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        await widget.controller.saveForumTopic(
                          day,
                          text,
                          topicZh: textZh,
                        );
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(true);
                        }
                      } catch (e) {
                        if (dialogContext.mounted) {
                          setDialogState(() {
                            saving = false;
                            error = '$e';
                          });
                        }
                      }
                    },
              child: Text(saving ? '保存中…' : '保存'),
            ),
          ],
        ),
      ),
    );
    input.dispose();
    inputZh.dispose();
    if (saved == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('今日话题已保存')));
    }
  }

  Future<void> _generateTopic(String day) async {
    if (_topicBusy.contains(day)) return;
    setState(() => _topicBusy.add(day));
    try {
      final candidates = await widget.controller.generateForumTopic(day);
      if (!mounted) return;
      if (candidates.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('这次没生成出话题，稍后再试？')));
        return;
      }
      final picked = await showDialog<ForumTopicCandidate>(
        context: context,
        builder: (dialogContext) => _TopicCandidatesDialog(
          controller: widget.controller,
          day: day,
          initial: candidates,
        ),
      );
      if (picked == null || !mounted) return;
      await widget.controller.saveForumTopic(
        day,
        picked.topic,
        topicZh: picked.topicZh,
        category: picked.category,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已保存话题：${picked.topic}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('生成失败：$error')));
    } finally {
      if (mounted) setState(() => _topicBusy.remove(day));
    }
  }

  Future<void> _deleteTopic(String day) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除每日话题'),
        content: Text('删除 $day 的话题？删除后未重新生成前不会显示。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await widget.controller.deleteForumTopic(day);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('话题已删除')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败：$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('发布者管理')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final now = DateTime.now();
              String two(int v) => v.toString().padLeft(2, '0');
              final today = '${now.year}-${two(now.month)}-${two(now.day)}';
              final nextDay = DateTime(now.year, now.month, now.day + 1);
              final tomorrow =
                  '${nextDay.year}-${two(nextDay.month)}-${two(nextDay.day)}';
              final todayPosts = widget.controller.externalPosts
                  .where((post) => post.day == today)
                  .toList()
                ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
              final tomorrowPosts = widget.controller.externalPosts
                  .where((post) => post.day == tomorrow)
                  .toList()
                ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
              final generating = widget.controller.externalGenerating;
              final newsCount = widget.controller.appConfig.newsCount;
              final featureCount = widget.controller.appConfig.featureCount;
              final todayNews = todayPosts.where((post) => post.isNews).length;
              final todayFeatures =
                  todayPosts.where((post) => !post.isNews).length;
              final tomorrowNews =
                  tomorrowPosts.where((post) => post.isNews).length;
              final tomorrowFeatures =
                  tomorrowPosts.where((post) => !post.isNews).length;
              final missingTodayNews = max(0, newsCount - todayNews);
              final missingTodayFeatures = max(0, featureCount - todayFeatures);
              final missingTomorrowNews = max(0, newsCount - tomorrowNews);
              final missingTomorrowFeatures = max(
                0,
                featureCount - tomorrowFeatures,
              );
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  if (!_loaded) const LinearProgressIndicator(minHeight: 2),
                  if (generating)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(
                        value:
                            widget.controller.externalProgressTotal > 0
                            ? widget.controller.externalProgressDone /
                                  widget.controller.externalProgressTotal
                            : null,
                        minHeight: 4,
                      ),
                    ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.feedback_outlined),
                      title: const Text('用户反馈'),
                      subtitle: const Text('查看同学们发来的问题与建议'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) =>
                              FeedbackInboxPage(controller: widget.controller),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.people_outline),
                      title: const Text('今日活跃账号'),
                      subtitle: const Text('今天登录并打开过 App 的账号总数'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.controller.todayActiveCount == null
                                ? '—'
                                : '${widget.controller.todayActiveCount} 个',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          IconButton(
                            tooltip: '刷新',
                            onPressed: () => widget.controller
                                .loadTodayActiveCount(),
                            icon: const Icon(Icons.refresh, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.card),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('AI 用量与免费积分', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '按免费积分统计今日与近 7 天消耗；发布者自己不计入积分额度，'
                            '外部 AI 用量以云端服务商账单为准。',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          if (widget.controller.publisherAiUsage.isEmpty)
                            Text(
                              '暂无用量数据（点下方刷新或稍后再试）。',
                              style: theme.textTheme.bodySmall,
                            )
                          else
                            Builder(
                              builder: (context) {
                                final usage = widget.controller.publisherAiUsage;
                                int number(String key) =>
                                    (usage[key] as num?)?.toInt() ?? 0;
                                final used = number('usedToday');
                                final cap = number('globalCap');
                                final remaining = number('remainingCap');
                                final active = number('activeToday');
                                final rawDays = usage['days'];
                                final dayLines = <String>[];
                                if (rawDays is List) {
                                  for (final raw in rawDays) {
                                    if (raw is! Map) continue;
                                    final day = (raw['day'] ?? '').toString();
                                    final dayUsed =
                                        (raw['used'] as num?)?.toInt() ?? 0;
                                    final dayUsers =
                                        (raw['users'] as num?)?.toInt() ?? 0;
                                    if (day.isNotEmpty) {
                                      dayLines.add('$day：$dayUsed 分 / $dayUsers 人');
                                    }
                                  }
                                }
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 18,
                                      runSpacing: 8,
                                      children: [
                                        _UsageMetric(
                                          label: '今日已消耗',
                                          value: '$used 分',
                                        ),
                                        _UsageMetric(
                                          label: '全局每日上限',
                                          value: '$cap 分',
                                        ),
                                        _UsageMetric(
                                          label: '今日剩余额度',
                                          value: '$remaining 分',
                                        ),
                                        _UsageMetric(
                                          label: '今日计费账号',
                                          value: '$active 人',
                                        ),
                                      ],
                                    ),
                                    if (dayLines.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Text(
                                        '近 7 天：${dayLines.join('　')}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(height: 1.5),
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          widget.controller.loadPublisherAiUsage(),
                                      icon: const Icon(Icons.refresh, size: 16),
                                      label: const Text('刷新用量'),
                                    ),
                                  ],
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.card),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('外刊自动发布', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '外刊由云端抓取外网新闻并生成，不需要电脑或手机本地 AI Key。'
                            '到了设定时间且当天篇目未齐时，服务端每几分钟检查并自动补全；'
                            '当天已齐不会重复发布。',
                            style: theme.textTheme.bodySmall,
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('每天自动抓取并发布当天外刊'),
                            subtitle: const Text('服务端定时任务，使用发布者云端 AI 额度'),
                            value: _externalAutoEnabled,
                            onChanged: (value) => setState(
                              () => _externalAutoEnabled = value,
                            ),
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.schedule_outlined),
                            title: const Text('每日抓取时间（北京时间）'),
                            subtitle: Text(
                              _externalAutoTime,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            trailing: OutlinedButton(
                              onPressed: _pickExternalTime,
                              child: const Text('修改时间'),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '建议设在早间新闻更新之后（如 06:30）；当天尚未发布时改时间会按新时间执行。\n${_autoStatusText()}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.card),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('外刊每日数量', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '下一次发布开始生效。头条来自多家国际媒体的共同世界头条（回退 BBC World）；新闻按来源分散，同一天每个来源最多 1 篇；栏目来自 Wikipedia 等。',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          _NumberField(
                            controller: _news,
                            label: '每天新闻篇数（1–10）',
                          ),
                          const SizedBox(height: 10),
                          _NumberField(
                            controller: _features,
                            label: '每天栏目篇数（0–5）',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.card),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('今日 / 明日篇目', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '长按外刊页的文章也能删除或重新生成；重新生成会换一条不同来源、不重复的素材，顶替原位置。',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          _PostGroup(
                            label: '今天',
                            day: today,
                            posts: todayPosts,
                            busy: generating,
                            onDelete: _deletePost,
                            onRegenerate: _regeneratePost,
                          ),
                          if (missingTodayNews > 0 || missingTodayFeatures > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: OutlinedButton.icon(
                                onPressed: generating
                                    ? null
                                    : () => _fillMissing(today),
                                icon: const Icon(
                                  Icons.auto_awesome,
                                  size: 17,
                                ),
                                label: Text(
                                  _missingLabel(
                                    missingTodayNews,
                                    missingTodayFeatures,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 12),
                          _PostGroup(
                            label: '明天',
                            day: tomorrow,
                            posts: tomorrowPosts,
                            busy: generating,
                            onDelete: _deletePost,
                            onRegenerate: _regeneratePost,
                          ),
                          if (missingTomorrowNews > 0 ||
                              missingTomorrowFeatures > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: OutlinedButton.icon(
                                onPressed: generating
                                    ? null
                                    : () => _fillMissing(tomorrow),
                                icon: const Icon(
                                  Icons.auto_awesome,
                                  size: 17,
                                ),
                                label: Text(
                                  _missingLabel(
                                    missingTomorrowNews,
                                    missingTomorrowFeatures,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.card),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('回声每日话题', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '每天北京时间 00:05 自动生成当天话题（关闭开关后不自动生成）；也可以提前生成、编辑或删除今天/明天的话题。修改后记得点下方保存。',
                            style: theme.textTheme.bodySmall,
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('自动生成并发布每日话题'),
                            subtitle: const Text('服务端定时任务生成，使用发布者 AI 额度'),
                            value: _forumTopicAuto,
                            onChanged: (value) =>
                                setState(() => _forumTopicAuto = value),
                          ),
                          const Divider(height: 20),
                          _TopicGroup(
                            label: '今天',
                            day: today,
                            topic: widget.controller.forumTopicByDay(today),
                            topicZh: widget.controller.forumTopicZhByDay(today),
                            busy: _topicBusy.contains(today),
                            onEdit: () => _editTopic(
                              today,
                              widget.controller.forumTopicByDay(today),
                              widget.controller.forumTopicZhByDay(today),
                            ),
                            onGenerate: () => _generateTopic(today),
                            onDelete: () => _deleteTopic(today),
                          ),
                          const SizedBox(height: 12),
                          _TopicGroup(
                            label: '明天',
                            day: tomorrow,
                            topic: widget.controller.forumTopicByDay(tomorrow),
                            topicZh: widget.controller.forumTopicZhByDay(
                              tomorrow,
                            ),
                            busy: _topicBusy.contains(tomorrow),
                            onEdit: () => _editTopic(
                              tomorrow,
                              widget.controller.forumTopicByDay(tomorrow),
                              widget.controller.forumTopicZhByDay(tomorrow),
                            ),
                            onGenerate: () => _generateTopic(tomorrow),
                            onDelete: () => _deleteTopic(tomorrow),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.card),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('免费积分与电池', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '改完当天立即生效：电池容量是单用户余额上限，容量设 0 关闭免费积分。'
                            '每日基础积分和活跃奖励是启动充电；反馈、首次发帖和收到互动是额外充电，'
                            '电池满时不会溢出，花掉积分后有空位可以继续充到容量。'
                            '已用的积分不追回；全局每日上限是所有用户当天合计最多消耗的数量。',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          _NumberField(
                            controller: _batteryCap,
                            label: '每日积分电池容量（0–500，0 关闭免费积分）',
                          ),
                          const SizedBox(height: 10),
                          _NumberField(
                            controller: _dailyBase,
                            label: '每日基础积分（0–200）',
                          ),
                          const SizedBox(height: 10),
                          _NumberField(
                            controller: _activeBonus,
                            label: '活跃奖励（满 15 分钟，0–100）',
                          ),
                          const SizedBox(height: 10),
                          _NumberField(
                            controller: _feedbackBonus,
                            label: '反馈奖励积分（0–100，每天最多 1 次）',
                          ),
                          const SizedBox(height: 10),
                          _NumberField(
                            controller: _firstPostBonus,
                            label: '每日首次发帖奖励（0–100，0 关闭）',
                          ),
                          const SizedBox(height: 10),
                          _NumberField(
                            controller: _interactionBonus,
                            label: '收到互动奖励（0–100，帖子被赞/被评论、评论被赞）',
                          ),
                          const SizedBox(height: 10),
                          _NumberField(
                            controller: _interactionDailyLimit,
                            label: '每人每天最多领取互动奖励次数（0–20）',
                          ),
                          const SizedBox(height: 10),
                          _NumberField(
                            controller: _globalCap,
                            label: '全局每日消耗上限（0–5000）',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined, size: 18),
                    label: Text(_saving ? '保存中…' : '保存'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '只有发布者账号能看到这个页面。',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _UsageMetric extends StatelessWidget {
  const _UsageMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _TopicCandidatesDialog extends StatefulWidget {
  const _TopicCandidatesDialog({
    required this.controller,
    required this.day,
    required this.initial,
  });

  final AppController controller;
  final String day;
  final List<ForumTopicCandidate> initial;

  @override
  State<_TopicCandidatesDialog> createState() => _TopicCandidatesDialogState();
}

class _TopicCandidatesDialogState extends State<_TopicCandidatesDialog> {
  late List<ForumTopicCandidate> _candidates = widget.initial;
  var _busy = false;
  String? _error;

  Future<void> _refresh() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final next = await widget.controller.generateForumTopic(
        widget.day,
        excludeTopics: [
          for (final candidate in _candidates) candidate.topic,
        ],
      );
      if (!mounted) return;
      setState(() {
        _candidates = next;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '$error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AlertDialog(
      title: Text('选择 ${widget.day} 的话题'),
      content: SizedBox(
        width: 540,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '每次生成 3 个不同类别的候选，已避开最近话题；选一个保存，不满意可以换一批。',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              for (final candidate in _candidates)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _busy
                          ? null
                          : () => Navigator.of(context).pop(candidate),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (candidate.category.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  candidate.category,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 6),
                            Text(
                              candidate.topic,
                              style: theme.textTheme.titleSmall?.copyWith(
                                height: 1.35,
                              ),
                            ),
                            if (candidate.topicZh.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                candidate.topicZh,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: scheme.error, fontSize: 12),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : _refresh,
          icon: _busy
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh, size: 17),
          label: Text(_busy ? '生成中…' : '换一批'),
        ),
      ],
    );
  }
}

class _TopicGroup extends StatelessWidget {
  const _TopicGroup({
    required this.label,
    required this.day,
    required this.topic,
    required this.topicZh,
    required this.busy,
    required this.onEdit,
    required this.onGenerate,
    required this.onDelete,
  });

  final String label;
  final String day;
  final String? topic;
  final String topicZh;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onGenerate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasTopic = topic != null && topic!.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label（$day）',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: hasTopic
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                          ),
                        ),
                        if (topicZh.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            topicZh.trim(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    )
                  : Text('还没有话题', style: theme.textTheme.bodySmall),
            ),
            IconButton(
              tooltip: hasTopic ? '编辑话题' : '手动写话题',
              visualDensity: VisualDensity.compact,
              onPressed: busy ? null : onEdit,
              icon: const Icon(Icons.edit_outlined, size: 19),
            ),
            IconButton(
              tooltip: hasTopic ? '重新生成' : '生成话题',
              visualDensity: VisualDensity.compact,
              onPressed: busy ? null : onGenerate,
              icon: busy
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome, size: 19),
            ),
            if (hasTopic)
              IconButton(
                tooltip: '删除话题',
                visualDensity: VisualDensity.compact,
                onPressed: busy ? null : onDelete,
                icon: Icon(
                  Icons.delete_outline,
                  size: 19,
                  color: theme.colorScheme.error,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PostGroup extends StatelessWidget {
  const _PostGroup({
    required this.label,
    required this.day,
    required this.posts,
    required this.busy,
    required this.onDelete,
    required this.onRegenerate,
  });

  final String label;
  final String day;
  final List<ExternalPost> posts;
  final bool busy;
  final Future<void> Function(ExternalPost post) onDelete;
  final Future<void> Function(ExternalPost post) onRegenerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label（$day）· ${posts.length} 篇',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 6),
        if (posts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              label == '今天' ? '今天还没有外刊。' : '明天还没有准备。',
              style: theme.textTheme.bodySmall,
            ),
          )
        else
          for (final post in posts) ...[
            Divider(height: 1, color: theme.dividerColor),
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                post.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${post.tagLabel} · ${post.wordCount} 词',
                style: theme.textTheme.bodySmall,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: '重新生成',
                    onPressed: busy
                        ? null
                        : () => unawaited(onRegenerate(post)),
                    icon: const Icon(Icons.refresh, size: 20),
                  ),
                  IconButton(
                    tooltip: '删除',
                    onPressed: busy
                        ? null
                        : () => unawaited(onDelete(post)),
                    icon: Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ),
            ),
          ],
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }
}
