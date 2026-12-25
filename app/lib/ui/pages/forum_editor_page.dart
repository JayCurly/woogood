import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/forum_draft_store.dart';
import '../../services/forum_image_service.dart';
import '../../services/forum_models.dart';
import '../theme/app_spacing.dart';
import '../widgets/word_lookup_sheet.dart';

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
  var _revisionBaseExists = false;
  late String _normalTitle;
  late String _normalBody;
  late String _revisionTitle;
  late String _revisionBody;
  late String _revisionBaseTitle;
  late String _revisionBaseBody;
  int _normalTitleOffset = 0;
  int _normalBodyOffset = 0;
  int _revisionTitleOffset = 0;
  int _revisionBodyOffset = 0;
  var _images = <ForumImage>[];
  var _imagesLoaded = false;
  var _imagesTouched = false;
  var _uploadingImages = false;

  bool get _editing => widget.post != null;

  bool get _onRevision => _tab == _EditorTab.revision;

  bool get _hasRevisionTab =>
      _editing &&
      (_revisionDraftExists ||
          _revisionBaseExists ||
          (widget.initialTitle != null && widget.initialBody != null));

  bool get _canResetCurrent {
    if (!_editing) return false;
    if (_onRevision) {
      return _revisionBaseExists &&
          (_revisionTitle != _revisionBaseTitle ||
              _revisionBody != _revisionBaseBody);
    }
    final post = widget.post!;
    return _normalTitle != post.title || _normalBody != post.body;
  }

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
    _revisionBaseTitle = _revisionTitle;
    _revisionBaseBody = _revisionBody;
    _images = [...?post?.images];
    _normalTitleOffset = _normalTitle.length;
    _normalBodyOffset = _normalBody.length;
    _revisionTitleOffset = _revisionTitle.length;
    _revisionBodyOffset = _revisionBody.length;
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
    _title.addListener(_onTextChanged);
    _body.addListener(_onTextChanged);
    if (hasInitialRevision) {
      _draftLoaded = true;
      _revisionDraftExists = true;
      _revisionBaseExists = true;
      unawaited(
        _saveRevisionDraft(
          title: _revisionTitle,
          body: _revisionBody,
          alsoSaveBase: true,
        ),
      );
      unawaited(_loadNormalDraftForSwitch());
    } else {
      unawaited(_loadDrafts());
    }
    unawaited(_loadImagesDraft());
    if (widget.controller.signedIn && widget.controller.forumNickname == null) {
      widget.controller.loadForumNickname();
    }
  }

  Future<void> _loadImagesDraft() async {
    final draft = await ForumDraftStore.loadImages(
      uid: _draftUid,
      postId: widget.post?.id,
    );
    if (!mounted) return;
    if (!_imagesTouched && draft != null) {
      setState(() {
        _images = [...draft];
        _imagesLoaded = true;
      });
    } else {
      setState(() => _imagesLoaded = true);
    }
  }

  Future<void> _pickImages() async {
    if (_saving || _uploadingImages || !_imagesLoaded) return;
    final remaining = ForumImageService.maxImages - _images.length;
    if (remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('每帖最多上传 3 张照片')),
      );
      return;
    }
    setState(() => _uploadingImages = true);
    try {
      final picked = await widget.controller.pickAndUploadForumImages(
        remaining: remaining,
      );
      if (!mounted) return;
      if (picked.isNotEmpty) {
        _imagesTouched = true;
        setState(() => _images = [..._images, ...picked]);
        await ForumDraftStore.saveImages(
          uid: _draftUid,
          postId: widget.post?.id,
          images: _images,
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('照片没加上：$error')));
    } finally {
      if (mounted) setState(() => _uploadingImages = false);
    }
  }

  Future<void> _removeImageAt(int index) async {
    if (_saving || _uploadingImages || index < 0 || index >= _images.length) {
      return;
    }
    final removed = _images[index];
    final originalPaths = {
      for (final image in widget.post?.images ?? const <ForumImage>[])
        image.path,
    };
    _imagesTouched = true;
    setState(() => _images = [..._images]..removeAt(index));
    await ForumDraftStore.saveImages(
      uid: _draftUid,
      postId: widget.post?.id,
      images: _images,
    );
    if (!originalPaths.contains(removed.path)) {
      unawaited(widget.controller.deleteForumImagePaths([removed.path]));
    }
  }

  Future<void> _loadDrafts() async {
    final post = widget.post;
    final normal = await ForumDraftStore.load(uid: _draftUid, postId: post?.id);
    final revision = post == null
        ? null
        : await ForumDraftStore.loadRevision(uid: _draftUid, postId: post.id);
    final revisionBase = post == null
        ? null
        : await ForumDraftStore.loadRevisionBase(
            uid: _draftUid,
            postId: post.id,
          );
    if (!mounted) return;
    final hasNormal = normal != null && !normal.isEmpty;
    final hasRevisionDraft = revision != null;
    final hasRevisionBase = revisionBase != null;
    final hasRevision = hasRevisionDraft || hasRevisionBase;
    _suppressDraft = true;
    _normalTitle = hasNormal ? normal.title : (post?.title ?? '');
    _normalBody = hasNormal ? normal.body : (post?.body ?? '');
    _revisionBaseTitle = hasRevisionBase
        ? revisionBase.title
        : (hasRevisionDraft ? revision.title : '');
    _revisionBaseBody = hasRevisionBase
        ? revisionBase.body
        : (hasRevisionDraft ? revision.body : '');
    _revisionTitle = hasRevisionDraft
        ? revision.title
        : _revisionBaseTitle;
    _revisionBody = hasRevisionDraft ? revision.body : _revisionBaseBody;
    _normalTitleOffset = _normalTitle.length;
    _normalBodyOffset = _normalBody.length;
    _revisionTitleOffset = _revisionTitle.length;
    _revisionBodyOffset = _revisionBody.length;
    if (!_onRevision) {
      _title.value = TextEditingValue(
        text: _normalTitle,
        selection: TextSelection.collapsed(offset: _normalTitleOffset),
      );
      _body.value = TextEditingValue(
        text: _normalBody,
        selection: TextSelection.collapsed(offset: _normalBodyOffset),
      );
    }
    if (!_editing && hasNormal) {
      _includeTopic =
          normal.includeTopic && widget.controller.forumTopicForToday.isNotEmpty;
    }
    _suppressDraft = false;
    setState(() {
      _revisionDraftExists = post != null && hasRevision;
      _revisionBaseExists = post != null && hasRevision;
      _restoredNormalDraft = hasNormal;
      _draftLoaded = true;
    });
    // 兼容旧草稿：只有 AI 修改稿、没有单独保存初始基准时，以当前稿作为初始基准。
    if (post != null && hasRevisionDraft && !hasRevisionBase) {
      _revisionBaseTitle = revision.title;
      _revisionBaseBody = revision.body;
      await ForumDraftStore.saveRevisionBase(
        uid: _draftUid,
        postId: post.id,
        draft: ForumDraft(
          title: _revisionBaseTitle,
          body: _revisionBaseBody,
        ),
      );
    }
  }

  Future<void> _loadNormalDraftForSwitch() async {
    final post = widget.post;
    if (post == null) return;
    final normal = await ForumDraftStore.load(uid: _draftUid, postId: post.id);
    if (!mounted) return;
    final hasNormal = normal != null && !normal.isEmpty;
    final nextTitle = hasNormal ? normal.title : post.title;
    final nextBody = hasNormal ? normal.body : post.body;
    // 极少数情况下用户在读取完成前已经切回原帖并开始输入，此时不覆盖当前输入。
    if (!_onRevision &&
        _title.text == post.title &&
        _body.text == post.body &&
        hasNormal) {
      _suppressDraft = true;
      _normalTitle = nextTitle;
      _normalBody = nextBody;
      _normalTitleOffset = _normalTitle.length;
      _normalBodyOffset = _normalBody.length;
      _title.value = TextEditingValue(
        text: _normalTitle,
        selection: TextSelection.collapsed(offset: _normalTitleOffset),
      );
      _body.value = TextEditingValue(
        text: _normalBody,
        selection: TextSelection.collapsed(offset: _normalBodyOffset),
      );
      _suppressDraft = false;
      _restoredNormalDraft = true;
    } else if (!hasNormal) {
      _normalTitle = post.title;
      _normalBody = post.body;
    }
    if (mounted) setState(() {});
  }

  int _readOffset(TextEditingController controller, int length) {
    final offset = controller.selection.isValid
        ? controller.selection.baseOffset
        : length;
    return offset.clamp(0, length);
  }

  void _captureCurrentTab() {
    if (_onRevision) {
      _revisionTitle = _title.text;
      _revisionBody = _body.text;
      _revisionTitleOffset = _readOffset(_title, _revisionTitle.length);
      _revisionBodyOffset = _readOffset(_body, _revisionBody.length);
    } else {
      _normalTitle = _title.text;
      _normalBody = _body.text;
      _normalTitleOffset = _readOffset(_title, _normalTitle.length);
      _normalBodyOffset = _readOffset(_body, _normalBody.length);
    }
  }

  void _onTextChanged() {
    if (_suppressDraft) return;
    _captureCurrentTab();
    if (mounted) setState(() {});
    _scheduleDraftSave();
  }

  void _scheduleDraftSave() {
    if (!_draftLoaded || _suppressDraft || _submitted) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 350), () {
      unawaited(_saveCurrentDraftNow());
    });
  }

  Future<void> _saveRevisionDraft({
    required String title,
    required String body,
    bool alsoSaveBase = false,
  }) async {
    final post = widget.post;
    if (post == null) return;
    await ForumDraftStore.saveRevision(
      uid: _draftUid,
      postId: post.id,
      draft: ForumDraft(title: title, body: body),
    );
    _revisionDraftExists = true;
    if (alsoSaveBase) {
      await ForumDraftStore.saveRevisionBase(
        uid: _draftUid,
        postId: post.id,
        draft: ForumDraft(title: title, body: body),
      );
      _revisionBaseTitle = title;
      _revisionBaseBody = body;
      _revisionBaseExists = true;
    }
  }

  Future<void> _saveTabDraft(
    _EditorTab tab,
    String title,
    String body,
  ) async {
    final post = widget.post;
    if (tab == _EditorTab.revision) {
      await _saveRevisionDraft(title: title, body: body);
      return;
    }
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

  Future<void> _saveCurrentDraftNow() async {
    if (_submitted || !_draftLoaded) return;
    _captureCurrentTab();
    final tab = _tab;
    final title = tab == _EditorTab.revision
        ? _revisionTitle
        : _normalTitle;
    final body = tab == _EditorTab.revision
        ? _revisionBody
        : _normalBody;
    await _saveTabDraft(tab, title, body);
  }

  void _switchTab(_EditorTab next) {
    if (_tab == next || _saving) return;
    _draftTimer?.cancel();
    _captureCurrentTab();
    final previousTab = _tab;
    final previousTitle = previousTab == _EditorTab.revision
        ? _revisionTitle
        : _normalTitle;
    final previousBody = previousTab == _EditorTab.revision
        ? _revisionBody
        : _normalBody;
    unawaited(_saveTabDraft(previousTab, previousTitle, previousBody));

    _tab = next;
    _suppressDraft = true;
    final targetTitle = next == _EditorTab.revision
        ? _revisionTitle
        : _normalTitle;
    final targetBody = next == _EditorTab.revision
        ? _revisionBody
        : _normalBody;
    final targetTitleOffset = next == _EditorTab.revision
        ? _revisionTitleOffset
        : _normalTitleOffset;
    final targetBodyOffset = next == _EditorTab.revision
        ? _revisionBodyOffset
        : _normalBodyOffset;
    _title.value = TextEditingValue(
      text: targetTitle,
      selection: TextSelection.collapsed(
        offset: targetTitleOffset.clamp(0, targetTitle.length),
      ),
    );
    _body.value = TextEditingValue(
      text: targetBody,
      selection: TextSelection.collapsed(
        offset: targetBodyOffset.clamp(0, targetBody.length),
      ),
    );
    _suppressDraft = false;
    setState(() => _error = null);
  }

  Future<void> _resetCurrentTab() async {
    if (!_canResetCurrent || _saving) return;
    final tab = _tab;
    final targetTitle = tab == _EditorTab.revision
        ? _revisionBaseTitle
        : (widget.post?.title ?? '');
    final targetBody = tab == _EditorTab.revision
        ? _revisionBaseBody
        : (widget.post?.body ?? '');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tab == _EditorTab.revision ? '恢复 AI 初始稿' : '恢复原帖内容'),
        content: Text(
          tab == _EditorTab.revision
              ? '当前 AI 修改稿里的手动修改会恢复为刚生成时的 AI 初始稿，原帖不受影响。'
              : '原帖标签里的手动修改会恢复为线上已保存的原帖内容，AI 修改稿不受影响。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('恢复'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _saving || _tab != tab) return;
    _draftTimer?.cancel();
    _suppressDraft = true;
    if (tab == _EditorTab.revision) {
      _revisionTitle = targetTitle;
      _revisionBody = targetBody;
      _revisionTitleOffset = targetTitle.length;
      _revisionBodyOffset = targetBody.length;
    } else {
      _normalTitle = targetTitle;
      _normalBody = targetBody;
      _normalTitleOffset = targetTitle.length;
      _normalBodyOffset = targetBody.length;
    }
    _title.value = TextEditingValue(
      text: targetTitle,
      selection: TextSelection.collapsed(offset: targetTitle.length),
    );
    _body.value = TextEditingValue(
      text: targetBody,
      selection: TextSelection.collapsed(offset: targetBody.length),
    );
    _suppressDraft = false;
    await _saveTabDraft(tab, targetTitle, targetBody);
    if (!mounted) return;
    setState(() {
      _error = null;
      _restoredNormalDraft = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tab == _EditorTab.revision ? '已恢复 AI 初始稿' : '已恢复原帖内容',
        ),
      ),
    );
  }

  Future<void> _clearDraft() async {
    if (_saving) return;
    _draftTimer?.cancel();
    final post = widget.post;
    await ForumDraftStore.clear(uid: _draftUid, postId: post?.id);
    await ForumDraftStore.clearImages(uid: _draftUid, postId: post?.id);
    if (post != null) {
      await ForumDraftStore.clearRevision(uid: _draftUid, postId: post.id);
      await ForumDraftStore.clearRevisionBase(
        uid: _draftUid,
        postId: post.id,
      );
    }
    if (!mounted) return;
    final originalPaths = {
      for (final image in post?.images ?? const <ForumImage>[]) image.path,
    };
    final extraPaths = [
      for (final image in _images)
        if (!originalPaths.contains(image.path)) image.path,
    ];
    if (extraPaths.isNotEmpty) {
      unawaited(widget.controller.deleteForumImagePaths(extraPaths));
    }
    _captureCurrentTab();
    _suppressDraft = true;
    _images = [...?post?.images];
    _imagesTouched = false;
    _normalTitle = post?.title ?? '';
    _normalBody = post?.body ?? '';
    _revisionTitle = '';
    _revisionBody = '';
    _revisionBaseTitle = '';
    _revisionBaseBody = '';
    _normalTitleOffset = _normalTitle.length;
    _normalBodyOffset = _normalBody.length;
    _revisionTitleOffset = 0;
    _revisionBodyOffset = 0;
    _title.value = TextEditingValue(
      text: _normalTitle,
      selection: TextSelection.collapsed(offset: _normalTitleOffset),
    );
    _body.value = TextEditingValue(
      text: _normalBody,
      selection: TextSelection.collapsed(offset: _normalBodyOffset),
    );
    _includeTopic =
        widget.initialIncludeTopic &&
        widget.controller.forumTopicForToday.isNotEmpty;
    _suppressDraft = false;
    setState(() {
      _tab = _EditorTab.original;
      _revisionDraftExists = false;
      _revisionBaseExists = false;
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
      _captureCurrentTab();
      unawaited(_saveCurrentDraftNow());
    }
    _title.removeListener(_onTextChanged);
    _body.removeListener(_onTextChanged);
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _openDictionary() async {
    await showDictionaryHelperSheet(
      context: context,
      controller: widget.controller,
      onInsertWord: _insertWordAtCursor,
    );
  }

  void _insertWordAtCursor(String word) {
    if (_saving || !mounted) return;
    _captureCurrentTab();
    final text = _body.text;
    final selection = _body.selection;
    final start = selection.isValid
        ? selection.start.clamp(0, text.length)
        : text.length;
    final end = selection.isValid
        ? selection.end.clamp(0, text.length)
        : text.length;
    var insert = word;
    if (start > 0 && !RegExp(r'\s').hasMatch(text[start - 1])) {
      insert = ' $insert';
    }
    if (end < text.length &&
        !RegExp(r'[\s.,!?;:)\]]').hasMatch(text[end])) {
      insert = '$insert ';
    }
    final next = text.replaceRange(start, end, insert);
    _body.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + insert.length),
    );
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
          images: _images,
        );
      } else {
        result = await widget.controller.createForumPost(
          title: title,
          body: body,
          topic: _includeTopic ? widget.controller.forumTopicForToday : '',
          topicZh: _includeTopic ? widget.controller.forumTopicZhForToday : '',
          images: _images,
        );
      }
      if (!mounted) return;
      _submitted = true;
      _draftTimer?.cancel();
      await ForumDraftStore.clear(uid: _draftUid, postId: widget.post?.id);
      await ForumDraftStore.clearImages(
        uid: _draftUid,
        postId: widget.post?.id,
      );
      if (_editing) {
        await ForumDraftStore.clearRevision(
          uid: _draftUid,
          postId: widget.post!.id,
        );
        await ForumDraftStore.clearRevisionBase(
          uid: _draftUid,
          postId: widget.post!.id,
        );
        final keep = {for (final image in _images) image.path};
        final removedPaths = [
          for (final image in widget.post!.images)
            if (!keep.contains(image.path)) image.path,
        ];
        if (removedPaths.isNotEmpty) {
          await widget.controller.deleteForumImagePaths(removedPaths);
        }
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
          IconButton(
            tooltip: '查词（离线词典）',
            onPressed: _saving ? null : _openDictionary,
            icon: const Icon(Icons.manage_search),
          ),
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
              if (_hasRevisionTab) ...[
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
                const SizedBox(height: 6),
                if (_canResetCurrent)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _saving ? null : _resetCurrentTab,
                      icon: const Icon(Icons.history, size: 17),
                      label: Text(_onRevision ? '恢复 AI 初始稿' : '恢复原帖'),
                    ),
                  ),
                const SizedBox(height: 6),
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
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('照片（最多 3 张）', style: theme.textTheme.bodySmall),
                  const SizedBox(width: 8),
                  if (_uploadingImages)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  const Spacer(),
                  if (_images.isNotEmpty && !_uploadingImages)
                    Text(
                      '${_images.length} / 3',
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var index = 0; index < _images.length; index++)
                    _EditorPhotoTile(
                      image: _images[index],
                      disabled: _saving || _uploadingImages,
                      onRemove: () => _removeImageAt(index),
                    ),
                  if (_images.length < ForumImageService.maxImages)
                    _AddPhotoTile(
                      disabled:
                          _saving || _uploadingImages || !_imagesLoaded,
                      onTap: _pickImages,
                    ),
                ],
              ),
              const SizedBox(height: 10),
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
              ] else if (_hasRevisionTab) ...[
                const SizedBox(height: 8),
                _EditorNotice(
                  icon: Icons.restore_outlined,
                  color: scheme.primary,
                  background: scheme.primary.withValues(alpha: 0.07),
                  text: _restoredNormalDraft
                      ? '已恢复原帖草稿；还有未保存的 AI 修改稿，可切换到「AI 修改稿」查看。'
                      : '正在基于原帖编辑；有未保存的 AI 修改稿，可切换到「AI 修改稿」查看。',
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

class _EditorPhotoTile extends StatelessWidget {
  const _EditorPhotoTile({
    required this.image,
    required this.disabled,
    required this.onRemove,
  });

  final ForumImage image;
  final bool disabled;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 96,
              height: 96,
              color: scheme.surfaceContainerHighest,
              child: Image.network(
                image.url,
                width: 96,
                height: 96,
                fit: BoxFit.cover,
                cacheWidth: 240,
                errorBuilder: (_, _, _) => Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 2,
            top: 2,
            child: Material(
              color: Colors.black.withValues(alpha: 0.58),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: disabled ? null : onRemove,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.disabled, required this.onTap});

  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              color: scheme.primary.withValues(alpha: disabled ? 0.35 : 0.9),
            ),
            const SizedBox(height: 4),
            Text(
              '添加照片',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.primary.withValues(alpha: disabled ? 0.5 : 0.9),
              ),
            ),
          ],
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
