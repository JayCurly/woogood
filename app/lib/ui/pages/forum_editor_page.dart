import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/forum_draft_store.dart';
import '../../services/forum_models.dart';
import '../theme/app_spacing.dart';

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
  var _restoredDraft = false;
  var _showRevisionNotice = false;

  bool get _editing => widget.post != null;

  @override
  void initState() {
    super.initState();
    _draftUid = widget.controller.accountUserId ?? '';
    final hasRevision =
        widget.initialTitle != null && widget.initialBody != null;
    _showRevisionNotice = hasRevision;
    _title = TextEditingController(
      text: hasRevision ? widget.initialTitle! : (widget.post?.title ?? ''),
    );
    _body = TextEditingController(
      text: hasRevision ? widget.initialBody! : (widget.post?.body ?? ''),
    );
    _includeTopic =
        widget.initialIncludeTopic &&
        widget.controller.forumTopicForToday.isNotEmpty;
    _title.addListener(_scheduleDraftSave);
    _body.addListener(_scheduleDraftSave);
    if (hasRevision) {
      _draftLoaded = true;
      unawaited(_saveDraftNow());
    } else {
      unawaited(_loadDraft());
    }
    if (widget.controller.signedIn && widget.controller.forumNickname == null) {
      widget.controller.loadForumNickname();
    }
  }

  Future<void> _loadDraft() async {
    final draft = await ForumDraftStore.load(
      uid: _draftUid,
      postId: widget.post?.id,
    );
    if (!mounted) return;
    if (draft != null && !draft.isEmpty) {
      _suppressDraft = true;
      _title.text = draft.title;
      _body.text = draft.body;
      if (!_editing) {
        _includeTopic =
            draft.includeTopic &&
            widget.controller.forumTopicForToday.isNotEmpty;
      }
      _suppressDraft = false;
      setState(() {
        _draftLoaded = true;
        _restoredDraft = true;
      });
    } else {
      setState(() => _draftLoaded = true);
    }
  }

  void _scheduleDraftSave() {
    if (!_draftLoaded || _suppressDraft || _submitted) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 350), () {
      unawaited(_saveDraftNow());
    });
  }

  Future<void> _saveDraftNow() async {
    if (_submitted) return;
    final title = _title.text;
    final body = _body.text;
    final original = widget.post;
    final unchanged =
        original != null &&
        title == original.title &&
        body == original.body;
    if ((title.isEmpty && body.isEmpty) || unchanged) {
      await ForumDraftStore.clear(uid: _draftUid, postId: widget.post?.id);
      return;
    }
    await ForumDraftStore.save(
      uid: _draftUid,
      postId: widget.post?.id,
      draft: ForumDraft(
        title: title,
        body: body,
        includeTopic: _editing ? false : _includeTopic,
      ),
    );
  }

  Future<void> _clearDraft() async {
    if (_saving) return;
    _draftTimer?.cancel();
    await ForumDraftStore.clear(uid: _draftUid, postId: widget.post?.id);
    if (!mounted) return;
    _suppressDraft = true;
    _title.text = widget.post?.title ?? '';
    _body.text = widget.post?.body ?? '';
    _includeTopic =
        widget.initialIncludeTopic &&
        widget.controller.forumTopicForToday.isNotEmpty;
    _suppressDraft = false;
    setState(() {
      _restoredDraft = false;
      _showRevisionNotice = false;
      _error = null;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('草稿已清空')));
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    if (_draftLoaded && !_submitted) {
      unawaited(_saveDraftNow());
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
    if (body.length > 1000) {
      setState(() => _error = '正文控制在 1000 字以内');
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
                maxLength: 1000,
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
              if (_showRevisionNotice) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.auto_fix_high_outlined,
                        size: 17,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '这是 AI 修改稿，确认后再点「保存」；取消则原帖不变。',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_restoredDraft) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.restore_outlined,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '已恢复上次草稿；退出会自动保存当前内容',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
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
