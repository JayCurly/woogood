import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/forum_draft_store.dart';
import '../../services/forum_models.dart';
import '../theme/app_spacing.dart';

enum _EditorTab { original, revision }

/// 发帖 / 编辑帖子完整页面，不再挤在弹窗里。
class ForumPostEditorPage extends StatefulWidget {
  const ForumPostEditorPage({
    super.key,
    required this.controller,
    this.post,
    this.initialFeedback,
    this.initialIncludeTopic = false,
    this.initialTitle,
    this.initialBody,
  });

  final AppController controller;
  final bool initialIncludeTopic;

  /// 为空表示发新帖；不为空表示编辑自己的帖子。
  final ForumPost? post;

  /// 编辑时可先参考上次的 AI 写作建议；保存后旧建议会失效。
  final String? initialFeedback;

  /// 按 AI 建议生成的修改稿；只在进入编辑页时预填，不会直接覆盖原帖。
  final String? initialTitle;
  final String? initialBody;

  @override
  State<ForumPostEditorPage> createState() => _ForumPostEditorPageState();
}

class _ForumPostEditorPageState extends State<ForumPostEditorPage> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  var _saving = false;
  String? _error;
  var _feedbackExpanded = true;
  late bool _includeTopic;
  Timer? _draftTimer;
  late final String _draftUid;
  var _draftLoaded = false;
  var _suppressDraft = false;
  var _submitted = false;
  var _tab = _EditorTab.original;
  var _restoredNormalDraft = false;
  var _revisionDraftExists = false;
  late String _normalTitle;
  late String _normalBody;
  late String _revisionTitle;
  late String _revisionBody;

  bool get _editing => widget.post != null;

  bool get _onRevision => _tab == _EditorTab.revision;

  @override
  void initState() {
    super.initState();
    _draftUid = widget.controller.accountUserId ?? '';
    final post = widget.post;
    final hasInitialRevision =
        _editing && widget.initialTitle != null && widget.initialBody != null;
    _normalTitle = post?.title ?? '';
    _normalBody = post?.body ?? '';
    _revisionTitle = hasInitialRevision ? widget.initialTitle! : '';
    _revisionBody = hasInitialRevision ? widget.initialBody! : '';
    _tab = hasInitialRevision ? _EditorTab.revision : _EditorTab.original;
    _title = TextEditingController(
      text: _onRevision ? _revisionTitle : _normalTitle,
    );
    _body = TextEditingController(
      text: _onRevision ? _revisionBody : _normalBody,
    );
    _includeTopic =
        widget.initialIncludeTopic &&
        widget.controller.forumTopicForToday.isNotEmpty;
    _title.addListener(_scheduleDraftSave);
    _body.addListener(_scheduleDraftSave);
    if (hasInitialRevision) {
      _draftLoaded = true;
      _revisionDraftExists = true;
      unawaited(_saveCurrentDraftNow());
      unawaited(_loadNormalDraftForSwitch());
    } else {
      unawaited(_loadDrafts());
    }
    if (widget.controller.signedIn && widget.controller.forumNickname == null) {
      widget.controller.loadForumNickname();
    }
  }

  Future<void> _loadDrafts() async {
    final post = widget.post;
    final normal = await ForumDraftStore.load(uid: _draftUid, postId: post?.id);
    final revision = post == null
        ? null
        : await ForumDraftStore.loadRevision(uid: _draftUid, postId: post.id);
    if (!mounted) return;
    final hasNormal = normal != null && !normal.isEmpty;
    final hasRevision = revision != null && !revision.isEmpty;
    _suppressDraft = true;
    _normalTitle = hasNormal ? normal.title : (post?.title ?? '');
    _normalBody = hasNormal ? normal.body : (post?.body ?? '');
    if (post != null && hasRevision) {
      _revisionTitle = revision.title;
      _revisionBody = revision.body;
    }
    if (!_onRevision) {
      _title.text = _normalTitle;
      _body.text = _normalBody;
    }
    if (!_editing && hasNormal) {
      _includeTopic =
          normal.includeTopic && widget.controller.forumTopicForToday.isNotEmpty;
    }
    _suppressDraft = false;
    setState(() {
      _revisionDraftExists = post != null && hasRevision;
      _restoredNormalDraft = hasNormal;
      _draftLoaded = true;
    });
  }

  Future<void> _loadNormalDraftForSwitch() async {
    final post = widget.post;
    if (post == null) return;
    final normal = await ForumDraftStore.load(uid: _draftUid, postId: post.id);
    if (!mounted) return;
    final hasNormal = normal != null && !normal.isEmpty;
    _normalTitle = hasNormal ? normal.title : post.title;
    _normalBody = hasNormal ? normal.body : post.body;
    // 极少数情况下用户在读取完成前已经切回原帖并开始输入，此时不覆盖当前输入。
    if (!_onRevision &&
        _title.text == post.title &&
        _body.text == post.body &&
        hasNormal) {
      _suppressDraft = true;
      _title.text = _normalTitle;
      _body.text = _normalBody;
      _suppressDraft = false;
      _restoredNormalDraft = true;
    }
    if (mounted) setState(() {});
  }

  void _syncCurrentToState() {
    if (_onRevision) {
      _revisionTitle = _title.text;
      _revisionBody = _body.text;
    } else {
      _normalTitle = _title.text;
      _normalBody = _body.text;
    }
  }

  void _scheduleDraftSave() {
    _syncCurrentToState();
    if (!_draftLoaded || _suppressDraft || _submitted) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 350), () {
      unawaited(_saveCurrentDraftNow());
    });
  }

  Future<void> _saveCurrentDraftNow() async {
    if (_submitted || !_draftLoaded) return;
    _syncCurrentToState();
    final post = widget.post;
    if (_onRevision) {
      final title = _revisionTitle;
      final body = _revisionBody;
      if (post == null) return;
      if (title.isEmpty && body.isEmpty) {
        await ForumDraftStore.clearRevision(uid: _draftUid, postId: post.id);
        _revisionDraftExists = false;
        return;
      }
      await ForumDraftStore.saveRevision(
        uid: _draftUid,
        postId: post.id,
        draft: ForumDraft(title: title, body: body),
      );
      _revisionDraftExists = true;
      return;
    }
    final title = _normalTitle;
    final body = _normalBody;
    final unchanged =
        post != null && title == post.title && body == post.body;
    if ((title.isEmpty && body.isEmpty) || unchanged) {
      await ForumDraftStore.clear(uid: _draftUid, postId: post?.id);
      return;
    }
    await ForumDraftStore.save(
      uid: _draftUid,
      postId: post?.id,
      draft: ForumDraft(
        title: title,
        body: body,
        includeTopic: _editing ? false : _includeTopic,
      ),
    );
  }

  Future<void> _switchTab(_EditorTab next) async {
    if (_tab == next || _saving) return;
    _draftTimer?.cancel();
    await _saveCurrentDraftNow();
    if (!mounted) return;
    final nextTitle = next == _EditorTab.revision
        ? _revisionTitle
        : _normalTitle;
    final nextBody = next == _EditorTab.revision ? _revisionBody : _normalBody;
    _suppressDraft = true;
    _title.text = nextTitle;
    _body.text = nextBody;
    _suppressDraft = false;
    setState(() {
      _tab = next;
      _error = null;
    });
  }

  Future<void> _clearDraft() async {
    if (_saving) return;
    _draftTimer?.cancel();
    final post = widget.post;
    await ForumDraftStore.clear(uid: _draftUid, postId: post?.id);
    if (post != null) {
      await ForumDraftStore.clearRevision(uid: _draftUid, postId: post.id);
    }
    if (!mounted) return;
    _suppressDraft = true;
    _normalTitle = post?.title ?? '';
    _normalBody = post?.body ?? '';
    _revisionTitle = '';
    _revisionBody = '';
    _title.text = _normalTitle;
    _body.text = _normalBody;
    _includeTopic =
        widget.initialIncludeTopic &&
        widget.controller.forumTopicForToday.isNotEmpty;
    _suppressDraft = false;
    setState(() {
      _tab = _EditorTab.original;
      _revisionDraftExists = false;
      _restoredNormalDraft = false;
      _error = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('草稿已清空，已恢复原帖内容')),
    );
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    if (_draftLoaded && !_submitted) {
      _syncCurrentToState();
      unawaited(_saveCurrentDraftNow());
    }
    _title.removeListener(_scheduleDraftSave);
    _body.removeListener(_scheduleDraftSave);
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.isEmpty || body.isEmpty) {
      setState(() => _error = '标题和正文都要写一点');
      return;
    }
    if (title.length > 60) {
      setState(() => _error = '标题控制在 60 字以内');
      return;
    }
    if (body.length > 3000) {
      setState(() => _error = '正文控制在 3000 字以内');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final ForumPost result;
      if (_editing) {
        result = await widget.controller.updateForumPost(
          post: widget.post!,
          title: title,
          body: body,
        );
      } else {
        result = await widget.controller.createForumPost(
          title: title,
          body: body,
          topic: _includeTopic ? widget.controller.forumTopicForToday : '',
          topicZh: _includeTopic ? widget.controller.forumTopicZhForToday : '',
        );
      }
      if (!mounted) return;
      _submitted = true;
      _draftTimer?.cancel();
      await ForumDraftStore.clear(uid: _draftUid, postId: widget.post?.id);
      if (_editing) {
        await ForumDraftStore.clearRevision(
          uid: _draftUid,
          postId: widget.post!.id,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = '$error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final nickname = widget.controller.forumNickname ?? '你的昵称';
    final feedback = widget.initialFeedback?.trim() ?? '';
    final todayTopic = widget.controller.forumTopicForToday;
    final todayTopicZh = widget.controller.forumTopicZhForToday;
    final editingTopic = widget.post?.topic.trim() ?? '';
    final editingTopicZh = widget.post?.topicTranslation.trim() ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? '编辑帖子' : '发新帖'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(_editing ? Icons.save_outlined : Icons.send, size: 17),
              label: Text(
                _saving ? '保存中…' : (_editing ? '保存' : '发布'),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              if (_editing && _revisionDraftExists) ...[
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment<bool>(
                        value: false,
                        icon: Icon(Icons.article_outlined, size: 16),
                        label: Text('原帖'),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        icon: Icon(Icons.auto_fix_high_outlined, size: 16),
                        label: Text('AI 修改稿'),
                      ),
                    ],
                    selected: {_onRevision},
                    onSelectionChanged: _saving
                        ? null
                        : (values) => _switchTab(
                            values.first
                                ? _EditorTab.revision
                                : _EditorTab.original,
                          ),
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              TextField(
                controller: _title,
                maxLength: 60,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: '标题',
                  hintText: '一句话说清楚你想聊什么',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _body,
                minLines: 12,
                maxLines: 24,
                maxLength: 3000,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  labelText: '正文（Try in English）',
                  hintText: '写下你的想法，发布后还可以随时回来编辑。',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              if (!_editing && todayTopic.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(4, 2, 10, 2),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: CheckboxListTile(
                    contentPadding: const EdgeInsets.only(left: 2),
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _includeTopic,
                    onChanged: _saving
                        ? null
                        : (value) => setState(
                            () => _includeTopic = value ?? false,
                          ),
                    title: const Text('带上今日话题标签'),
                    subtitle: Text(
                      todayTopicZh.trim().isEmpty
                          ? todayTopic
                          : '$todayTopic\n$todayTopicZh',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
              if (_editing && editingTopic.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  '今日话题标签会保留：$editingTopic'
                  '${editingTopicZh.isNotEmpty ? '\n$editingTopicZh' : ''}',
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ],
              if (_onRevision) ...[
                const SizedBox(height: 8),
                _EditorNotice(
                  icon: Icons.auto_fix_high_outlined,
                  color: scheme.primary,
                  background: scheme.primary.withValues(alpha: 0.1),
                  text: '这是 AI 修改稿，确认后再点「保存」；取消则原帖不变。',
                ),
              ] else if (_editing && _revisionDraftExists) ...[
                const SizedBox(height: 8),
                _EditorNotice(
                  icon: Icons.restore_outlined,
                  color: scheme.primary,
                  background: scheme.primary.withValues(alpha: 0.07),
                  text: _restoredNormalDraft
                      ? '已恢复原帖草稿；还有一份未保存的 AI 修改稿，可切换到「AI 修改稿」查看。'
                      : '正在基于原帖编辑；还有一份未保存的 AI 修改稿，可切换到「AI 修改稿」查看。',
                ),
              ] else if (_restoredNormalDraft) ...[
                const SizedBox(height: 8),
                _EditorNotice(
                  icon: Icons.restore_outlined,
                  color: scheme.primary,
                  background: scheme.primary.withValues(alpha: 0.07),
                  text: '已恢复上次草稿；退出会自动保存当前内容',
                ),
              ],
              const SizedBox(height: 6),
              Text(
                _editing
                    ? '保存后所有译文和旧 AI 写作建议会失效，可以重新生成；退出编辑会自动保存草稿。'
                    : '用 $nickname 发布；发布后会自动保存到「收藏 → 文章」，退出编辑会自动保存草稿。',
                style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
              ),
              if (_editing && feedback.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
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
                              '上次的 AI 写作建议（仅自己可见）',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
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
                        const SizedBox(height: 4),
                        Text(
                          '这是基于旧正文的建议，可以参考着修改；保存后旧建议会清空，可重新生成。',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          feedback,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.55,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                  FilledButton.icon(
                    onPressed: _saving ? null : _submit,
                    icon: Icon(
                      _editing ? Icons.save_outlined : Icons.send,
                      size: 18,
                    ),
                    label: Text(
                      _saving ? '保存中…' : (_editing ? '保存修改' : '发布'),
                    ),
                  ),
                  TextButton(
                    onPressed: _saving ? null : _clearDraft,
                    child: const Text('清空草稿'),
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

class _EditorNotice extends StatelessWidget {
  const _EditorNotice({
    required this.icon,
    required this.color,
    required this.background,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
