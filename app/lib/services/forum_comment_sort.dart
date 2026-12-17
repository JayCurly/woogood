import 'package:shared_preferences/shared_preferences.dart';

import 'forum_models.dart';

/// 评论排序：默认保持最早在前。
enum ForumCommentOrder { oldestFirst, newestFirst }

extension ForumCommentOrderLabel on ForumCommentOrder {
  String get label => this == ForumCommentOrder.oldestFirst ? '最早在前' : '最新在前';
}

class ForumCommentSortStore {
  static const _key = 'forum_comments_newest_first';

  static Future<ForumCommentOrder> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key) == true
          ? ForumCommentOrder.newestFirst
          : ForumCommentOrder.oldestFirst;
    } catch (_) {
      return ForumCommentOrder.oldestFirst;
    }
  }

  static Future<void> save(ForumCommentOrder order) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, order == ForumCommentOrder.newestFirst);
    } catch (_) {}
  }
}

List<ForumComment> sortForumComments(
  List<ForumComment> comments,
  ForumCommentOrder order,
) {
  final sorted = [...comments];
  sorted.sort((a, b) {
    final byTime = a.createdAt.compareTo(b.createdAt);
    if (byTime != 0) {
      return order == ForumCommentOrder.oldestFirst ? byTime : -byTime;
    }
    final byId = a.id.compareTo(b.id);
    return order == ForumCommentOrder.oldestFirst ? byId : -byId;
  });
  return sorted;
}
