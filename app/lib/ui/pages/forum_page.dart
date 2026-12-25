import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/favorites_repository.dart';
import '../../services/forum_comment_sort.dart';
import '../../services/forum_draft_store.dart';
import '../../services/forum_models.dart';
import '../theme/app_spacing.dart';
import '../widgets/forum_image_grid.dart';
import '../widgets/lookupable_text.dart';
import '../widgets/word_lookup_sheet.dart';
import 'favorite_reader_page.dart';
import 'forum_editor_page.dart';
import 'forum_notifications_page.dart';

String _formatTime(DateTime value) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(value.month)}-${two(value.day)} '
      '${two(value.hour)}:${two(value.minute)}';
}

void _loginHint(BuildContext context, String action) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('登录后才能$action（设置 → 同步与账号）。')),
  );
}

enum _ForumFilter { latest, featured, favorites, my }

/// 回声 · Echo 论坛列表页。
class ForumPage extends StatefulWidget {
  const ForumPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  _ForumFilter _filter = _ForumFilter.latest;
  var _loading = true;
  String? _error;
  List<ForumPost> _posts = const [];
  List<MyForumComment> _myComments = const [];
  var _showMyComments = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    if (widget.controller.signedIn) {
      await widget.controller.loadForumNickname();
      unawaited(widget.controller.loadForumNotifications(silent: true));
    }
    unawaited(widget.controller.loadForumDailyTopic());
    await _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    if (widget.controller.signedIn) {
      unawaited(widget.controller.loadForumNotifications(silent: true));
    }
    if (_filter == _ForumFilter.favorites) {
      if (mounted) {
        setState(() {
          _posts = const [];
          _loading = false;
        });
      }
      return;
    }
    if (_filter == _ForumFilter.my) {
      try {
        final results = await Future.wait<Object>([
          widget.controller.loadMyForumPosts(),
          widget.controller.loadMyForumComments(),
        ]);
        if (!mounted) return;
        setState(() {
          _posts = results[0] as List<ForumPost>;
          _myComments = results[1] as List<MyForumComment>;
          _loading = false;
        });
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = '$error';
        });
      }
      return;
    }
    try {
      final posts = await widget.controller.loadForumPosts(
        featuredOnly: _filter == _ForumFilter.featured,
      );
      if (!mounted) return;
      setState(() {
        _posts = posts;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$error';
      });
    }
  }

  void _selectFilter(_ForumFilter filter) {
    if (filter == _filter) return;
    if ((filter == _ForumFilter.favorites || filter == _ForumFilter.my) &&
        !widget.controller.signedIn) {
      _loginHint(
        context,
        filter == _ForumFilter.favorites ? '查看收藏的帖子' : '查看我的帖子和评论',
      );
      return;
    }
    setState(() {
      _filter = filter;
      if (filter == _ForumFilter.my) _showMyComments = false;
    });
    if (filter == _ForumFilter.favorites) {
      setState(() {
        _posts = const [];
        _loading = false;
        _error = null;
      });
    } else {
      _load();
    }
  }

  Future<void> _openNotifications() async {
    if (!widget.controller.signedIn) {
      _loginHint(context, '查看消息');
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ForumNotificationsPage(controller: widget.controller),
      ),
    );
    if (!mounted) return;
    await widget.controller.loadForumNotifications(silent: true);
  }

  Future<void> _openPostById(String postId) async {
    try {
      final post = await widget.controller.loadForumPostById(postId);
      if (!mounted) return;
      if (post == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('原帖已删除或清理。')));
        return;
      }
      _openPost(post);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('打开帖子失败：$error')));
    }
  }

  Future<void> _deleteMyPost(ForumPost post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除帖子'),
        content: const Text('帖子及其评论会从论坛删除；之前保存的收藏快照仍会保留。'),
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
      await widget.controller.deleteForumPost(post.id, images: post.images);
      if (!mounted) return;
      setState(() {
        _posts = _posts.where((item) => item.id != post.id).toList();
        _myComments = _myComments
            .where((item) => item.comment.postId != post.id)
            .toList();
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('帖子已删除')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败：$error')));
    }
  }

  Future<void> _deleteMyComment(MyForumComment item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除这条评论'),
        content: const Text('删除后无法恢复；回复这条评论的内容仍会保留。'),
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
      await widget.controller.deleteForumComment(item.comment.id);
      if (!mounted) return;
      setState(() {
        _myComments = _myComments
            .where((current) => current.comment.id != item.comment.id)
            .toList();
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('评论已删除')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败：$error')));
    }
  }

  Future<void> _compose({bool withTopic = false}) async {
    final controller = widget.controller;
    if (!controller.signedIn) {
      _loginHint(context, '发帖');
      return;
    }
    final nickname = await controller.loadForumNickname();
    if (!mounted) return;
    if (nickname == null || nickname.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('读取昵称失败，请检查网络后再试。')));
      return;
    }
    final created = await Navigator.of(context).push<ForumPost>(
      MaterialPageRoute<ForumPost>(
        builder: (_) => ForumPostEditorPage(
          controller: controller,
          initialIncludeTopic: withTopic,
        ),
      ),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已发布，并自动保存到「收藏 → 文章」')),
      );
      _openPost(created);
    }
  }

  void _openPost(ForumPost post) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (context) => ForumPostDetailPage(
              controller: widget.controller,
              post: post,
            ),
          ),
        )
        .then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                12,
                AppSpacing.page,
                4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppController.forumName,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      if (!controller.signedIn)
                        TextButton(
                          onPressed: () => _loginHint(context, '参与讨论'),
                          child: const Text('登录后参与'),
                        ),
                      IconButton(
                        tooltip: '消息',
                        visualDensity: VisualDensity.compact,
                        onPressed: _openNotifications,
                        icon: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(Icons.notifications_none, size: 22),
                            if (controller.forumUnreadCount > 0)
                              Positioned(
                                right: -6,
                                top: -4,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.error,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    controller.forumUnreadCount > 99
                                        ? '99+'
                                        : '${controller.forumUnreadCount}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      height: 1,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _compose(),
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('发帖'),
                      ),
                    ],
                  ),
                  Text(
                    '用英语聊聊吧。每月 1 日清零；精华帖和你的收藏会一直保留。',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (!controller.signedIn) ...[
                    const SizedBox(height: 6),
                    Text(
                      '游客可以浏览帖子和已缓存译文；登录后可发帖、评论、点赞和收藏。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('最新'),
                        selected: _filter == _ForumFilter.latest,
                        onSelected: (_) =>
                            _selectFilter(_ForumFilter.latest),
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: const Text('精华'),
                        selected: _filter == _ForumFilter.featured,
                        onSelected: (_) =>
                            _selectFilter(_ForumFilter.featured),
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: const Text('收藏'),
                        selected: _filter == _ForumFilter.favorites,
                        onSelected: (_) =>
                            _selectFilter(_ForumFilter.favorites),
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: const Text('我的'),
                        selected: _filter == _ForumFilter.my,
                        onSelected: (_) => _selectFilter(_ForumFilter.my),
                      ),
                      const Spacer(),
                      Text(
                        _filter == _ForumFilter.favorites
                            ? '我的收藏'
                            : _filter == _ForumFilter.my
                            ? (_showMyComments ? '我的评论' : '我的帖子')
                            : _filter == _ForumFilter.featured
                            ? '永久保留'
                            : controller.forumCurrentMonth,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: _filter == _ForumFilter.favorites
                    ? _buildFavoritePosts(controller, theme)
                    : _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Text(
                                  '读取论坛失败：$_error',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton(
                                  onPressed: _load,
                                  child: const Text('重试'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : _filter == _ForumFilter.my
                    ? _buildMyView(controller, theme)
                    : ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          8,
                          AppSpacing.page,
                          AppSpacing.page,
                        ),
                        children: [
                          if (_filter == _ForumFilter.latest) ...[
                            _DailyTopicCard(
                              topic: controller.forumTopicForToday,
                              topicZh: controller.forumTopicZhForToday,
                              onCompose: () => _compose(withTopic: true),
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (_posts.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 48),
                              child: Text(
                                _filter == _ForumFilter.featured
                                    ? '还没有精华帖。'
                                    : '这个月还没有人发帖，来写第一条吧。',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                            )
                          else
                            for (var index = 0; index < _posts.length; index++) ...[
                              if (index > 0) const SizedBox(height: 10),
                              _ForumPostCard(
                                post: _posts[index],
                                controller: controller,
                                onTap: () => _openPost(_posts[index]),
                              ),
                            ],
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMyView(AppController controller, ThemeData theme) {
    final scheme = theme.colorScheme;
    final children = <Widget>[
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: false, label: Text('我的帖子 ${_posts.length}')),
          ButtonSegment(
            value: true,
            label: Text('我的评论 ${_myComments.length}'),
          ),
        ],
        selected: {_showMyComments},
        onSelectionChanged: (selection) =>
            setState(() => _showMyComments = selection.first),
      ),
      const SizedBox(height: 12),
    ];
    if (!_showMyComments) {
      if (_posts.isEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Text(
              '还没有发过帖子。去「最新」里写一帖吧。',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        );
      } else {
        for (var index = 0; index < _posts.length; index++) {
          if (index > 0) children.add(const SizedBox(height: 10));
          final post = _posts[index];
          children.add(
            _ForumPostCard(
              post: post,
              controller: controller,
              onTap: () => _openPost(post),
              onDelete: () => _deleteMyPost(post),
            ),
          );
        }
      }
    } else if (_myComments.isEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Text(
            '还没有发过评论。',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    } else {
      for (var index = 0; index < _myComments.length; index++) {
        if (index > 0) children.add(const SizedBox(height: 8));
        final item = _myComments[index];
        children.add(
          _MyCommentCard(
            item: item,
            accent: scheme.primary,
            onTap: () => _openPostById(item.comment.postId),
            onDelete: () => _deleteMyComment(item),
          ),
        );
      }
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        8,
        AppSpacing.page,
        AppSpacing.page,
      ),
      children: children,
    );
  }

  Widget _buildFavoritePosts(AppController controller, ThemeData theme) {
    final items = controller.favorites
        .where(
          (item) =>
              item.kind == FavoriteKind.article &&
              (item.extra['source'] ?? '').toString() == 'forum',
        )
        .toList();
    if (items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: Text(
              '还没有收藏帖子。去「最新」或「精华」里点开帖子收藏吧。',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      );
    }
    final scheme = theme.colorScheme;
    final marker = '\n\n${AppController.forumFeedbackHeader}\n';
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        8,
        AppSpacing.page,
        AppSpacing.page,
      ),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = items[index];
        final body = item.content.contains(marker)
            ? item.content.substring(0, item.content.indexOf(marker))
            : item.content;
        return Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FavoriteReaderPage(
                  controller: controller,
                  item: item,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.card),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.bookmark,
                        size: 17,
                        color: scheme.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.subtitle.isNotEmpty ? item.subtitle : '回声帖子'} · 收藏快照',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '点击查看全文',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primary,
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

class _DailyTopicCard extends StatelessWidget {
  const _DailyTopicCard({
    required this.topic,
    required this.topicZh,
    required this.onCompose,
  });

  final String topic;
  final String topicZh;
  final VoidCallback onCompose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, size: 19, color: scheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '今日话题 · Today\'s topic',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                SelectableText(
                  topic.isEmpty ? '今日话题生成中…' : topic,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                ),
                if (topic.isNotEmpty && topicZh.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  SelectableText(
                    topicZh,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onCompose,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('写一帖'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ForumPostCard extends StatelessWidget {
  const _ForumPostCard({
    required this.post,
    required this.controller,
    required this.onTap,
    this.onDelete,
  });

  final ForumPost post;
  final AppController controller;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final favorited = controller.isFavorite(
      FavoriteKind.article,
      'forum:${post.id}',
    );
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      post.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (post.featured)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '精华',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (onDelete != null)
                    IconButton(
                      tooltip: '删除帖子',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      onPressed: onDelete,
                      icon: Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: scheme.error,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${post.nickname} · ${_formatTime(post.createdAt)}'
                '${post.edited ? ' · 已编辑' : ''}',
                style: theme.textTheme.bodySmall,
              ),
              if (post.topic.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  '今日话题 · ${post.topic}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                  ),
                ),
                if (post.topicTranslation.isNotEmpty)
                  Text(
                    post.topicTranslation,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              Text(
                post.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    post.likedByMe
                        ? Icons.favorite
                        : Icons.favorite_border,
                    size: 16,
                    color: post.likedByMe
                        ? scheme.error
                        : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text('${post.likeCount}', style: theme.textTheme.bodySmall),
                  const SizedBox(width: 14),
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${post.commentCount}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (post.images.isNotEmpty) ...[
                    const SizedBox(width: 14),
                    Icon(
                      Icons.photo_outlined,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${post.images.length}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const Spacer(),
                  Icon(
                    favorited ? Icons.bookmark : Icons.bookmark_border,
                    size: 16,
                    color: favorited
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                  if (post.translation.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    Text('有译文', style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MyCommentCard extends StatelessWidget {
  const _MyCommentCard({
    required this.item,
    required this.accent,
    required this.onTap,
    required this.onDelete,
  });

  final MyForumComment item;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final comment = item.comment;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '评论于：${item.postTitle}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '删除评论',
                    visualDensity: VisualDensity.compact,
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: scheme.error,
                    ),
                  ),
                ],
              ),
              if (comment.replyToNickname.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  '回复 @${comment.replyToNickname}'
                  '${comment.replyToId.isEmpty ? '（原评论已删除）' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(color: accent),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                comment.body,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 4),
              Text(
                '${comment.nickname} · ${_formatTime(comment.createdAt)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 帖子详情页：正文、点赞、收藏、AI 翻译、评论。
class ForumPostDetailPage extends StatefulWidget {
  const ForumPostDetailPage({
    super.key,
    required this.controller,
    required this.post,
  });

  final AppController controller;
  final ForumPost post;

  @override
  State<ForumPostDetailPage> createState() => _ForumPostDetailPageState();
}

class _ForumPostDetailPageState extends State<ForumPostDetailPage> {
  final _commentInput = TextEditingController();
  final _commentFocus = FocusNode();
  late ForumPost _post;
  List<ForumComment> _comments = const [];
  ForumComment? _replyTarget;
  var _loadingComments = true;
  var _liking = false;
  var _favoriting = false;
  var _translatingPost = false;
  var _sendingComment = false;
  var _showPostTranslation = true;
  final Set<String> _translatingComments = <String>{};
  String? _myFeedback;
  var _loadingFeedback = false;
  var _requestingFeedback = false;
  var _requestingRevision = false;
  var _feedbackExpanded = true;
  var _refreshingSnapshot = false;
  final Set<String> _likingComments = <String>{};
  ForumCommentOrder _commentOrder = ForumCommentOrder.oldestFirst;

  List<ForumComment> get _sortedComments =>
      sortForumComments(_comments, _commentOrder);

  Future<void> _lookupWord(String word) async {
    await showWordLookupSheet(
      context: context,
      controller: widget.controller,
      word: word,
      sourceTitle: _post.title,
    );
  }

  bool get _isOwner =>
      widget.controller.signedIn &&
      widget.controller.accountEmail == AppController.ownerEmail;

  bool get _isOwnPost =>
      widget.controller.signedIn &&
      _post.userId == widget.controller.accountUserId;

  @override
  void initState() {
    super.initState();
    _post = widget.post;
    _showPostTranslation = _post.translation.isNotEmpty;
    _loadComments();
    _loadCommentOrder();
    if (_isOwnPost) _loadMyFeedback();
  }

  Future<void> _loadCommentOrder() async {
    final order = await ForumCommentSortStore.load();
    if (!mounted) return;
    setState(() => _commentOrder = order);
  }

  Future<void> _toggleCommentOrder() async {
    final next = _commentOrder == ForumCommentOrder.oldestFirst
        ? ForumCommentOrder.newestFirst
        : ForumCommentOrder.oldestFirst;
    setState(() => _commentOrder = next);
    await ForumCommentSortStore.save(next);
  }

  Future<void> _loadMyFeedback() async {
    setState(() => _loadingFeedback = true);
    final feedback = await widget.controller.loadMyForumFeedback(_post.id);
    if (!mounted) return;
    setState(() {
      _myFeedback = feedback;
      _loadingFeedback = false;
    });
  }

  Future<void> _requestFeedback() async {
    if (_requestingFeedback) return;
    setState(() => _requestingFeedback = true);
    try {
      final feedback = await widget.controller.requestForumFeedback(_post);
      if (!mounted) return;
      setState(() => _myFeedback = feedback);
      await widget.controller.saveForumFavoriteSnapshot(
        post: _post,
        feedback: feedback,
        comments: _comments,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI 写作建议已生成，仅你自己可见，并已保存到收藏文章')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('生成失败：$error')));
    } finally {
      if (mounted) setState(() => _requestingFeedback = false);
    }
  }

  @override
  void dispose() {
    _commentInput.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() => _loadingComments = true);
    try {
      final comments = await widget.controller.loadForumComments(_post.id);
      if (!mounted) return;
      setState(() {
        _comments = comments;
        _loadingComments = false;
        _post = _post.copyWith(commentCount: comments.length);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadingComments = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('读取评论失败：$error')));
    }
  }

  Future<void> _toggleLike() async {
    if (!widget.controller.signedIn) {
      _loginHint(context, '点赞');
      return;
    }
    if (_liking) return;
    setState(() => _liking = true);
    try {
      final result = await widget.controller.toggleForumLike(_post.id);
      if (!mounted) return;
      setState(() {
        _post = _post.copyWith(
          likeCount: result.count,
          likedByMe: result.liked,
        );
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('点赞失败：$error')));
    } finally {
      if (mounted) setState(() => _liking = false);
    }
  }

  Future<void> _toggleFavorite() async {
    if (!widget.controller.signedIn) {
      _loginHint(context, '收藏');
      return;
    }
    if (_favoriting) return;
    setState(() => _favoriting = true);
    try {
      final added = await widget.controller.toggleFavorite(
        widget.controller.forumFavoriteDraft(
          _post,
          feedback: _myFeedback ?? '',
          comments: _comments,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added ? '已收藏到「收藏 → 文章」，会一直保存' : '已取消收藏',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('收藏失败：$error')));
    } finally {
      if (mounted) setState(() => _favoriting = false);
    }
  }

  Future<void> _translatePost() async {
    if (!widget.controller.signedIn) {
      _loginHint(context, '使用 AI 翻译');
      return;
    }
    if (_translatingPost) return;
    if (_post.translation.isNotEmpty) {
      setState(() => _showPostTranslation = !_showPostTranslation);
      return;
    }
    setState(() => _translatingPost = true);
    try {
      final translated = await widget.controller.translateForumContent(
        isPost: true,
        id: _post.id,
        content: _post.body,
      );
      if (!mounted) return;
      setState(() {
        _post = _post.copyWith(translation: translated);
        _showPostTranslation = true;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('翻译失败：$error')));
    } finally {
      if (mounted) setState(() => _translatingPost = false);
    }
  }

  Future<void> _openEdit() => _openEditor();

  Future<void> _openEditor({String? initialTitle, String? initialBody}) async {
    final feedback = _myFeedback;
    final updated = await Navigator.of(context).push<ForumPost>(
      MaterialPageRoute<ForumPost>(
        builder: (_) => ForumPostEditorPage(
          controller: widget.controller,
          post: _post,
          initialFeedback: feedback,
          initialTitle: initialTitle,
          initialBody: initialBody,
        ),
      ),
    );
    if (updated == null || !mounted) return;
    setState(() {
      _post = updated;
      _myFeedback = null;
      _showPostTranslation = false;
    });
    await widget.controller.saveForumFavoriteSnapshot(
      post: updated,
      comments: _comments,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已保存；旧译文和 AI 写作建议已清空，可以重新生成')),
    );
  }

  Future<void> _favoriteWritingSuggestion(String line) async {
    try {
      final added = await widget.controller.toggleFavorite(
        FavoriteDraft(
          kind: FavoriteKind.sentence,
          refId: 'forum-suggestion:${_post.id}:${line.hashCode}',
          title: line,
          subtitle: '回声 · AI 写作建议',
          content: line,
          extra: {'source': 'forum_suggestion', 'postId': _post.id},
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added ? '已收藏到「收藏 → 句子」' : '已取消收藏',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('收藏失败：$error')));
    }
  }

  Future<void> _generateRevision() async {
    if (!widget.controller.signedIn) {
      _loginHint(context, '生成 AI 修改稿');
      return;
    }
    if (_requestingRevision || _requestingFeedback) return;
    final uid = widget.controller.accountUserId ?? '';
    final existingRevision = await ForumDraftStore.loadRevision(
      uid: uid,
      postId: _post.id,
    );
    if (!mounted) return;
    if (existingRevision != null && !existingRevision.isEmpty) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('已有未保存的 AI 修改稿'),
          content: const Text(
            '重新生成会替换上一份 AI 修改稿；原帖和普通编辑草稿不会受影响。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('继续生成'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _requestingRevision = true);
    try {
      final revision = await widget.controller.requestForumRevision(_post);
      if (!mounted) return;
      setState(() => _requestingRevision = false);
      await _openEditor(initialTitle: revision.title, initialBody: revision.body);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('生成修改稿失败：$error')));
    } finally {
      if (mounted && _requestingRevision) {
        setState(() => _requestingRevision = false);
      }
    }
  }

  Future<void> _refreshFavoriteSnapshot() async {
    if (_refreshingSnapshot) return;
    setState(() => _refreshingSnapshot = true);
    try {
      await widget.controller.saveForumFavoriteSnapshot(
        post: _post,
        feedback: _myFeedback ?? '',
        comments: _comments,
        onlyIfFavorited: false,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已刷新收藏快照')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('刷新收藏快照失败：$error')));
    } finally {
      if (mounted) setState(() => _refreshingSnapshot = false);
    }
  }

  Future<void> _toggleCommentLike(ForumComment comment) async {
    if (!widget.controller.signedIn) {
      _loginHint(context, '点赞');
      return;
    }
    if (_likingComments.contains(comment.id)) return;
    setState(() => _likingComments.add(comment.id));
    try {
      final result = await widget.controller.toggleForumCommentLike(comment.id);
      if (!mounted) return;
      setState(() {
        _comments = [
          for (final item in _comments)
            if (item.id == comment.id)
              item.copyWith(
                likeCount: result.count,
                likedByMe: result.liked,
              )
            else
              item,
        ];
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('点赞失败：$error')));
    } finally {
      if (mounted) setState(() => _likingComments.remove(comment.id));
    }
  }

  Future<void> _translateComment(ForumComment comment) async {
    if (!widget.controller.signedIn) {
      _loginHint(context, '使用 AI 翻译');
      return;
    }
    if (_translatingComments.contains(comment.id)) return;
    if (comment.translation.isNotEmpty) return;
    setState(() => _translatingComments.add(comment.id));
    try {
      final translated = await widget.controller.translateForumContent(
        isPost: false,
        id: comment.id,
        content: comment.body,
      );
      if (!mounted) return;
      setState(() {
        _comments = [
          for (final item in _comments)
            if (item.id == comment.id)
              item.copyWith(translation: translated)
            else
              item,
        ];
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('翻译失败：$error')));
    } finally {
      if (mounted) setState(() => _translatingComments.remove(comment.id));
    }
  }

  void _startReply(ForumComment comment) {
    if (!widget.controller.signedIn) {
      _loginHint(context, '回复评论');
      return;
    }
    setState(() => _replyTarget = comment);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _commentFocus.requestFocus();
    });
  }

  Future<void> _sendComment() async {
    if (!widget.controller.signedIn) {
      _loginHint(context, '评论');
      return;
    }
    final text = _commentInput.text.trim();
    if (text.isEmpty) return;
    if (_sendingComment) return;
    final replyTarget = _replyTarget;
    setState(() => _sendingComment = true);
    try {
      final comment = await widget.controller.addForumComment(
        postId: _post.id,
        body: text,
        replyToId: replyTarget?.id ?? '',
        replyToNickname: replyTarget?.nickname ?? '',
      );
      if (!mounted) return;
      _commentInput.clear();
      setState(() {
        _comments = [..._comments, comment];
        _replyTarget = null;
        _post = _post.copyWith(commentCount: _comments.length);
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('评论没发出去：$error')));
    } finally {
      if (mounted) setState(() => _sendingComment = false);
    }
  }

  Future<void> _deleteComment(ForumComment comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除这条评论'),
        content: const Text('删除后无法恢复。'),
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
      await widget.controller.deleteForumComment(comment.id);
      if (!mounted) return;
      setState(() {
        _comments = [
          for (final item in _comments)
            if (item.id != comment.id)
              item.replyToId == comment.id
                  ? item.copyWith(replyToId: '')
                  : item,
        ];
        if (_replyTarget?.id == comment.id) _replyTarget = null;
        _post = _post.copyWith(commentCount: _comments.length);
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败：$error')));
    }
  }

  Future<void> _toggleFeatured() async {
    try {
      await widget.controller.setForumPostFeatured(_post, !_post.featured);
      if (!mounted) return;
      setState(() {
        _post = _post.copyWith(
          featured: !_post.featured,
          featuredAt: _post.featured ? null : DateTime.now(),
          clearFeaturedAt: _post.featured,
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_post.featured ? '已设为精华，会一直保留' : '已取消精华')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('设置失败：$error')));
    }
  }

  Future<void> _deletePost() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除帖子'),
        content: const Text('帖子会从论坛删除；已保存到收藏的文章快照仍会保留。'),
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
      await widget.controller.deleteForumPost(_post.id, images: _post.images);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败：$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canManagePost = _isOwner || _post.userId == controller.accountUserId;
    return Scaffold(
      appBar: AppBar(
        title: const Text('帖子'),
        actions: [
          if (controller.isFavorite(
            FavoriteKind.article,
            'forum:${_post.id}',
          ))
            IconButton(
              tooltip: '刷新收藏快照',
              onPressed: _refreshingSnapshot
                  ? null
                  : _refreshFavoriteSnapshot,
              icon: _refreshingSnapshot
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync, size: 21),
            ),
          if (canManagePost)
            PopupMenuButton<String>(
              tooltip: '管理帖子',
              onSelected: (value) {
                if (value == 'edit') _openEdit();
                if (value == 'featured') _toggleFeatured();
                if (value == 'delete') _deletePost();
              },
              itemBuilder: (context) => [
                if (_isOwnPost)
                  const PopupMenuItem(value: 'edit', child: Text('编辑帖子')),
                if (_isOwner)
                  PopupMenuItem(
                    value: 'featured',
                    child: Text(_post.featured ? '取消精华' : '设为精华'),
                  ),
                if (canManagePost)
                  const PopupMenuItem(value: 'delete', child: Text('删除帖子')),
              ],
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final favorited = controller.isFavorite(
                FavoriteKind.article,
                'forum:${_post.id}',
              );
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          _post.title,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      if (_post.featured)
                        Container(
                          margin: const EdgeInsets.only(left: 8, top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '精华',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_post.nickname} · 发布于 ${_formatTime(_post.createdAt)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (_post.edited && _post.updatedAt != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '最后编辑于 ${_formatTime(_post.updatedAt!)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (_post.topic.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '今日话题：${_post.topic}'
                        '${_post.topicTranslation.trim().isNotEmpty ? '\n${_post.topicTranslation.trim()}' : ''}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.primary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  LookupableText(
                    text: _post.body,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
                    onLookup: _lookupWord,
                  ),
                  if (_post.images.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ForumImageGrid(images: _post.images),
                  ],
                  if (_translatingPost) ...[
                    const SizedBox(height: 10),
                    const LinearProgressIndicator(minHeight: 2),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 4,
                    children: [
                      TextButton.icon(
                        onPressed: _liking ? null : _toggleLike,
                        icon: Icon(
                          _post.likedByMe
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 18,
                          color: _post.likedByMe ? scheme.error : null,
                        ),
                        label: Text('赞 ${_post.likeCount}'),
                      ),
                      TextButton.icon(
                        onPressed: _favoriting ? null : _toggleFavorite,
                        icon: Icon(
                          favorited
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          size: 18,
                        ),
                        label: Text(favorited ? '已收藏' : '收藏'),
                      ),
                      TextButton.icon(
                        onPressed: _translatingPost ? null : _translatePost,
                        icon: const Icon(Icons.translate, size: 18),
                        label: Text(
                          _post.translation.isEmpty
                              ? '译'
                              : _showPostTranslation
                              ? '收起译文'
                              : '查看译文',
                        ),
                      ),
                    ],
                  ),
                  if (_post.translation.isNotEmpty && _showPostTranslation)
                    Container(
                      margin: const EdgeInsets.only(top: 4, bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI 译文',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SelectableText(
                            _post.translation,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_isOwnPost) ...[
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.auto_awesome_outlined,
                                size: 18,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'AI 写作建议（仅自己可见）',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (_feedbackExpanded && _myFeedback == null)
                                FilledButton.tonal(
                                  onPressed: _requestingFeedback
                                      ? null
                                      : _requestFeedback,
                                  style: FilledButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  child: Text(
                                    _requestingFeedback ? '分析中…' : '生成建议',
                                  ),
                                ),
                              IconButton(
                                tooltip: _feedbackExpanded ? '收起' : '展开',
                                visualDensity: VisualDensity.compact,
                                onPressed: () => setState(
                                  () => _feedbackExpanded = !_feedbackExpanded,
                                ),
                                icon: Icon(
                                  _feedbackExpanded
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                ),
                              ),
                            ],
                          ),
                          if (_feedbackExpanded) ...[
                            if (_loadingFeedback)
                              const Padding(
                                padding: EdgeInsets.only(top: 10),
                                child: LinearProgressIndicator(minHeight: 2),
                              )
                            else if (_myFeedback == null)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  '让 AI 检查语法、用词和表达，给出更好的写法；首次生成消耗 2 积分，只有你自己能看到。',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.45,
                                  ),
                                ),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SelectableText(
                                      _myFeedback!,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(height: 1.55),
                                    ),
                                    if (extractBetterWritingLines(
                                      _myFeedback!,
                                    ).isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        '收藏更好的写法',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          for (final line
                                              in extractBetterWritingLines(
                                                _myFeedback!,
                                              ))
                                            ActionChip(
                                              label: ConstrainedBox(
                                                constraints:
                                                    const BoxConstraints(
                                                      maxWidth: 260,
                                                    ),
                                                child: Text(
                                                  line,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                  ),
                                                ),
                                              ),
                                              tooltip: line,
                                              onPressed: () =>
                                                  _favoriteWritingSuggestion(
                                                    line,
                                                  ),
                                            ),
                                        ],
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    FilledButton.tonalIcon(
                                      onPressed:
                                          _requestingFeedback ||
                                              _requestingRevision
                                          ? null
                                          : _generateRevision,
                                      style: FilledButton.styleFrom(
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      icon: _requestingRevision
                                          ? const SizedBox(
                                              width: 14,
                                              height: 14,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.auto_fix_high_outlined,
                                              size: 17,
                                            ),
                                      label: Text(
                                        _requestingRevision
                                            ? '生成修改稿中…'
                                            : '按建议生成修改稿',
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '会再消耗 2 积分；生成后先进编辑页，点保存才会更新原帖。',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const Divider(height: 28),
                  Row(
                    children: [
                      Text(
                        '评论 ${_comments.length}',
                        style: theme.textTheme.titleMedium,
                      ),
                      const Spacer(),
                      if (_comments.length > 1)
                        TextButton.icon(
                          onPressed: _toggleCommentOrder,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          icon: const Icon(Icons.swap_vert, size: 18),
                          label: Text(_commentOrder.label),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_loadingComments)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_comments.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        '还没有评论，来说两句吧。',
                        style: theme.textTheme.bodySmall,
                      ),
                    )
                  else
                    for (final comment in _sortedComments)
                      _CommentCard(
                        comment: comment,
                        canDelete:
                            _isOwner ||
                            comment.userId == controller.accountUserId,
                        translating: _translatingComments.contains(
                          comment.id,
                        ),
                        liking: _likingComments.contains(comment.id),
                        onLike: () => _toggleCommentLike(comment),
                        onReply: () => _startReply(comment),
                        onTranslate: () => _translateComment(comment),
                        onDelete: () => _deleteComment(comment),
                        onLookup: _lookupWord,
                      ),
                  const SizedBox(height: 8),
                  if (!controller.signedIn)
                    Text(
                      '登录后才能评论（设置 → 同步与账号）。',
                      style: theme.textTheme.bodySmall,
                    )
                  else ...[
                    if (_replyTarget != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '回复 @${_replyTarget!.nickname}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: '取消回复',
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 28,
                                minHeight: 28,
                              ),
                              onPressed: () =>
                                  setState(() => _replyTarget = null),
                              icon: const Icon(Icons.close, size: 16),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _commentInput,
                            focusNode: _commentFocus,
                            minLines: 1,
                            maxLines: 4,
                            maxLength: 1000,
                            decoration: InputDecoration(
                              hintText: _replyTarget == null
                                  ? '写评论…'
                                  : '回复 @${_replyTarget!.nickname}…',
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _sendingComment ? null : _sendComment,
                          child: Text(_sendingComment ? '发送中…' : '发送'),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({
    required this.comment,
    required this.canDelete,
    required this.translating,
    required this.liking,
    required this.onLike,
    required this.onReply,
    required this.onTranslate,
    required this.onDelete,
    required this.onLookup,
  });

  final ForumComment comment;
  final bool canDelete;
  final bool translating;
  final bool liking;
  final VoidCallback onLike;
  final VoidCallback onReply;
  final VoidCallback onTranslate;
  final VoidCallback onDelete;
  final Future<void> Function(String word) onLookup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${comment.nickname} · ${_formatTime(comment.createdAt)}',
            style: theme.textTheme.bodySmall,
          ),
          if (comment.replyToNickname.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              '回复 @${comment.replyToNickname}'
              '${comment.replyToId.isEmpty ? '（原评论已删除）' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.primary,
              ),
            ),
          ],
          const SizedBox(height: 4),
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
          const SizedBox(height: 2),
          Row(
            children: [
              TextButton.icon(
                onPressed: liking ? null : onLike,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(0, 28),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                icon: Icon(
                  comment.likedByMe ? Icons.favorite : Icons.favorite_border,
                  size: 15,
                  color: comment.likedByMe ? scheme.error : null,
                ),
                label: Text(
                  '赞 ${comment.likeCount}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              TextButton.icon(
                onPressed: onReply,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(0, 28),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                icon: const Icon(Icons.reply, size: 15),
                label: const Text('回复', style: TextStyle(fontSize: 12)),
              ),
              const Spacer(),
              if (comment.translation.isEmpty)
                TextButton(
                  onPressed: translating ? null : onTranslate,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    minimumSize: const Size(0, 28),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Text(
                    translating ? '翻译中…' : '译',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              if (canDelete)
                IconButton(
                  tooltip: '删除评论',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    size: 16,
                    color: scheme.error,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
