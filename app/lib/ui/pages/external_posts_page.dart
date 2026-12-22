import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/daily_post_repository.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'external_reader_page.dart';

/// 每日外刊：按报纸的版式排，头条 + 新闻栏 + 故事 + 往期。
class ExternalPostsPage extends StatefulWidget {
  const ExternalPostsPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<ExternalPostsPage> createState() => _ExternalPostsPageState();
}

class _ExternalPostsPageState extends State<ExternalPostsPage> {
  static const _ownerEmail = '1974103524@qq.com';

  var _refreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh(silent: true));
  }

  Future<void> _refresh({bool silent = false}) async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      final count = await widget.controller.refreshExternalPosts();
      if (!mounted || silent) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(count == 0 ? '云端还没有外刊' : '已更新 $count 篇')),
      );
    } catch (error) {
      if (!mounted || silent) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('拉取失败：$error')));
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _publish() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('发布外刊'),
        content: const Text(
          '「准备明天」会按明天的日期生成并上传，你自己可以先在外刊页看到，其他账号第二天才看到。\n'
          '发布由云端生成并上传，每完成一篇会立刻出现；可能需要几分钟，期间可以先做别的。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('tomorrow'),
            child: const Text('准备明天'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop('today'),
            child: const Text('发布今天'),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    final tomorrow = choice == 'tomorrow';
    try {
      await widget.controller.publishExternalPosts(tomorrow: tomorrow);
      if (!mounted) return;
      final done = widget.controller.externalProgressDone;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            done <= 0
                ? (tomorrow ? '明天已经准备好了' : '今天的外刊已经齐了')
                : (tomorrow ? '已准备明天 $done 篇' : '外刊已生成 $done 篇'),
          ),
          duration: const Duration(seconds: 4),
          showCloseIcon: true,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('这次没生成成功：$error'),
          duration: const Duration(seconds: 5),
          showCloseIcon: true,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _showPostMenu(ExternalPost post) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
              child: Text(
                post.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.article_outlined),
              title: const Text('查看'),
              onTap: () => Navigator.of(context).pop('view'),
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('重新生成'),
              subtitle: const Text('换一条不同题材的素材，替换这一篇'),
              onTap: () => Navigator.of(context).pop('regen'),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                '删除',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () => Navigator.of(context).pop('delete'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'view') {
      _open(post);
      return;
    }
    if (action == 'delete') {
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已删除')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('没删掉：$error')));
      }
      return;
    }
    if (action == 'regen') {
      try {
        await widget.controller.regenerateExternalPost(post);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已替换成新的一篇')),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('这次没换成：$error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final now = DateTime.now();
        String two(int v) => v.toString().padLeft(2, '0');
        final today = '${now.year}-${two(now.month)}-${two(now.day)}';
        final nextDay = DateTime(now.year, now.month, now.day + 1);
        final tomorrow =
            '${nextDay.year}-${two(nextDay.month)}-${two(nextDay.day)}';
        final isOwner =
            widget.controller.accountEmail == _ownerEmail &&
            widget.controller.signedIn;
        final lastVisible = isOwner ? tomorrow : today;
        final posts = widget.controller.externalPosts
            .where((post) => post.day.compareTo(lastVisible) <= 0)
            .toList();
        final grouped = <String, List<ExternalPost>>{};
        for (final post in posts) {
          grouped.putIfAbsent(post.day, () => []).add(post);
        }
        final days = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

        return RefreshIndicator(
          onRefresh: () => _refresh(),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Masthead(
                        refreshing: _refreshing,
                        onRefresh: _refresh,
                        isOwner: isOwner,
                        generating: widget.controller.externalGenerating,
                        onPublish: _publish,
                      ),
                      if (widget.controller.externalGenerating)
                        _GeneratingBanner(
                          done: widget.controller.externalProgressDone,
                          total: widget.controller.externalProgressTotal,
                        ),
                      if (posts.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            '今天的报纸还没印出来。\n发布者生成后，这里会按报纸的版式排好。',
                            textAlign: TextAlign.center,
                          ),
                        )
                      else
                        for (var index = 0; index < days.length; index++)
                          _DaySection(
                            day: days[index],
                            posts: grouped[days[index]]!,
                            isToday: days[index] == today,
                            isTomorrow: days[index] == tomorrow,
                            onOpen: _open,
                            onLongPress: isOwner ? _showPostMenu : null,
                          ),
                      const SizedBox(height: 12),
                      Text(
                        '内容为 AI 改写 · 外刊风格，仅用于阅读练习。',
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _open(ExternalPost post) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (context) =>
                ExternalReaderPage(post: post, controller: widget.controller),
          ),
        )
        .then((_) => widget.controller.markExternalRead(post.id));
  }
}

class _Masthead extends StatelessWidget {
  const _Masthead({
    required this.refreshing,
    required this.onRefresh,
    required this.isOwner,
    required this.generating,
    required this.onPublish,
  });

  final bool refreshing;
  final Future<void> Function() onRefresh;
  final bool isOwner;
  final bool generating;
  final Future<void> Function() onPublish;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const weekdays = ['一', '二', '三', '四', '五', '六', '日'];
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          children: [
            Text(
              '${now.month}月${now.day}日 · 周${weekdays[now.weekday - 1]}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Spacer(),
            IconButton(
              tooltip: '刷新',
              onPressed: refreshing ? null : onRefresh,
              icon: refreshing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh, size: 20),
            ),
            if (isOwner)
              IconButton(
                tooltip: '发布外刊（今天 / 明天）',
                onPressed: generating ? null : onPublish,
                icon: const Icon(Icons.cloud_upload_outlined, size: 20),
              ),
          ],
        ),
        Text(
          'DAILY READER',
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 3.2,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '温故外刊',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            letterSpacing: 6,
            color: scheme.onSurface,
            fontFamilyFallback: const ['Georgia', 'Times New Roman', 'serif'],
          ),
        ),
        const SizedBox(height: 8),
        const Divider(height: 1, thickness: 1.2),
        const SizedBox(height: 3),
        const Divider(height: 1, thickness: 0.4),
      ],
    );
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({
    required this.day,
    required this.posts,
    required this.isToday,
    required this.isTomorrow,
    required this.onOpen,
    this.onLongPress,
  });

  final String day;
  final List<ExternalPost> posts;
  final bool isToday;
  final bool isTomorrow;
  final void Function(ExternalPost) onOpen;
  final void Function(ExternalPost)? onLongPress;

  @override
  Widget build(BuildContext context) {
    final sorted = [...posts]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final lead = sorted.isEmpty ? null : sorted.first;
    final rest = sorted.skip(1).toList();
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 22),
        Row(
          children: [
            Text(
              isToday ? '今天' : isTomorrow ? '明天' : day,
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 2,
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 1,
                color: Theme.of(context).dividerColor,
              ),
            ),
          ],
        ),
        if (lead != null)
          _LeadStory(
            post: lead,
            onOpen: () => onOpen(lead),
            onLongPress: onLongPress == null ? null : () => onLongPress!(lead),
          ),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (final post in rest) ...[
            Divider(height: 1, color: Theme.of(context).dividerColor),
            _StoryRow(
              post: post,
              onOpen: () => onOpen(post),
              onLongPress: onLongPress == null
                  ? null
                  : () => onLongPress!(post),
            ),
          ],
        ],
        const SizedBox(height: 6),
      ],
    );
  }
}

String _sourceName(String source) {
  final parts = source.split(' · ');
  if (parts.isEmpty) return source;
  return parts.first.trim();
}

TextStyle _serifHeadline(BuildContext context, double size) => TextStyle(
  fontSize: size,
  fontWeight: FontWeight.w700,
  height: 1.3,
  fontFamilyFallback: const ['Georgia', 'Times New Roman', 'serif'],
  color: Theme.of(context).colorScheme.onSurface,
);

class _LeadStory extends StatelessWidget {
  const _LeadStory({
    required this.post,
    required this.onOpen,
    this.onLongPress,
  });

  final ExternalPost post;
  final VoidCallback onOpen;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onOpen,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Kicker(
                  text: post.tagLabel,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  '头条 · ${post.wordCount} 词'
                  '${post.source.trim().isEmpty ? '' : ' · ${_sourceName(post.source)}'}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (post.isRead) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.check_circle, size: 14, color: scheme.primary),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(post.title, style: _serifHeadline(context, 26)),
            if (post.summary.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                post.summary,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: scheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              '阅读全文 →',
              style: TextStyle(
                fontSize: 12,
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryRow extends StatelessWidget {
  const _StoryRow({
    required this.post,
    required this.onOpen,
    this.onLongPress,
  });

  final ExternalPost post;
  final VoidCallback onOpen;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onOpen,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Kicker(
                  text: post.tagLabel,
                  color: post.isNews
                      ? scheme.primary
                      : context.appColors.accent,
                ),
                const SizedBox(width: 8),
                Text(
                  '${post.wordCount} 词'
                  '${post.source.trim().isEmpty ? '' : ' · ${_sourceName(post.source)}'}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                if (post.isRead)
                  Icon(Icons.check_circle, size: 14, color: scheme.primary),
              ],
            ),
            const SizedBox(height: 6),
            Text(post.title, style: _serifHeadline(context, 18)),
            if (post.summary.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                post.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(height: 1.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Kicker extends StatelessWidget {
  const _Kicker({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 10,
        letterSpacing: 2,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}

/// 生成外刊时顶部的小横幅，不占满窗口，可以边看边等。
class _GeneratingBanner extends StatelessWidget {
  const _GeneratingBanner({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final current = total <= 0 ? 0 : (done >= total ? total : done + 1);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2, color: primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              total > 0
                  ? '正在生成 $current/$total · 已发布 $done 篇，可以先看别的'
                  : '正在抓取素材…',
              style: TextStyle(fontSize: 12.5, color: primary),
            ),
          ),
        ],
      ),
    );
  }
}
