import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/daily_post_repository.dart';
import '../../services/app_config.dart';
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
  var _loaded = false;
  var _saving = false;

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
  }

  @override
  void dispose() {
    _news.dispose();
    _features.dispose();
    _dailyBase.dispose();
    _activeBonus.dispose();
    _globalCap.dispose();
    _feedbackBonus.dispose();
    super.dispose();
  }

  int _read(TextEditingController controller, int fallback) {
    return int.tryParse(controller.text.trim()) ?? fallback;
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
    );
    setState(() => _saving = true);
    try {
      await widget.controller.saveAppConfig(config);
      if (!mounted) return;
      _fill(config);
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
                          Text('外刊每日数量', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '下一次发布开始生效。新闻默认 1 篇 BBC Home 头条 + 1 篇国内 + 其余其他题材；栏目来自 Wikipedia。',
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
                            '长按外刊页的文章也能删除或重新生成；重新生成会换一条不同题材的素材，顶替原位置。',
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
                          const SizedBox(height: 12),
                          _PostGroup(
                            label: '明天',
                            day: tomorrow,
                            posts: tomorrowPosts,
                            busy: generating,
                            onDelete: _deletePost,
                            onRegenerate: _regeneratePost,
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
                          Text('免费积分参数', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '改完当天立即生效：已发放的额度按新值调整，已用的不追回；如果新值低于已用，余额显示 0；活跃奖励和全局上限按新值发放/扣分。',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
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
                            controller: _globalCap,
                            label: '全局每日上限（0–5000）',
                          ),
                          const SizedBox(height: 10),
                          _NumberField(
                            controller: _feedbackBonus,
                            label: '反馈奖励积分（0–100，每天最多 1 次）',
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
