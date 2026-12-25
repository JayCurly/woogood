import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'forum_models.dart';

/// 发帖/编辑帖子的本地草稿。
class ForumDraft {
  const ForumDraft({
    required this.title,
    required this.body,
    this.includeTopic = false,
  });

  final String title;
  final String body;
  final bool includeTopic;

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty;
}

/// 按账号和帖子分开保存草稿，退出编辑或重开 App 后可自动恢复。
class ForumDraftStore {
  static String _key(String uid, String? postId) {
    final scope = uid.trim().isEmpty ? 'guest' : uid.trim();
    return postId == null || postId.isEmpty
        ? 'forum_draft_new_$scope'
        : 'forum_draft_edit_${scope}_$postId';
  }

  static String _revisionKey(String uid, String postId) {
    final scope = uid.trim().isEmpty ? 'guest' : uid.trim();
    return 'forum_revision_${scope}_$postId';
  }

  static String _revisionBaseKey(String uid, String postId) {
    final scope = uid.trim().isEmpty ? 'guest' : uid.trim();
    return 'forum_revision_base_${scope}_$postId';
  }

  static String _imagesKey(String uid, String? postId) {
    final scope = uid.trim().isEmpty ? 'guest' : uid.trim();
    return postId == null || postId.isEmpty
        ? 'forum_images_new_$scope'
        : 'forum_images_edit_${scope}_$postId';
  }

  static Future<ForumDraft?> _loadKey(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null || raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return ForumDraft(
        title: (decoded['title'] ?? '').toString(),
        body: (decoded['body'] ?? '').toString(),
        includeTopic: decoded['includeTopic'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> _saveKey(String key, ForumDraft draft) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        key,
        jsonEncode({
          'title': draft.title,
          'body': draft.body,
          'includeTopic': draft.includeTopic,
        }),
      );
    } catch (_) {
      // 草稿保存失败不影响正常编辑/发布。
    }
  }

  static Future<void> _clearKey(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } catch (_) {}
  }

  static Future<ForumDraft?> load({
    required String uid,
    String? postId,
  }) => _loadKey(_key(uid, postId));

  static Future<void> save({
    required String uid,
    String? postId,
    required ForumDraft draft,
  }) => _saveKey(_key(uid, postId), draft);

  static Future<void> clear({required String uid, String? postId}) =>
      _clearKey(_key(uid, postId));

  /// AI 修改稿单独保存，不覆盖用户普通编辑草稿。
  static Future<ForumDraft?> loadRevision({
    required String uid,
    required String postId,
  }) => _loadKey(_revisionKey(uid, postId));

  static Future<void> saveRevision({
    required String uid,
    required String postId,
    required ForumDraft draft,
  }) => _saveKey(_revisionKey(uid, postId), draft);

  static Future<void> clearRevision({
    required String uid,
    required String postId,
  }) => _clearKey(_revisionKey(uid, postId));

  /// AI 初始稿基准（刚生成时的原始修改稿），不受 AI 标签内手动编辑影响。
  static Future<ForumDraft?> loadRevisionBase({
    required String uid,
    required String postId,
  }) => _loadKey(_revisionBaseKey(uid, postId));

  static Future<void> saveRevisionBase({
    required String uid,
    required String postId,
    required ForumDraft draft,
  }) => _saveKey(_revisionBaseKey(uid, postId), draft);

  static Future<void> clearRevisionBase({
    required String uid,
    required String postId,
  }) => _clearKey(_revisionBaseKey(uid, postId));

  /// 编辑中的图片列表草稿；null 表示没有图片草稿（使用原帖图片）。
  static Future<List<ForumImage>?> loadImages({
    required String uid,
    String? postId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_imagesKey(uid, postId));
      if (raw == null || raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['images'] is! List) return null;
      final images = <ForumImage>[];
      for (final item in decoded['images'] as List) {
        if (item is! Map) continue;
        final image = ForumImage.fromMap(Map<String, dynamic>.from(item));
        if (!image.isEmpty) images.add(image);
      }
      return images;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveImages({
    required String uid,
    String? postId,
    required List<ForumImage> images,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _imagesKey(uid, postId),
        jsonEncode({
          'images': [
            for (final image in images)
              if (!image.isEmpty) image.toMap(),
          ],
        }),
      );
    } catch (_) {}
  }

  static Future<void> clearImages({
    required String uid,
    String? postId,
  }) => _clearKey(_imagesKey(uid, postId));
}
