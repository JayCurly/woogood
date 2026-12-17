import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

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

  static Future<ForumDraft?> load({
    required String uid,
    String? postId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(uid, postId));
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

  static Future<void> save({
    required String uid,
    String? postId,
    required ForumDraft draft,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key(uid, postId),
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

  static Future<void> clear({required String uid, String? postId}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key(uid, postId));
    } catch (_) {}
  }
}
