import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/forum_models.dart';
import '../theme/app_spacing.dart';
import 'forum_page.dart';

/// 回声 App 内消息：点赞、评论和回复提醒。
class ForumNotificationsPage extends StatefulWidget {
  const ForumNotificationsPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<ForumNotificationsPage> createState() => _ForumNotificationsPageState();
}

class _ForumNotificationsPageState extends State<ForumNotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.loadForumNotifications();
    });
  }

  String _formatTime(DateTime value) {
    final local = value.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  Future<void> _open(ForumNotification item) async {
    final controller = widget.controller;
    try {
      await controller.markForumNotificationRead(item);
    } catch (_) {
      // 标记已读失败不影响打开帖子。
    }
    if (!mounted || item.postId.isEmpty) return;
    final post = await controller.loadForumPostById(item.postId);
    if (!mounted) return;
    if (post == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('原帖已删除或清理。')));
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ForumPostDetailPage(controller: controller, post: post),
      ),
    );
    if (!mounted) return;
    await controller.loadForumNotifications(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('消息'),
        actions: [
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => TextButton(
              onPressed: controller.forumUnreadCount > 0
                  ? () async {
                      try {
                        await controller.markAllForumNotificationsRead();
                      } catch (error) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('操作失败：$error')),
                        );
                      }
                    }
                  : null,
              child: const Text('全部已读'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final items = controller.forumNotifications;
              if (controller.forumNotificationsLoading && items.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (items.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 72),
                      child: Text(
                        '还没有消息。\n别人赞了你的帖子、评论或回复你时，会显示在这里。',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                );
              }
              return RefreshIndicator(
                onRefresh: () => controller.loadForumNotifications(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final scheme = theme.colorScheme;
                    final icon = switch (item.type) {
                      'post_like' || 'comment_like' => Icons.favorite,
                      'comment_reply' => Icons.reply,
                      _ => Icons.chat_bubble_outline,
                    };
                    final color = item.type == 'post_like' ||
                            item.type == 'comment_like'
                        ? scheme.error
                        : scheme.primary;
                    return Card(
                      margin: EdgeInsets.zero,
                      color: item.isRead
                          ? null
                          : scheme.primary.withValues(alpha: 0.06),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _open(item),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(icon, color: color, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${item.actorNickname} ${item.actionText}',
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        if (!item.isRead)
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: scheme.error,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                      ],
                                    ),
                                    if (item.excerpt.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        item.excerpt,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(height: 1.4),
                                      ),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatTime(item.createdAt),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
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
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
