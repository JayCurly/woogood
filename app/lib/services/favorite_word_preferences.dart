import 'package:shared_preferences/shared_preferences.dart';

/// 本机偏好：收藏单词时是否自动加入复习队列。
///
/// 默认关闭：阅读、外刊、查词收藏的单词先统一进入单词收藏夹；
/// 需要复习时可以在收藏页手动加入，或在这里打开自动加入。
class FavoriteWordPreferences {
  static const _autoReviewKey = 'favorite_word_auto_review';

  static Future<bool> loadAutoReview() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoReviewKey) ?? false;
  }

  static Future<void> saveAutoReview(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoReviewKey, value);
  }
}
