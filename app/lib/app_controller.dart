// 构造函数使用公开参数名，并把依赖保存到私有字段。
// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show max;
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FunctionException, FunctionResponse;

import 'data/app_database.dart';
import 'data/annotations_repository.dart';
import 'data/daily_post_repository.dart';
import 'data/dictionary_repository.dart';
import 'data/favorites_repository.dart';
import 'data/reading_repository.dart';
import 'data/study_models.dart';
import 'data/study_repository.dart';
import 'data/writing_repository.dart';
import 'core/word_text.dart';
import 'services/ai_config.dart';
import 'services/app_config.dart';
import 'services/article_translator.dart';
import 'services/cloud_config.dart';
import 'services/daily_post_generator.dart';
import 'services/display_preferences.dart';
import 'services/exam_level.dart';
import 'services/favorite_word_preferences.dart';
import 'services/feedback_models.dart';
import 'services/forum_models.dart';
import 'services/free_credits.dart';
import 'services/nav_preferences.dart';
import 'services/news_dedupe.dart';
import 'services/news_source.dart';
import 'services/notification_service.dart';
import 'services/pronunciation_service.dart';
import 'services/push_preferences.dart';
import 'services/reading_generator.dart';
import 'services/review_key_preferences.dart';
import 'services/review_preferences.dart';
import 'services/shanbay_api.dart';
import 'services/sync_service.dart';
import 'services/update_service.dart';
import 'services/word_enricher.dart';
import 'services/writing_generator.dart';
import 'ui/study_app.dart';
import 'ui/navigation/nav_section.dart';

/// 页面共享的应用状态。
///
/// 首版使用 Flutter 自带的 ChangeNotifier，避免为个人项目引入额外的状态框架。
class _RecentExternalArticle {
  const _RecentExternalArticle({
    required this.id,
    required this.day,
    required this.title,
    required this.summary,
    required this.sourceName,
    required this.url,
    required this.sourceTitle,
    required this.fingerprint,
    required this.tag,
  });

  final String id;
  final String day;
  final String title;
  final String summary;
  final String sourceName;
  final String url;
  final String sourceTitle;
  final String fingerprint;
  final String tag;
}

class AppController extends ChangeNotifier {
  AppController({
    required StudyRepository repository,
    required AppDatabase database,
    required ReadingRepository reading,
    required WritingRepository writing,
    required FavoritesRepository favorites,
    AnnotationsRepository? annotations,
    DailyPostRepository? dailyPosts,
    DictionaryLookup? dictionary,
    SyncService? sync,
  }) : _repository = repository,
       _database = database,
       _reading = reading,
       _writing = writing,
       _favoritesRepo = favorites,
       _annotations = annotations ?? AnnotationsRepository(database: database),
       _dailyPosts = dailyPosts ?? DailyPostRepository(database: database),
       _dictionary = dictionary,
       _sync = sync;

  final StudyRepository _repository;
  final AppDatabase _database;
  final ReadingRepository _reading;
  final WritingRepository _writing;
  final FavoritesRepository _favoritesRepo;
  final AnnotationsRepository _annotations;
  final DailyPostRepository _dailyPosts;
  final DictionaryLookup? _dictionary;
  SyncService? _sync;

  /// 云同步客户端通常在界面显示后才就绪，这里用来挂上去。
  void attachSync(SyncService sync) {
    _sync = sync;
    unawaited(refreshFreeCredits());
    unawaited(loadAppConfig());
    unawaited(loadForumNickname());
    unawaited(loadForumDailyTopic());
    notifyListeners();
  }

  AppConfig get appConfig => _appConfig;

  Future<AppConfig> loadAppConfig() async {
    final loaded = await AppConfig.load();
    _appConfig = loaded;
    notifyListeners();
    return loaded;
  }

  Future<void> saveAppConfig(AppConfig config) async {
    if (accountEmail != ownerEmail) {
      throw GenerationException('只有发布者可以修改这些设置。');
    }
    await config.save();
    _appConfig = config;
    notifyListeners();
    await refreshFreeCredits();
  }

  List<UserFeedbackItem> get feedbacks => _feedbacks;
  bool get feedbackLoading => _feedbackLoading;
  int? get todayActiveCount => _todayActiveCount;

  Future<int?> loadTodayActiveCount() async {
    if (!signedIn || accountEmail != ownerEmail) return null;
    try {
      await CloudConfig.initializeClient();
      final response = await CloudConfig.client.functions.invoke(
        'free-generate',
        body: {'action': 'active_count'},
      );
      final data = response.data;
      if (data is Map && data['count'] is num) {
        _todayActiveCount = (data['count'] as num).toInt();
        notifyListeners();
        return _todayActiveCount;
      }
    } catch (error) {
      debugPrint('读取今日活跃账号失败：$error');
    }
    return _todayActiveCount;
  }

  Future<FeedbackSubmitResult> submitFeedback({
    required String category,
    required String content,
  }) async {
    if (!signedIn) {
      throw GenerationException('登录账号后才能发送反馈并领取奖励。');
    }
    final text = content.trim();
    if (text.length < 5) {
      throw GenerationException('反馈内容太短了，多写两句吧。');
    }
    if (text.length > 2000) {
      throw GenerationException('反馈内容太长了，控制在 2000 字以内。');
    }
    var version = '';
    try {
      version = await UpdateService.instance.currentVersion();
    } catch (_) {}
    final platform = Platform.isAndroid
        ? 'Android'
        : Platform.isWindows
        ? 'Windows'
        : Platform.operatingSystem;
    await CloudConfig.initializeClient();
    late final FunctionResponse response;
    try {
      response = await CloudConfig.client.functions.invoke(
        'free-generate',
        body: {
          'action': 'feedback',
          'category': category,
          'content': text,
          'platform': platform,
          'appVersion': version,
        },
      );
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] != null) {
        throw GenerationException(details['error'].toString());
      }
      if (error.status == 0) {
        throw GenerationException('网络好像断了一下，再试一次？');
      }
      throw GenerationException('反馈没发出去（${error.status}），稍后再试？');
    }
    final data = response.data;
    if (data is Map) {
      final error = data['error'];
      if (error != null) throw GenerationException(error.toString());
      if (data['ok'] == true) {
        await refreshFreeCredits();
        return FeedbackSubmitResult(
          rewarded: (data['rewarded'] as num?)?.toInt() ?? 0,
          alreadyRewardedToday: data['alreadyRewardedToday'] == true,
        );
      }
    }
    throw GenerationException('反馈没发出去，稍后再试？');
  }

  Future<void> loadFeedbacks() async {
    if (!signedIn || accountEmail != ownerEmail) return;
    _feedbackLoading = true;
    notifyListeners();
    try {
      await CloudConfig.initializeClient();
      final response = await CloudConfig.client
          .from('user_feedback')
          .select()
          .order('created_at', ascending: false)
          .limit(200);
      _feedbacks = [
        for (final row in (response as List).cast<Map<String, dynamic>>())
          UserFeedbackItem.fromMap(row),
      ];
    } finally {
      _feedbackLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // 回声 · Echo 纯文字论坛
  // ---------------------------------------------------------------------------

  String? _forumNickname;
  String? get forumNickname => _forumNickname;
  static const forumName = '回声 · Echo';
  String _forumTopic = '';
  String _forumTopicZh = '';
  String _forumTopicDay = '';

  static String _chinaDayKey([DateTime? now]) {
    final value = (now ?? DateTime.now()).toUtc().add(
      const Duration(hours: 8),
    );
    String two(int v) => v.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)}';
  }

  /// 今日话题：只显示当天缓存，过期不展示旧话题。
  String get forumTopicForToday =>
      _forumTopicDay == _chinaDayKey() ? _forumTopic : '';

  /// 今日话题中文翻译（旧话题没有翻译时为空）。
  String get forumTopicZhForToday =>
      _forumTopicDay == _chinaDayKey() ? _forumTopicZh : '';

  Future<void> _loadForumTopicPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final day = prefs.getString('forum_topic_day') ?? '';
    if (day == _chinaDayKey()) {
      _forumTopicDay = day;
      _forumTopic = prefs.getString('forum_topic') ?? '';
      _forumTopicZh = prefs.getString('forum_topic_zh') ?? '';
    }
  }

  Future<void> _saveForumTopicPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('forum_topic_day', _forumTopicDay);
    await prefs.setString('forum_topic', _forumTopic);
    await prefs.setString('forum_topic_zh', _forumTopicZh);
  }

  /// 获取今日论坛话题：登录用户请求服务端按发布者 AI 额度生成/读取缓存；
  /// 游客或生成失败时读取 app_config 里的公共缓存（不调用 AI）。
  Future<void> loadForumDailyTopic({bool force = false}) async {
    if (!CloudConfig.isConfigured) return;
    final today = _chinaDayKey();
    if (!force && _forumTopicDay == today && _forumTopic.isNotEmpty) return;
    try {
      if (signedIn) {
        await CloudConfig.initializeClient();
        try {
          final response = await CloudConfig.client.functions.invoke(
            'free-generate',
            body: {'action': 'forum_daily_topic'},
          );
          final data = response.data;
          if (data is Map) {
            final topic = (data['topic'] ?? '').toString().trim();
            final topicZh = (data['topicZh'] ?? data['topic_zh'] ?? '')
                .toString()
                .trim();
            final day = (data['day'] ?? today).toString();
            if (topic.isNotEmpty) {
              _forumTopic = topic;
              _forumTopicZh = topicZh;
              _forumTopicDay = day;
              await _saveForumTopicPrefs();
              notifyListeners();
              return;
            }
            final error = data['error'];
            if (error != null) debugPrint('今日话题：$error');
          }
        } catch (error) {
          debugPrint('生成今日话题失败：$error');
        }
      }
      await CloudConfig.initializeClient();
      final row = await CloudConfig.client
          .from('forum_daily_topics')
          .select('day, topic, topic_zh')
          .eq('day', today)
          .maybeSingle();
      final topic = (row?['topic'] ?? '').toString().trim();
      final topicZh = (row?['topic_zh'] ?? '').toString().trim();
      final day = (row?['day'] ?? '').toString();
      if (topic.isNotEmpty && day.isNotEmpty) {
        _forumTopic = topic;
        _forumTopicZh = topicZh;
        _forumTopicDay = day;
        await _saveForumTopicPrefs();
        notifyListeners();
      }
    } catch (error) {
      debugPrint('读取今日话题失败：$error');
    }
  }

  Map<String, ForumDailyTopic> _publisherForumTopics = const {};
  Map<String, ForumDailyTopic> get publisherForumTopics =>
      _publisherForumTopics;

  String? forumTopicByDay(String day) {
    final topic = _publisherForumTopics[day]?.topic.trim() ?? '';
    return topic.isEmpty ? null : topic;
  }

  String forumTopicZhByDay(String day) =>
      _publisherForumTopics[day]?.topicZh.trim() ?? '';

  Future<void> loadPublisherForumTopics() async {
    if (!signedIn) return;
    await CloudConfig.initializeClient();
    final today = _chinaDayKey();
    final tomorrow = _chinaDayKey(
      DateTime.now().add(const Duration(days: 1)),
    );
    final response = await CloudConfig.client
        .from('forum_daily_topics')
        .select('day, topic, topic_zh')
        .gte('day', today)
        .lte('day', tomorrow)
        .order('day', ascending: true);
    _publisherForumTopics = {
      for (final row in (response as List).cast<Map<String, dynamic>>())
        (row['day'] ?? '').toString(): ForumDailyTopic.fromMap(row),
    };
    notifyListeners();
  }

  Future<void> saveForumTopic(
    String day,
    String topic, {
    String topicZh = '',
  }) async {
    if (accountEmail != ownerEmail) {
      throw GenerationException('只有发布者可以管理每日话题。');
    }
    final text = topic.trim();
    final textZh = topicZh.trim();
    if (text.isEmpty) throw GenerationException('话题不能为空。');
    if (text.length > 240) throw GenerationException('话题控制在 240 字以内。');
    await CloudConfig.initializeClient();
    await CloudConfig.client.from('forum_daily_topics').upsert({
      'day': day,
      'topic': text,
      'topic_zh': textZh,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
    await loadPublisherForumTopics();
    final today = _chinaDayKey();
    if (day == today) {
      _forumTopic = text;
      _forumTopicZh = textZh;
      _forumTopicDay = day;
      await _saveForumTopicPrefs();
      notifyListeners();
    }
  }

  Future<void> deleteForumTopic(String day) async {
    if (accountEmail != ownerEmail) {
      throw GenerationException('只有发布者可以管理每日话题。');
    }
    await CloudConfig.initializeClient();
    await CloudConfig.client
        .from('forum_daily_topics')
        .delete()
        .eq('day', day);
    await loadPublisherForumTopics();
    final today = _chinaDayKey();
    if (day == today) {
      _forumTopic = '';
      _forumTopicZh = '';
      _forumTopicDay = '';
      await _saveForumTopicPrefs();
      notifyListeners();
    }
  }

  Future<String> generateForumTopic(String day) async {
    if (accountEmail != ownerEmail) {
      throw GenerationException('只有发布者可以生成每日话题。');
    }
    await CloudConfig.initializeClient();
    final response = await CloudConfig.client.functions.invoke(
      'free-generate',
      body: {'action': 'forum_topic_generate', 'day': day},
    );
    final data = response.data;
    if (data is Map) {
      final error = data['error'];
      if (error != null) throw GenerationException(error.toString());
      final topic = (data['topic'] ?? '').toString().trim();
      final topicZh = (data['topicZh'] ?? data['topic_zh'] ?? '')
          .toString()
          .trim();
      if (topic.isNotEmpty) {
        final savedDay = (data['day'] ?? day).toString();
        await loadPublisherForumTopics();
        final today = _chinaDayKey();
        if (savedDay == today) {
          _forumTopic = topic;
          _forumTopicZh = topicZh;
          _forumTopicDay = savedDay;
          await _saveForumTopicPrefs();
          notifyListeners();
        }
        return topic;
      }
    }
    throw GenerationException('这次没生成出话题，稍后再试？');
  }

  static String _forumMonth([DateTime? now]) {
    final value = now ?? DateTime.now();
    return '${value.year}-${value.month.toString().padLeft(2, '0')}';
  }

  String get forumCurrentMonth => _forumMonth();

  Future<String?> loadForumNickname({bool force = false}) async {
    if (!signedIn) {
      _forumNickname = null;
      return null;
    }
    if (!force && _forumNickname != null) return _forumNickname;
    try {
      await CloudConfig.initializeClient();
      final result = await CloudConfig.client.rpc('forum_ensure_profile');
      final name = (result ?? '').toString().trim();
      if (name.isNotEmpty) {
        _forumNickname = name;
        notifyListeners();
        return name;
      }
    } catch (error) {
      debugPrint('读取论坛昵称失败：$error');
    }
    return _forumNickname;
  }

  Future<String> setForumNickname(String nickname) async {
    if (!signedIn) throw GenerationException('登录后才能设置昵称。');
    final name = nickname.trim();
    if (name.length < 2 || name.length > 16) {
      throw GenerationException('昵称长度要在 2–16 个字之间。');
    }
    await CloudConfig.initializeClient();
    try {
      final result = await CloudConfig.client.rpc(
        'forum_set_nickname',
        params: {'p_nickname': name},
      );
      final saved = (result ?? name).toString().trim();
      _forumNickname = saved.isEmpty ? name : saved;
      notifyListeners();
      return _forumNickname!;
    } catch (error) {
      if (error.toString().contains('nickname_taken')) {
        throw GenerationException('这个昵称已经被使用了，换一个吧。');
      }
      if (error.toString().contains('invalid_nickname')) {
        throw GenerationException('昵称长度要在 2–16 个字之间。');
      }
      throw GenerationException('昵称没保存成功：$error');
    }
  }

  Future<List<ForumPost>> _enrichForumPosts(
    List<Map<String, dynamic>> selected,
  ) async {
    final ids = {for (final row in selected) (row['id'] ?? '').toString()};
    final likeCounts = <String, int>{};
    final likedByMe = <String>{};
    final commentCounts = <String, int>{};
    final uid = accountUserId;
    if (ids.isNotEmpty) {
      final likesRes = await CloudConfig.client
          .from('forum_likes')
          .select('post_id, user_id');
      for (final like in (likesRes as List).cast<Map<String, dynamic>>()) {
        final pid = (like['post_id'] ?? '').toString();
        if (!ids.contains(pid)) continue;
        likeCounts[pid] = (likeCounts[pid] ?? 0) + 1;
        if (uid != null && like['user_id'] == uid) likedByMe.add(pid);
      }
      final commentsRes = await CloudConfig.client
          .from('forum_comments')
          .select('post_id');
      for (final comment in (commentsRes as List).cast<Map<String, dynamic>>()) {
        final pid = (comment['post_id'] ?? '').toString();
        if (!ids.contains(pid)) continue;
        commentCounts[pid] = (commentCounts[pid] ?? 0) + 1;
      }
    }
    return [
      for (final row in selected)
        ForumPost.fromMap(row).copyWith(
          likeCount: likeCounts[row['id']] ?? 0,
          commentCount: commentCounts[row['id']] ?? 0,
          likedByMe: likedByMe.contains(row['id']),
        ),
    ];
  }

  Future<List<ForumPost>> loadForumPosts({bool featuredOnly = false}) async {
    await CloudConfig.initializeClient();
    try {
      await CloudConfig.client.rpc('forum_cleanup');
    } catch (_) {}
    final month = _forumMonth();
    final response = await CloudConfig.client
        .from('forum_posts')
        .select()
        .order('created_at', ascending: false)
        .limit(200);
    final rows = (response as List).cast<Map<String, dynamic>>();
    final selected = rows.where((row) {
      final featured = row['featured'] == true;
      if (featuredOnly) return featured;
      return (row['month'] ?? '').toString() == month;
    }).toList();
    return _enrichForumPosts(selected);
  }

  /// 「我的」：当前仍在论坛里的自己发的帖子（本月帖 + 自己成为精华的旧帖）。
  Future<List<ForumPost>> loadMyForumPosts() async {
    if (!signedIn) return const [];
    final uid = accountUserId;
    if (uid == null) return const [];
    await CloudConfig.initializeClient();
    final response = await CloudConfig.client
        .from('forum_posts')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(200);
    final rows = (response as List).cast<Map<String, dynamic>>();
    return _enrichForumPosts(rows);
  }

  /// 「我的」：自己发过的评论（随原帖存在，原帖被清零时一起消失）。
  Future<List<MyForumComment>> loadMyForumComments() async {
    if (!signedIn) return const [];
    final uid = accountUserId;
    if (uid == null) return const [];
    await CloudConfig.initializeClient();
    final response = await CloudConfig.client
        .from('forum_comments')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(200);
    final rows = (response as List).cast<Map<String, dynamic>>();
    if (rows.isEmpty) return const [];
    final postIds = {
      for (final row in rows)
        if ((row['post_id'] ?? '').toString().isNotEmpty)
          (row['post_id'] ?? '').toString(),
    }.toList();
    final titles = <String, String>{};
    if (postIds.isNotEmpty) {
      final postsRes = await CloudConfig.client
          .from('forum_posts')
          .select('id, title')
          .inFilter('id', postIds);
      for (final post in (postsRes as List).cast<Map<String, dynamic>>()) {
        titles[(post['id'] ?? '').toString()] =
            (post['title'] ?? '').toString();
      }
    }
    return [
      for (final row in rows)
        MyForumComment(
          comment: ForumComment.fromMap(row),
          postTitle: titles[(row['post_id'] ?? '').toString()] ?? '原帖已删除',
        ),
    ];
  }

  Future<ForumPost?> loadForumPostById(String postId) async {
    if (postId.isEmpty) return null;
    await CloudConfig.initializeClient();
    final row = await CloudConfig.client
        .from('forum_posts')
        .select()
        .eq('id', postId)
        .maybeSingle();
    if (row == null) return null;
    final list = await _enrichForumPosts([
      Map<String, dynamic>.from(row as Map),
    ]);
    return list.isEmpty ? null : list.first;
  }

  List<ForumNotification> _forumNotifications = const [];
  int _forumUnreadCount = 0;
  bool _forumNotificationsLoading = false;

  List<ForumNotification> get forumNotifications => _forumNotifications;
  int get forumUnreadCount => _forumUnreadCount;
  bool get forumNotificationsLoading => _forumNotificationsLoading;

  Future<void> loadForumNotifications({bool silent = false}) async {
    if (!signedIn) {
      _forumNotifications = const [];
      _forumUnreadCount = 0;
      return;
    }
    if (_forumNotificationsLoading) return;
    final uid = accountUserId;
    if (uid == null) return;
    _forumNotificationsLoading = true;
    if (!silent) notifyListeners();
    try {
      await CloudConfig.initializeClient();
      final response = await CloudConfig.client
          .from('forum_notifications')
          .select()
          .eq('user_id', uid)
          .order('created_at', ascending: false)
          .limit(100);
      final rows = (response as List).cast<Map<String, dynamic>>();
      _forumNotifications = [
        for (final row in rows) ForumNotification.fromMap(row),
      ];
      _forumUnreadCount = _forumNotifications
          .where((item) => !item.isRead)
          .length;
    } catch (error) {
      debugPrint('读取回声消息失败：$error');
    } finally {
      _forumNotificationsLoading = false;
      notifyListeners();
    }
  }

  Future<void> markForumNotificationRead(ForumNotification item) async {
    if (item.isRead) return;
    final uid = accountUserId;
    if (uid == null) return;
    await CloudConfig.initializeClient();
    final now = DateTime.now().toUtc();
    await CloudConfig.client
        .from('forum_notifications')
        .update({'read_at': now.toIso8601String()})
        .eq('id', item.id)
        .eq('user_id', uid);
    _forumNotifications = [
      for (final current in _forumNotifications)
        if (current.id == item.id) current.copyWith(readAt: now) else current,
    ];
    _forumUnreadCount = _forumNotifications
        .where((current) => !current.isRead)
        .length;
    notifyListeners();
  }

  Future<void> markAllForumNotificationsRead() async {
    final uid = accountUserId;
    if (uid == null) return;
    final unreadIds = [
      for (final item in _forumNotifications)
        if (!item.isRead) item.id,
    ];
    if (unreadIds.isEmpty) return;
    await CloudConfig.initializeClient();
    final now = DateTime.now().toUtc();
    await CloudConfig.client
        .from('forum_notifications')
        .update({'read_at': now.toIso8601String()})
        .inFilter('id', unreadIds)
        .eq('user_id', uid);
    _forumNotifications = [
      for (final item in _forumNotifications)
        if (item.isRead) item else item.copyWith(readAt: now),
    ];
    _forumUnreadCount = 0;
    notifyListeners();
  }

  Future<ForumPost> createForumPost({
    required String title,
    required String body,
    String topic = '',
    String topicZh = '',
  }) async {
    if (!signedIn) throw GenerationException('登录后才能发帖。');
    final t = title.trim();
    final b = body.trim();
    if (t.isEmpty) throw GenerationException('标题不能为空。');
    if (t.length > 60) throw GenerationException('标题控制在 60 字以内。');
    if (b.isEmpty) throw GenerationException('正文不能为空。');
    if (b.length > 1000) throw GenerationException('正文控制在 1000 字以内。');
    final uid = accountUserId;
    if (uid == null) throw GenerationException('登录状态失效，请重新登录。');
    final nickname = await loadForumNickname();
    if (nickname == null || nickname.isEmpty) {
      throw GenerationException('先设置一个昵称再发帖。');
    }
    await CloudConfig.initializeClient();
    final month = _forumMonth();
    final topicText = topic.trim();
    final topicTranslation = topicZh.trim();
    final row = await CloudConfig.client
        .from('forum_posts')
        .insert({
          'user_id': uid,
          'nickname': nickname,
          'title': t,
          'body': b,
          'month': month,
          if (topicText.isNotEmpty) ...{
            'topic_day': _chinaDayKey(),
            'topic_text': topicText,
            if (topicTranslation.isNotEmpty)
              'topic_translation': topicTranslation,
          },
        })
        .select()
        .single();
    final post = ForumPost.fromMap(Map<String, dynamic>.from(row as Map));
    // 自己的帖子自动进入收藏的完整快照，不随论坛月度清零消失。
    await _favoritesRepo.add(forumFavoriteDraft(post));
    await _refreshFavorites();
    await refreshFreeCredits();
    notifyListeners();
    return post;
  }

  /// 把帖子正文、译文、作者专属写作建议和评论一起存进收藏快照。
  FavoriteDraft forumFavoriteDraft(
    ForumPost post, {
    String feedback = '',
    List<ForumComment> comments = const [],
  }) {
    final trimmedFeedback = feedback.trim();
    return FavoriteDraft(
      kind: FavoriteKind.article,
      refId: 'forum:${post.id}',
      title: post.title,
      subtitle: '回声 · ${post.nickname}',
      content: post.body,
      extra: {
        'source': 'forum',
        'postId': post.id,
        'month': post.month,
        'nickname': post.nickname,
        'postCreatedAt': post.createdAt.toUtc().toIso8601String(),
        'postTranslation': post.translation.trim(),
        if (post.topic.trim().isNotEmpty) 'topic': post.topic.trim(),
        if (post.topicTranslation.trim().isNotEmpty)
          'topicTranslation': post.topicTranslation.trim(),
        if (trimmedFeedback.isNotEmpty) 'feedback': trimmedFeedback,
        'comments': [
          for (final comment in comments)
            {
              'nickname': comment.nickname,
              'createdAt': comment.createdAt.toUtc().toIso8601String(),
              'body': comment.body,
              'translation': comment.translation.trim(),
              'replyToNickname': comment.replyToNickname.trim(),
              'likeCount': comment.likeCount,
            },
        ],
        'snapshotAt': DateTime.now().toUtc().toIso8601String(),
      },
    );
  }

  Future<void> saveForumFavoriteSnapshot({
    required ForumPost post,
    String feedback = '',
    List<ForumComment> comments = const [],
    bool onlyIfFavorited = true,
  }) async {
    if (onlyIfFavorited &&
        !isFavorite(FavoriteKind.article, 'forum:${post.id}')) {
      return;
    }
    await _favoritesRepo.add(
      forumFavoriteDraft(post, feedback: feedback, comments: comments),
    );
    await _refreshFavorites();
    notifyListeners();
  }

  Future<FavoriteItem> refreshForumFavoriteSnapshot(FavoriteItem item) async {
    final postId =
        (item.extra['postId'] ?? item.refId.replaceFirst('forum:', '')).toString();
    if (postId.isEmpty) throw GenerationException('这条收藏缺少帖子编号。');
    await CloudConfig.initializeClient();
    final row = await CloudConfig.client
        .from('forum_posts')
        .select()
        .eq('id', postId)
        .maybeSingle();
    if (row == null) {
      throw GenerationException('原帖已被删除或清理，已保留当前收藏快照。');
    }
    final post = ForumPost.fromMap(Map<String, dynamic>.from(row));
    final comments = await loadForumComments(postId);
    var feedback = '';
    if (signedIn && post.userId == accountUserId) {
      feedback = await loadMyForumFeedback(postId) ?? '';
    }
    await saveForumFavoriteSnapshot(
      post: post,
      feedback: feedback,
      comments: comments,
      onlyIfFavorited: false,
    );
    for (final favorite in _favorites) {
      if (favorite.id == item.id) return favorite;
    }
    throw GenerationException('刷新后没有找到这条收藏。');
  }

  Future<ForumPost> updateForumPost({
    required ForumPost post,
    required String title,
    required String body,
  }) async {
    if (!signedIn) throw GenerationException('登录后才能编辑帖子。');
    final uid = accountUserId;
    if (uid == null || uid != post.userId) {
      throw GenerationException('只能编辑自己的帖子。');
    }
    final t = title.trim();
    final b = body.trim();
    if (t.isEmpty) throw GenerationException('标题不能为空。');
    if (t.length > 60) throw GenerationException('标题控制在 60 字以内。');
    if (b.isEmpty) throw GenerationException('正文不能为空。');
    if (b.length > 1000) throw GenerationException('正文控制在 1000 字以内。');
    await CloudConfig.initializeClient();
    final result = await CloudConfig.client.rpc(
      'forum_update_post',
      params: {'p_post_id': post.id, 'p_title': t, 'p_body': b},
    );
    final updatedAt =
        DateTime.tryParse((result ?? '').toString())?.toLocal() ??
        DateTime.now();
    final updated = post.copyWith(
      title: t,
      body: b,
      translation: '',
      updatedAt: updatedAt,
    );
    // 收藏快照由详情页拿到当前评论后一起更新，避免丢失评论快照。
    notifyListeners();
    return updated;
  }

  Future<void> deleteForumPost(String id) async {
    await CloudConfig.initializeClient();
    await CloudConfig.client.from('forum_posts').delete().eq('id', id);
  }

  Future<List<ForumComment>> loadForumComments(String postId) async {
    await CloudConfig.initializeClient();
    final response = await CloudConfig.client
        .from('forum_comments')
        .select()
        .eq('post_id', postId)
        .order('created_at', ascending: true);
    final rows = (response as List).cast<Map<String, dynamic>>();
    if (rows.isEmpty) return const [];
    final ids = {for (final row in rows) (row['id'] ?? '').toString()};
    final likeCounts = <String, int>{};
    final likedByMe = <String>{};
    final uid = accountUserId;
    try {
      final likesRes = await CloudConfig.client
          .from('forum_comment_likes')
          .select('comment_id, user_id');
      for (final like in (likesRes as List).cast<Map<String, dynamic>>()) {
        final cid = (like['comment_id'] ?? '').toString();
        if (!ids.contains(cid)) continue;
        likeCounts[cid] = (likeCounts[cid] ?? 0) + 1;
        if (uid != null && like['user_id'] == uid) likedByMe.add(cid);
      }
    } catch (error) {
      debugPrint('读取评论点赞失败：$error');
    }
    return [
      for (final row in rows)
        ForumComment.fromMap(row).copyWith(
          likeCount: likeCounts[row['id']] ?? 0,
          likedByMe: likedByMe.contains(row['id']),
        ),
    ];
  }

  Future<ForumComment> addForumComment({
    required String postId,
    required String body,
    String replyToId = '',
    String replyToNickname = '',
  }) async {
    if (!signedIn) throw GenerationException('登录后才能评论。');
    final text = body.trim();
    if (text.isEmpty) throw GenerationException('评论不能为空。');
    if (text.length > 500) throw GenerationException('评论控制在 500 字以内。');
    final uid = accountUserId;
    if (uid == null) throw GenerationException('登录状态失效，请重新登录。');
    final nickname = await loadForumNickname();
    if (nickname == null || nickname.isEmpty) {
      throw GenerationException('先设置一个昵称再评论。');
    }
    await CloudConfig.initializeClient();
    final parentId = replyToId.trim();
    final parentNickname = replyToNickname.trim();
    final row = await CloudConfig.client
        .from('forum_comments')
        .insert({
          'post_id': postId,
          'user_id': uid,
          'nickname': nickname,
          'body': text,
          'month': _forumMonth(),
          if (parentId.isNotEmpty) ...{
            'reply_to_id': parentId,
            'reply_to_nickname': parentNickname,
          },
        })
        .select()
        .single();
    return ForumComment.fromMap(Map<String, dynamic>.from(row as Map));
  }

  Future<void> deleteForumComment(String id) async {
    await CloudConfig.initializeClient();
    await CloudConfig.client.from('forum_comments').delete().eq('id', id);
  }

  Future<({int count, bool liked})> toggleForumLike(String postId) async {
    if (!signedIn) throw GenerationException('登录后才能点赞。');
    final uid = accountUserId;
    if (uid == null) throw GenerationException('登录状态失效，请重新登录。');
    await CloudConfig.initializeClient();
    final existing = await CloudConfig.client
        .from('forum_likes')
        .select('post_id')
        .eq('post_id', postId)
        .eq('user_id', uid)
        .maybeSingle();
    if (existing == null) {
      await CloudConfig.client.from('forum_likes').insert({
        'post_id': postId,
        'user_id': uid,
      });
    } else {
      await CloudConfig.client
          .from('forum_likes')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', uid);
    }
    final rows = await CloudConfig.client
        .from('forum_likes')
        .select('post_id, user_id')
        .eq('post_id', postId);
    final list = (rows as List).cast<Map<String, dynamic>>();
    return (
      count: list.length,
      liked: list.any((row) => row['user_id'] == uid),
    );
  }

  Future<({int count, bool liked})> toggleForumCommentLike(
    String commentId,
  ) async {
    if (!signedIn) throw GenerationException('登录后才能点赞。');
    final uid = accountUserId;
    if (uid == null) throw GenerationException('登录状态失效，请重新登录。');
    await CloudConfig.initializeClient();
    final existing = await CloudConfig.client
        .from('forum_comment_likes')
        .select('comment_id')
        .eq('comment_id', commentId)
        .eq('user_id', uid)
        .maybeSingle();
    if (existing == null) {
      await CloudConfig.client.from('forum_comment_likes').insert({
        'comment_id': commentId,
        'user_id': uid,
      });
    } else {
      await CloudConfig.client
          .from('forum_comment_likes')
          .delete()
          .eq('comment_id', commentId)
          .eq('user_id', uid);
    }
    final rows = await CloudConfig.client
        .from('forum_comment_likes')
        .select('comment_id, user_id')
        .eq('comment_id', commentId);
    final list = (rows as List).cast<Map<String, dynamic>>();
    return (
      count: list.length,
      liked: list.any((row) => row['user_id'] == uid),
    );
  }

  Future<void> setForumPostFeatured(ForumPost post, bool featured) async {
    if (accountEmail != ownerEmail) {
      throw GenerationException('只有发布者可以设置精华。');
    }
    await CloudConfig.initializeClient();
    await CloudConfig.client
        .from('forum_posts')
        .update({
          'featured': featured,
          'featured_at': featured
              ? DateTime.now().toUtc().toIso8601String()
              : null,
        })
        .eq('id', post.id);
  }

  Future<String> translateForumContent({
    required bool isPost,
    required String id,
    required String content,
  }) async {
    if (!signedIn) throw GenerationException('登录后才能使用 AI 翻译。');
    final cjk = RegExp(r'[\u4e00-\u9fff]').allMatches(content).length;
    final target = cjk > 0 && cjk * 4 >= content.length ? 'en' : 'zh';
    await CloudConfig.initializeClient();
    late final FunctionResponse response;
    try {
      response = await CloudConfig.client.functions.invoke(
        'free-generate',
        body: {
          'action': 'forum_translate',
          'targetType': isPost ? 'post' : 'comment',
          'id': id,
          'target': target,
        },
      );
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] != null) {
        throw GenerationException(details['error'].toString());
      }
      if (error.status == 0) {
        throw GenerationException('网络好像断了一下，再试一次？');
      }
      throw GenerationException('翻译没成功（${error.status}），稍后再试？');
    }
    final data = response.data;
    if (data is Map) {
      final error = data['error'];
      if (error != null) throw GenerationException(error.toString());
      final translation = data['translation'];
      if (translation is String && translation.trim().isNotEmpty) {
        await refreshFreeCredits();
        return translation.trim();
      }
    }
    throw GenerationException('翻译没成功，稍后再试？');
  }

  static const forumFeedbackHeader = '— AI 写作建议（仅自己可见） —';

  Future<String?> loadMyForumFeedback(String postId) async {
    if (!signedIn) return null;
    try {
      await CloudConfig.initializeClient();
      final row = await CloudConfig.client
          .from('forum_feedback')
          .select('feedback')
          .eq('post_id', postId)
          .maybeSingle();
      final text = (row?['feedback'] ?? '').toString().trim();
      return text.isEmpty ? null : text;
    } catch (error) {
      debugPrint('读取论坛写作建议失败：$error');
      return null;
    }
  }

  Future<String> requestForumFeedback(ForumPost post) async {
    if (!signedIn) throw GenerationException('登录后才能使用 AI 写作建议。');
    await CloudConfig.initializeClient();
    late final FunctionResponse response;
    try {
      response = await CloudConfig.client.functions.invoke(
        'free-generate',
        body: {'action': 'forum_review', 'postId': post.id},
      );
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] != null) {
        throw GenerationException(details['error'].toString());
      }
      if (error.status == 0) {
        throw GenerationException('网络好像断了一下，再试一次？');
      }
      throw GenerationException('AI 写作建议没成功（${error.status}），稍后再试？');
    }
    final data = response.data;
    if (data is Map) {
      final error = data['error'];
      if (error != null) throw GenerationException(error.toString());
      final feedback = data['feedback'];
      if (feedback is String && feedback.trim().isNotEmpty) {
        final result = feedback.trim();
        await refreshFreeCredits();
        return result;
      }
    }
    throw GenerationException('AI 写作建议没生成出来，稍后再试？');
  }

  Future<ForumRevision> requestForumRevision(ForumPost post) async {
    if (!signedIn) throw GenerationException('登录后才能生成 AI 修改稿。');
    await CloudConfig.initializeClient();
    late final FunctionResponse response;
    try {
      response = await CloudConfig.client.functions.invoke(
        'free-generate',
        body: {'action': 'forum_revise', 'postId': post.id},
      );
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] != null) {
        throw GenerationException(details['error'].toString());
      }
      if (error.status == 0) {
        throw GenerationException('网络好像断了一下，再试一次？');
      }
      throw GenerationException('AI 修改稿没成功（${error.status}），稍后再试？');
    }
    final data = response.data;
    if (data is Map) {
      final error = data['error'];
      if (error != null) throw GenerationException(error.toString());
      final revision = ForumRevision.fromMap(Map<String, dynamic>.from(data));
      if (!revision.isEmpty) {
        await refreshFreeCredits();
        return revision;
      }
    }
    throw GenerationException('AI 修改稿没生成出来，稍后再试？');
  }

  /// 单词发音服务，页面可直接调用；没有用到发音时不创建音频播放器。
  PronunciationService? _pronunciation;
  PronunciationService get pronunciation =>
      _pronunciation ??= PronunciationService();

  bool _initializing = true;
  bool _busy = false;
  bool _syncing = false;
  bool _generatingArticle = false;
  int _aiUsageToday = 0;
  int _aiWritingUsageToday = 0;
  String _themeId = 'wengu';
  bool _autoSpeak = false;
  bool _autoAddFavoriteWordToReview = false;
  List<NavSection> _navOrder = NavSection.defaultOrder;
  double _textScale = 1.0;
  ReviewKeys _reviewKeys = ReviewKeys.defaults;
  ExamLevel _examLevel = ExamLevel.english1;
  PushSettings _pushSettings = PushSettings.defaults;
  String? _reminderMessage;
  bool _checkingPush = false;
  String? _errorMessage;
  String? _syncMessage;
  DateTime? _lastSyncAt;
  StudySetting? _settings;
  TodaySummary? _summary;
  StatisticsData? _statistics;
  ReviewCardData? _currentCard;
  List<WordListItem> _words = const [];
  String _searchQuery = '';
  AiConfig? _aiConfig;
  ReadingArticle? _article;
  List<ReadingArticle> _recentArticles = const [];
  WritingLesson? _writingLesson;
  List<WritingLesson> _writingHistory = const [];
  bool _generatingWriting = false;
  bool _extraRound = false;
  List<FavoriteItem> _favorites = const [];
  List<ExternalPost> _externalPosts = const [];
  bool _externalLoading = false;
  bool _externalGenerating = false;
  int _externalProgressDone = 0;
  int _externalProgressTotal = 0;
  AppConfig _appConfig = AppConfig.defaults;
  List<UserFeedbackItem> _feedbacks = const [];
  bool _feedbackLoading = false;
  int? _todayActiveCount;
  static const ownerEmail = '1974103524@qq.com';
  Set<String> _favoriteKeys = const {};
  FreeCreditState? _freeCredits;
  Timer? _activityTimer;
  Timer? _autoSyncTimer;
  int _activeSeconds = 0;
  bool _activeBonusClaimed = false;
  String _activeDate = '';
  String _usageSection = '';
  bool _appActive = true;
  int _usageTick = 0;
  List<DailyUsageEntry> _usageDays = const [];

  /// 登录 / 退出后由外层会话接管：切换本机数据库，重建整个界面。
  Future<void> Function(bool signedIn, String? userId)? onAuthChanged;

  bool get initializing => _initializing;
  bool get busy => _busy;
  bool get syncing => _syncing;
  bool get generatingArticle => _generatingArticle;
  int get aiUsageToday => _aiUsageToday;
  int get aiWritingUsageToday => _aiWritingUsageToday;
  String get themeId => _themeId;

  /// 进入新单词时是否自动发音（仅本机）。
  bool get autoSpeak => _autoSpeak;

  /// 收藏单词时是否自动加入复习队列（默认关闭，仅本机）。
  bool get autoAddFavoriteWordToReview => _autoAddFavoriteWordToReview;

  List<NavSection> get navOrder => List.unmodifiable(_navOrder);

  /// 全局字体缩放，1.0 为标准大小。
  double get textScale => _textScale;

  ReviewKeys get reviewKeys => _reviewKeys;

  ExamLevel get examLevel => _examLevel;

  Future<void> setExamLevel(ExamLevel level) async {
    if (_examLevel == level) return;
    _examLevel = level;
    notifyListeners();
    await ExamLevelPreferences.save(level);
  }

  PushSettings get pushSettings => _pushSettings;
  String? get reminderMessage => _reminderMessage;

  Future<void> setPushSettings(PushSettings settings) async {
    _pushSettings = settings;
    notifyListeners();
    await PushPreferences.save(settings);
    await _syncPushCompletion(reschedule: false);
    await _applyNotificationSchedule(_pushSettings);
  }

  Future<void> _applyNotificationSchedule(PushSettings settings) async {
    if (!settings.systemNotify) {
      await NotificationService.cancel(11);
      await NotificationService.cancel(12);
      await NotificationService.cancel(13);
      await NotificationService.cancel(14);
      return;
    }
    final today = _dateKey(DateTime.now());
    if (settings.readingReminder) {
      await NotificationService.scheduleDaily(
        11,
        '今天的阅读',
        '还没做阅读？来一篇，10 分钟就行。',
        settings.readingMinutes,
        skipToday: settings.lastReadingDate == today,
      );
    } else {
      await NotificationService.cancel(11);
    }
    if (settings.writingReminder) {
      await NotificationService.scheduleDaily(
        12,
        '写作素材',
        '今天的素材可以生成了，来看看？',
        settings.writingMinutes,
        skipToday: settings.lastWritingDate == today,
      );
    } else {
      await NotificationService.cancel(12);
    }
    if (settings.studyReminder) {
      await NotificationService.scheduleDaily(
        13,
        '错词在等你',
        '花 10 分钟，把今天的错词过一遍？',
        settings.studyMinutes,
        skipToday: settings.lastStudyDate == today,
      );
    } else {
      await NotificationService.cancel(13);
    }
    if (settings.externalReminder) {
      await NotificationService.scheduleDaily(
        14,
        '今天的外刊',
        '还没看外刊？读一篇只要几分钟。',
        settings.externalMinutes,
        skipToday: settings.lastExternalDate == today,
      );
    } else {
      await NotificationService.cancel(14);
    }
  }

  bool _isLocalToday(DateTime? value, DateTime now) {
    if (value == null) return false;
    final local = value.toLocal();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  /// 任务完成后记下「今天已做」，并把系统通知改排到明天，避免完成后还提醒。
  Future<void> _syncPushCompletion({bool reschedule = true}) async {
    final now = DateTime.now();
    final today = _dateKey(now);
    var settings = _pushSettings;
    var changed = false;
    void markDone(String lastDate, PushSettings Function(PushSettings) update) {
      if (lastDate == today) return;
      settings = update(settings);
      changed = true;
    }

    final studyDone = _summary != null && _summary!.isWordPlanFinished;
    if (studyDone) {
      markDone(
        settings.lastStudyDate,
        (value) => value.copyWith(lastStudyDate: today),
      );
    }
    if (_isLocalToday(_article?.createdAt, now)) {
      markDone(
        settings.lastReadingDate,
        (value) => value.copyWith(lastReadingDate: today),
      );
    }
    if (_isLocalToday(_writingLesson?.createdAt, now)) {
      markDone(
        settings.lastWritingDate,
        (value) => value.copyWith(lastWritingDate: today),
      );
    }
    final externalDone = _externalPosts.any(
      (post) => _isLocalToday(post.readAt, now),
    );
    if (externalDone) {
      markDone(
        settings.lastExternalDate,
        (value) => value.copyWith(lastExternalDate: today),
      );
    }
    if (!changed) return;
    _pushSettings = settings;
    await PushPreferences.save(settings);
    if (reschedule) await _applyNotificationSchedule(settings);
  }

  /// 每分钟调用一次：到点自动生成、弹系统通知和 App 内提示。
  Future<void> checkDailyPush() async {
    if (_checkingPush || _initializing) return;
    _checkingPush = true;
    try {
      final now = DateTime.now();
      final today = _dateKey(now);
      final minutes = now.hour * 60 + now.minute;
      var settings = _pushSettings;
      final messages = <String>[];

      if (minutes >= settings.readingMinutes &&
          settings.lastReadingDate != today) {
        final alreadyDone = _isLocalToday(_article?.createdAt, now);
        if (!alreadyDone) {
          final config = _aiConfig ?? await AiConfig.load();
          final canGenerate =
              settings.autoGenerate &&
              Platform.isWindows &&
              config.isReadingUsable;
          if (canGenerate) {
            try {
              if (!_createdToday(_article?.createdAt, now)) {
                await generateArticle(ExerciseType.reading);
                messages.add('今天的阅读已经准备好了');
              }
            } catch (error) {
              debugPrint('自动生成阅读失败：$error');
            }
          } else if (settings.readingReminder) {
            messages.add('今天还没做阅读，来一篇？');
          }
        }
        settings = settings.copyWith(lastReadingDate: today);
      }

      if (minutes >= settings.writingMinutes &&
          settings.lastWritingDate != today) {
        final alreadyDone = _isLocalToday(_writingLesson?.createdAt, now);
        if (!alreadyDone) {
          final config = _aiConfig ?? await AiConfig.load();
          final canGenerate =
              settings.autoGenerate &&
              Platform.isWindows &&
              config.isWritingUsable;
          if (canGenerate) {
            try {
              if (!_createdToday(_writingLesson?.createdAt, now)) {
                await generateWriting();
                messages.add('今天的写作素材已经准备好了');
              }
            } catch (error) {
              debugPrint('自动生成写作失败：$error');
            }
          } else if (settings.writingReminder) {
            messages.add('今天的写作素材可以生成了，来看看？');
          }
        }
        settings = settings.copyWith(lastWritingDate: today);
      }

      if (settings.studyReminder &&
          minutes >= settings.studyMinutes &&
          settings.lastStudyDate != today) {
        final summary = await _repository.getTodaySummary();
        if (summary.plannedWords > 0) {
          messages.add('错词在等你，花 10 分钟过一遍？');
        }
        settings = settings.copyWith(lastStudyDate: today);
      }

      if (settings.externalReminder &&
          minutes >= settings.externalMinutes &&
          settings.lastExternalDate != today) {
        final readToday = _externalPosts.any(
          (post) => _isLocalToday(post.readAt, now),
        );
        if (!readToday) messages.add('今天的外刊还没看，来读一篇？');
        settings = settings.copyWith(lastExternalDate: today);
      }

      if (settings.systemNotify && messages.isNotEmpty) {
        await NotificationService.show('温故', messages.join('；'));
      }

      if (messages.isNotEmpty) {
        _reminderMessage = messages.join('\n');
      }
      _pushSettings = settings;
      await PushPreferences.save(settings);
      notifyListeners();
    } finally {
      _checkingPush = false;
    }
  }

  void dismissReminder() {
    if (_reminderMessage == null) return;
    _reminderMessage = null;
    notifyListeners();
  }

  static String _dateKey(DateTime value) =>
      '${value.year}-${value.month}-${value.day}';

  bool _createdToday(DateTime? createdAt, DateTime now) {
    if (createdAt == null) return false;
    final local = createdAt.toLocal();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  Future<void> setReviewKeys(ReviewKeys keys) async {
    _reviewKeys = keys;
    notifyListeners();
    await ReviewKeyPreferences.save(keys);
  }

  Future<void> setTextScale(double value) async {
    final clamped = value.clamp(
      DisplayPreferences.minTextScale,
      DisplayPreferences.maxTextScale,
    );
    if ((_textScale - clamped).abs() < 0.001) return;
    _textScale = clamped;
    notifyListeners();
    await DisplayPreferences.saveTextScale(clamped);
  }

  Future<void> setNavOrder(List<NavSection> order) async {
    final normalized = NavSection.normalize(order);
    var same = normalized.length == _navOrder.length;
    if (same) {
      for (var index = 0; index < normalized.length; index++) {
        if (normalized[index] != _navOrder[index]) {
          same = false;
          break;
        }
      }
    }
    if (same) return;
    _navOrder = normalized;
    notifyListeners();
    await NavPreferences.save(normalized);
  }

  Future<void> setAutoSpeak(bool value) async {
    if (_autoSpeak == value) return;
    _autoSpeak = value;
    notifyListeners();
    await ReviewPreferences.saveAutoSpeak(value);
  }

  Future<void> setAutoAddFavoriteWordToReview(bool value) async {
    if (_autoAddFavoriteWordToReview == value) return;
    _autoAddFavoriteWordToReview = value;
    notifyListeners();
    await FavoriteWordPreferences.saveAutoReview(value);
  }

  /// 切换主题：温故（浅）或 WooGood（深），立即生效并记住选择。
  /// 注意：主题不再影响桌面图标。
  Future<void> setTheme(String id) async {
    if (_themeId == id) return;
    _themeId = id;
    notifyListeners();
    await ThemeStore.save(id);
  }

  AiConfig? get aiConfig => _aiConfig;
  ReadingArticle? get article => _article;
  List<ReadingArticle> get recentArticles => _recentArticles;
  WritingLesson? get writingLesson => _writingLesson;
  List<WritingLesson> get writingHistory => _writingHistory;
  bool get generatingWriting => _generatingWriting;

  /// 今日计划完成后，是否正在「再背一组」。
  bool get extraRound => _extraRound;

  /// 取下一组单词。返回 false 表示没有更多可背的词。
  Future<bool> startExtraRound() async {
    _extraRound = true;
    final card = await _repository.getNextReviewCard(ignoreDailyLimit: true);
    _currentCard = card;
    notifyListeners();
    return card != null;
  }

  List<FavoriteItem> get favorites => _favorites;
  bool isFavorite(FavoriteKind kind, String refId) =>
      _favoriteKeys.contains('${kind.id}:$refId');

  FavoriteItem? _favoriteWordByTitle(String title) {
    final normalized = normalizeWord(title);
    if (normalized.isEmpty) return null;
    for (final item in _favorites) {
      if (item.kind == FavoriteKind.word &&
          normalizeWord(item.title) == normalized) {
        return item;
      }
    }
    return null;
  }

  /// 单词收藏按单词文本统一判断，来源不同（词典/词库）也算同一个词。
  bool isFavoriteDraft(FavoriteDraft draft) {
    if (draft.kind == FavoriteKind.word) {
      return _favoriteWordByTitle(draft.title) != null ||
          isFavorite(draft.kind, draft.refId);
    }
    return isFavorite(draft.kind, draft.refId);
  }

  /// 查词页：这个词是否已经在收藏夹里。
  bool isWordFavorited(String word) => _favoriteWordByTitle(word) != null;

  /// 查词页：这个词是否已经加入本地词库/复习队列。
  Future<bool> isWordInLibrary(String word) async {
    return await _repository.findWordByText(word) != null;
  }
  String? get errorMessage => _errorMessage;
  String? get syncMessage => _syncMessage;
  DateTime? get lastSyncAt => _lastSyncAt;
  StudySetting? get settings => _settings;
  TodaySummary? get summary => _summary;
  StatisticsData? get statistics => _statistics;
  ReviewCardData? get currentCard => _currentCard;
  List<WordListItem> get words => _words;
  String get searchQuery => _searchQuery;

  Future<void> initialize() async {
    _initializing = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _themeId = await ThemeStore.load();
      _autoSpeak = await ReviewPreferences.loadAutoSpeak();
      _autoAddFavoriteWordToReview =
          await FavoriteWordPreferences.loadAutoReview();
      await _loadForumTopicPrefs();
      _navOrder = await NavPreferences.load();
      _textScale = await DisplayPreferences.loadTextScale();
      _reviewKeys = await ReviewKeyPreferences.load();
      _examLevel = await ExamLevelPreferences.load();
      _pushSettings = await PushPreferences.load();
      _externalPosts = await _dailyPosts.recent();
      await _loadActivity();
      unawaited(loadAppConfig());
      if (!await _repository.hasUsageData()) {
        await _repository.backfillUsage();
      }
      await refresh();
      await _syncPushCompletion(reschedule: false);
      await _applyNotificationSchedule(_pushSettings);
    } catch (error) {
      _errorMessage = '应用初始化失败：$error';
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await _repository.backfillPronunciationUrls();
    _settings = await _repository.getSettings();
    _summary = await _repository.getTodaySummary();
    _statistics = await _repository.getStatistics();
    _currentCard = await _repository.getNextReviewCard(
      ignoreDailyLimit: _extraRound,
    );
    _words = await _repository.listWords(query: _searchQuery);
    _usageDays = await _repository.usageDays();
    await _refreshReading();
    await _refreshFavorites();
    await _syncPushCompletion();
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _refreshFavorites() async {
    _favorites = await _favoritesRepo.list();
    _favoriteKeys = {for (final item in _favorites) item.key};
  }

  /// 切换收藏状态，返回 true 表示现在已收藏。
  Future<bool> toggleFavorite(FavoriteDraft draft) async {
    if (draft.kind == FavoriteKind.word) {
      final existing = _favoriteWordByTitle(draft.title);
      if (existing != null &&
          !(_favoriteKeys.contains('${draft.kind.id}:${draft.refId}') &&
              existing.refId == draft.refId)) {
        await _favoritesRepo.remove(existing.id);
        await _refreshFavorites();
        notifyListeners();
        return false;
      }
    }
    final added = await _favoritesRepo.toggle(draft);
    await _refreshFavorites();
    notifyListeners();
    return added;
  }

  Future<void> removeFavorite(String id) async {
    await _favoritesRepo.remove(id);
    await _refreshFavorites();
    notifyListeners();
  }

  Future<void> removeFavorites(Iterable<String> ids) async {
    for (final id in ids) {
      await _favoritesRepo.remove(id);
    }
    await _refreshFavorites();
    notifyListeners();
  }

  Future<void> updateFavoriteNote(String id, String note) async {
    await _favoritesRepo.updateNote(id, note);
    await _refreshFavorites();
    notifyListeners();
  }

  // ------------------------------------------------------------- 回收站

  /// 软删除错词：复习进度、收藏、批注都还在，30 天内可恢复。
  Future<void> deleteWords(Iterable<String> ids) async {
    final list = ids.toList(growable: false);
    if (list.isEmpty) return;
    await _repository.deleteWords(list);
    await refresh();
  }

  Future<void> restoreWord(String id) async {
    await _repository.restoreWord(id);
    await refresh();
  }

  Future<List<WordListItem>> recycleWords() => _repository.deletedWords();

  Future<List<FavoriteItem>> recycleFavorites() => _favoritesRepo.deleted();

  Future<void> restoreFavorite(String id) async {
    await _favoritesRepo.restore(id);
    await _refreshFavorites();
    await refresh();
  }

  /// 彻底删除错词：云端行 + 删除记录 + 本机行，三处一起清。
  Future<void> purgeWord(String id) async {
    final sync = _sync;
    if (sync != null && sync.isSignedIn) {
      try {
        await sync.deleteRowForever('words', id);
      } catch (error) {
        throw GenerationException('彻底删除要先联网，稍后再试？');
      }
    }
    await _repository.hardDeleteWord(id);
    await refresh();
  }

  Future<void> purgeFavorite(String id) async {
    final sync = _sync;
    if (sync != null && sync.isSignedIn) {
      try {
        await sync.deleteRowForever('favorites', id);
      } catch (error) {
        throw GenerationException('彻底删除要先联网，稍后再试？');
      }
    }
    await _favoritesRepo.hardDelete(id);
    await _refreshFavorites();
    await refresh();
  }

  Future<void> _refreshReading() async {
    _aiConfig = await AiConfig.load();
    _aiUsageToday = await AiConfig.usageToday();
    _aiWritingUsageToday = await AiConfig.usageToday(kind: 'writing');
    _article = await _reading.latestArticle();
    _recentArticles = await _reading.recentArticles(limit: 7);
    _writingLesson = await _writing.latest();
    _writingHistory = await _writing.recent(limit: 7);
    await _syncPushCompletion();
  }

  // ------------------------------------------------------------- 批注与收藏

  Future<List<AnnotationItem>> annotationsFor(String refType, String refId) {
    return _annotations.list(refType, refId);
  }

  Future<void> addAnnotation({
    required String refType,
    required String refId,
    required int start,
    required int end,
    required String text,
    required AnnotationStyle style,
  }) {
    return _annotations.add(
      refType: refType,
      refId: refId,
      start: start,
      end: end,
      text: text,
      style: style,
    );
  }

  Future<void> removeAnnotation(String id) => _annotations.remove(id);

  Future<void> removeAnnotationsInRange(
    String refType,
    String refId,
    int start,
    int end,
  ) {
    return _annotations.removeOverlapping(refType, refId, start, end);
  }

  /// 阅读/外刊/范文里收藏单词：统一进单词收藏夹；
  /// 如果设置里开了「自动加入复习队列」才同时建卡片进入复习。
  Future<Word?> collectWord(
    String text, {
    String meaning = '',
    String sourceTitle = '',
  }) async {
    return _runBusy(() async {
      final display = text.trim();
      if (display.isEmpty) return null;
      final normalized = normalizeWord(display);
      if (normalized.isEmpty) return null;
      Word? word;
      if (_autoAddFavoriteWordToReview) {
        word = await _repository.addCollectedWord(
          display,
          meaning: meaning,
          note: '来自阅读/范文',
        );
        if (word != null) {
          final config = _aiConfig ?? await AiConfig.load();
          if (config.isEnrichUsable &&
              (word.phonetic.isEmpty || word.translation.isEmpty)) {
            final enriched = await WordEnricher(
              config: config,
            ).enrich(word.word);
            if (enriched != null) {
              await _repository.updateWordDetails(
                word.id,
                phonetic: word.phonetic.isEmpty ? enriched.phonetic : '',
                translation: word.translation.isEmpty ? enriched.meaning : '',
              );
              word = await _repository.findWordByText(display) ?? word;
            }
          }
        }
      } else {
        word = await _repository.findWordByText(display);
      }

      if (word != null) {
        await _favoritesRepo.add(
          FavoriteDraft(
            kind: FavoriteKind.word,
            refId: word.id,
            title: word.word,
            subtitle: word.phoneticUk.isNotEmpty
                ? word.phoneticUk
                : word.phonetic,
            content: meaning.trim().isNotEmpty
                ? meaning.trim()
                : word.translation,
            extra: {'source': 'collected'},
          ),
        );
      } else {
        final entry = await lookupOffline(display);
        await _favoritesRepo.add(
          FavoriteDraft(
            kind: FavoriteKind.word,
            refId: 'dict:$normalized',
            title: entry?.word ?? display,
            subtitle: entry?.phonetic ?? '',
            content: meaning.trim().isNotEmpty
                ? meaning.trim()
                : (entry?.translation ?? ''),
            extra: {
              'source': 'collected',
              if (entry != null) 'word': entry.word,
              if (entry != null && entry.definition.isNotEmpty)
                'definition': entry.definition,
              if (entry != null && entry.tags.isNotEmpty) 'tags': entry.tags,
              if (entry != null && entry.exchange.isNotEmpty)
                'exchange': entry.exchange,
            },
          ),
        );
      }
      await refresh();
      return word;
    });
  }

  /// 查词页：按单词文本切换收藏（只进收藏夹，不进复习队列）。
  Future<bool> toggleDictionaryWordFavorite(DictionaryEntry entry) async {
    final existing = _favoriteWordByTitle(entry.word);
    if (existing != null) {
      await removeFavorite(existing.id);
      return false;
    }
    final local = await _repository.findWordByText(entry.word);
    final normalized = normalizeWord(entry.word);
    return toggleFavorite(
      FavoriteDraft(
        kind: FavoriteKind.word,
        refId: local?.id ?? 'dict:$normalized',
        title: local?.word ?? entry.word,
        subtitle: local != null &&
                (local.phoneticUk.isNotEmpty || local.phonetic.isNotEmpty)
            ? (local.phoneticUk.isNotEmpty
                  ? local.phoneticUk
                  : local.phonetic)
            : entry.phonetic,
        content: entry.translation.trim().isNotEmpty
            ? entry.translation.trim()
            : (local?.translation ?? entry.definition),
        extra: {
          'source': 'dictionary',
          'word': entry.word,
          if (entry.definition.isNotEmpty) 'definition': entry.definition,
          if (entry.tags.isNotEmpty) 'tags': entry.tags,
          if (entry.exchange.isNotEmpty) 'exchange': entry.exchange,
        },
      ),
    );
  }

  /// 查词页：把词典里的词加入词库/复习队列。
  Future<Word?> addDictionaryWordToReview(DictionaryEntry entry) async {
    return addWord(entry.word);
  }

  /// 收藏页：把一个或一批收藏的单词手动加入复习队列。
  Future<({int added, int already, int skipped})>
  addFavoriteWordsToReview(Iterable<FavoriteItem> items) async {
    return _runBusy(() async {
      var added = 0;
      var already = 0;
      var skipped = 0;
      for (final item in items) {
        if (item.kind != FavoriteKind.word) continue;
        final existing = await _repository.findWordByText(item.title);
        if (existing != null) {
          already++;
          continue;
        }
        final note = (item.extra['note'] ?? '').toString();
        final created = await _repository.addManualWord(
          item.title,
          note: note,
        );
        if (created == null) {
          skipped++;
        } else {
          added++;
        }
      }
      await refresh();
      return (added: added, already: already, skipped: skipped);
    });
  }

  /// 旧外刊收藏没有保存翻译时，如果本机还缓存着这篇外刊就自动补全快照。
  Future<void> ensureExternalFavoriteTranslation(FavoriteItem item) async {
    if ((item.extra['source'] ?? '').toString() != 'external') return;
    final existingTranslations = item.extra['translations'];
    if (existingTranslations is List && existingTranslations.isNotEmpty) {
      return;
    }
    final post = await _dailyPosts.byId(item.refId);
    if (post == null) return;
    final extras = parseArticleBody(post.body);
    if (extras.translations.isEmpty) return;
    await _favoritesRepo.add(
      FavoriteDraft(
        kind: item.kind,
        refId: item.refId,
        title: item.title,
        subtitle: item.subtitle,
        content: extras.body,
        extra: {
          ...item.extra,
          'source': 'external',
          'day': post.day,
          'translations': List<String>.from(extras.translations),
        },
      ),
    );
    await _refreshFavorites();
    notifyListeners();
  }

  /// 收藏一整句话，永久保存快照。
  Future<void> collectSentence({
    required String text,
    required String sourceTitle,
    required String refType,
    required String refId,
    required int start,
    required int end,
  }) async {
    await _favoritesRepo.add(
      FavoriteDraft(
        kind: FavoriteKind.sentence,
        refId: '$refType:$refId:$start:$end',
        title: text,
        subtitle: sourceTitle,
        content: text,
        extra: {'source': refType, 'refId': refId, 'start': start, 'end': end},
      ),
    );
    await _refreshFavorites();
    notifyListeners();
  }

  /// 生成一份写作素材。
  Future<WritingLesson> generateWriting() async {
    final config = _aiConfig ?? await AiConfig.load();
    _generatingWriting = true;
    notifyListeners();
    try {
      final generator = WritingGenerator(
        repository: _writing,
        config: config,
        level: _examLevel,
      );
      final lesson = await generator.generate();
      await _refreshReading();
      return lesson;
    } finally {
      _generatingWriting = false;
      notifyListeners();
    }
  }

  Future<void> openWriting(WritingLesson lesson) async {
    _writingLesson = lesson;
    notifyListeners();
  }

  /// 切换到历史文章。
  Future<void> openArticle(ReadingArticle article) async {
    _article = article;
    notifyListeners();
  }

  /// 生成一篇练习。哪台设备填了 AI Key 就能生成，Key 只存在那台设备上。
  Future<ReadingArticle> generateArticle(ExerciseType type) async {
    final config = _aiConfig ?? await AiConfig.load();
    _generatingArticle = true;
    notifyListeners();
    try {
      final generator = ReadingGenerator(
        database: _database,
        repository: _reading,
        config: config,
        type: type,
        level: _examLevel,
      );
      final article = await generator.generate();
      _article = article;
      await _refreshReading();
      _article = article;
      return article;
    } finally {
      _generatingArticle = false;
      notifyListeners();
    }
  }

  Future<ReadingResult> submitReading({
    required ReadingArticle article,
    required List<int> answers,
    required int durationMs,
  }) async {
    var correct = 0;
    for (var index = 0; index < article.questions.length; index++) {
      if (index < answers.length &&
          answers[index] == article.questions[index].answerIndex) {
        correct++;
      }
    }
    await _reading.saveAttempt(
      articleId: article.id,
      answers: answers,
      correct: correct,
      total: article.questions.length,
      durationMs: durationMs,
    );
    return ReadingResult(
      correct: correct,
      total: article.questions.length,
      answers: answers,
    );
  }

  /// 取这篇文章最近一次提交的作答，用于重开页面时恢复。
  Future<ReadingAttemptRecord?> latestReadingAttempt(String articleId) {
    return _reading.latestAttempt(articleId);
  }

  // ---------------------------------------------------------------------------
  // 免费积分（服务端 Edge Function 代理，Key 不出现在客户端）
  //
  // 规则：每天首次打开 +20，使用满 15 分钟 +10；
  // 阅读/写作 5 分，补词按词 1 分，翻译每篇 1 分；
  // 所有用户当天合计最多 300 分；发布者不扣分。
  // ---------------------------------------------------------------------------

  FreeCreditState? get freeCredits => _freeCredits;

  /// 免费积分是否还有余额（发布者视为不限）。
  bool get hasFreeCredits =>
      signedIn &&
      (_freeCredits?.unlimited ?? false || (_freeCredits?.credits ?? 0) > 0);

  int get freeCreditBalance => _freeCredits?.credits ?? 0;

  /// 今天已累计的使用秒数，用于「满 15 分钟 +10」的展示。
  int get activeSecondsToday => _activeSeconds;

  /// 服务端在积分响应里顺带返回当前积分配置，保证电池文案及时跟着变。
  void _applyCreditConfig(Object? data) {
    if (data is! Map) return;
    final dailyBase = data['dailyBase'];
    final activeBonus = data['activeBonus'];
    final globalCap = data['globalCap'];
    final feedbackBonus = data['feedbackBonus'];
    final batteryCap = data['batteryCap'];
    final firstPostBonus = data['firstPostBonus'];
    final interactionBonus = data['interactionBonus'];
    final interactionDailyLimit = data['interactionDailyLimit'];
    if (dailyBase is! num &&
        activeBonus is! num &&
        globalCap is! num &&
        feedbackBonus is! num &&
        batteryCap is! num &&
        firstPostBonus is! num &&
        interactionBonus is! num &&
        interactionDailyLimit is! num) {
      return;
    }
    _appConfig = _appConfig.copyWith(
      dailyBase: dailyBase is num ? dailyBase.toInt() : null,
      activeBonus: activeBonus is num ? activeBonus.toInt() : null,
      globalCap: globalCap is num ? globalCap.toInt() : null,
      feedbackBonus: feedbackBonus is num ? feedbackBonus.toInt() : null,
      batteryCap: batteryCap is num ? batteryCap.toInt() : null,
      firstPostBonus: firstPostBonus is num ? firstPostBonus.toInt() : null,
      interactionBonus: interactionBonus is num ? interactionBonus.toInt() : null,
      interactionDailyLimit: interactionDailyLimit is num
          ? interactionDailyLimit.toInt()
          : null,
    );
  }

  Future<FreeCreditState?> refreshFreeCredits() async {
    if (!signedIn) {
      _freeCredits = null;
      notifyListeners();
      return null;
    }
    try {
      await CloudConfig.initializeClient();
      final response = await CloudConfig.client.functions.invoke(
        'free-generate',
        body: {'action': 'status'},
      );
      _applyCreditConfig(response.data);
      final state = FreeCreditState.fromJson(response.data);
      if (state != null) {
        _freeCredits = state;
        notifyListeners();
      }
      return state;
    } catch (error) {
      debugPrint('读取免费积分失败：$error');
      return null;
    }
  }

  /// 每分钟累加一次在线时长；满 15 分钟时向服务端领一次活跃奖励。
  Future<void> _tickActivity() async {
    if (!_appActive) return;
    final now = DateTime.now();
    final today = _dateKey(now);
    _usageTick++;

    // 各栏目的使用时长：只记单词 / 练习 / 外刊 / 回声。
    if (_usageSection.isNotEmpty) {
      try {
        await _repository.addUsage(
          StudyRepository.usageDayKey(now),
          _usageSection,
          15,
        );
      } catch (error) {
        debugPrint('记录使用时长失败：$error');
      }
    }

    if (signedIn) {
      if (_activeDate != today) {
        _activeDate = today;
        _activeSeconds = 0;
        _activeBonusClaimed = false;
      }
      _activeSeconds += 15;
      if (_activeSeconds % 60 == 0) {
        await _saveActivity();
      }
      if (!_activeBonusClaimed &&
          _activeSeconds >= FreeCreditRules.activeSeconds) {
        await _claimActiveBonus();
      }
    }

    if (_usageTick % 4 == 0) notifyListeners();
  }

  Future<void> _claimActiveBonus() async {
    if (!signedIn) return;
    try {
      await CloudConfig.initializeClient();
      final response = await CloudConfig.client.functions.invoke(
        'free-generate',
        body: {'action': 'active', 'seconds': _activeSeconds},
      );
      final data = response.data;
      _applyCreditConfig(data);
      final state = FreeCreditState.fromJson(data);
      if (state != null) _freeCredits = state;
      _activeBonusClaimed = true;
      await _saveActivity();
      notifyListeners();
    } catch (error) {
      debugPrint('领取活跃奖励失败：$error');
    }
  }

  Future<void> _saveActivity() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('free_active_date', _activeDate);
    await prefs.setInt('free_active_seconds', _activeSeconds);
    await prefs.setBool('free_active_bonus', _activeBonusClaimed);
  }

  Future<void> _loadActivity() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateKey(DateTime.now());
    final stored = prefs.getString('free_active_date') ?? '';
    if (stored == today) {
      _activeDate = stored;
      _activeSeconds = prefs.getInt('free_active_seconds') ?? 0;
      _activeBonusClaimed = prefs.getBool('free_active_bonus') ?? false;
    } else {
      _activeDate = today;
      _activeSeconds = 0;
      _activeBonusClaimed = false;
      await _saveActivity();
    }
  }

  /// 由外层会话在界面启动后调用；只统计前台在线时长。
  void startActivityTracking() {
    _activityTimer?.cancel();
    _activityTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => unawaited(_tickActivity()),
    );
  }

  /// 前台每 10 分钟自动同步一次。
  void startAutoSync() {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = Timer.periodic(
      const Duration(minutes: 10),
      (_) => unawaited(autoSync()),
    );
  }

  /// 当前停在哪个栏目，用于统计每日使用时长。
  void setUsageSection(NavSection section) {
    _usageSection = switch (section) {
      NavSection.words => 'words',
      NavSection.practice => 'practice',
      NavSection.external => 'external',
      NavSection.forum => 'forum',
      _ => '',
    };
  }

  /// App 是否在前台；退到后台时不累计时长。
  void setAppActive(bool active) {
    _appActive = active;
  }

  /// 进入设置等不参与统计的页面时停掉计时。
  void stopUsageSection() {
    _usageSection = '';
  }

  List<DailyUsageEntry> get usageDays => _usageDays;

  Future<void> refreshUsage() async {
    _usageDays = await _repository.usageDays();
    notifyListeners();
  }

  Future<String> _invokeFree(
    String kind,
    String systemPrompt,
    String userPrompt, {
    int units = 1,
    bool deferCharge = false,
  }) async {
    if (!signedIn) {
      throw FreeCreditsUnavailable('免费积分要先登录（设置 → 同步与账号）。');
    }
    await CloudConfig.initializeClient();
    late final FunctionResponse response;
    try {
      response = await CloudConfig.client.functions.invoke(
        'free-generate',
        body: {
          'action': 'generate',
          'kind': kind,
          'units': units,
          'systemPrompt': systemPrompt,
          'userPrompt': userPrompt,
          'deferCharge': deferCharge,
        },
      );
    } on FunctionException catch (error) {
      // 网关或函数返回非 2xx 时，supabase 会抛异常；尽量把里面的错误读出来。
      final details = error.details;
      if (details is Map && details['error'] != null) {
        final code = details['code']?.toString() ?? '';
        final exhausted = code == 'credits_exhausted' || code == 'daily_cap';
        throw FreeCreditsUnavailable(
          details['error'].toString(),
          exhausted: exhausted,
        );
      }
      if (error.status == 0) {
        throw FreeCreditsUnavailable('网络好像断了一下，再试一次？');
      }
      throw FreeCreditsUnavailable(
        '免费生成暂时不可用（${error.status}），稍后再试？',
      );
    }
    final data = response.data;
    if (data is Map) {
      _applyCreditConfig(data);
      final state = FreeCreditState.fromJson(data);
      if (state != null) {
        _freeCredits = state;
        notifyListeners();
      }
      final error = data['error'];
      if (error != null) {
        final code = data['code']?.toString() ?? '';
        final exhausted = code == 'credits_exhausted' || code == 'daily_cap';
        throw FreeCreditsUnavailable(error.toString(), exhausted: exhausted);
      }
      final content = data['content'];
      if (content is String && content.trim().isNotEmpty) return content;
    }
    throw GenerationException('免费生成没成功（HTTP ${response.status}），稍后再试？');
  }

  /// 还有免费积分时先扣积分，不足再回落到自己的 Key。
  bool get freeGenerationAvailable => signedIn;

  /// 把本机的 AI 连接信息写到云端，供 Edge Function 生成免费额度内容。
  /// 表有 RLS：只有发布者账号能读写。
  Future<void> syncAiConfigToServer(AiConfig config) async {
    if (!signedIn) {
      throw GenerationException('先登录账号再同步 AI 配置。');
    }
    await CloudConfig.initializeClient();
    await CloudConfig.client.from('app_secrets').upsert({
      'id': 'ai',
      'base_url': config.baseUrl.trim(),
      'api_key': config.apiKey.trim(),
      'model': config.model.trim(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<ReadingArticle> freeGenerateArticle(ExerciseType type) async {
    final generator = ReadingGenerator(
      database: _database,
      repository: _reading,
      config: AiConfig(),
      type: type,
      level: _examLevel,
    );
    _generatingArticle = true;
    notifyListeners();
    try {
      final credits = _freeCredits;
      if (credits != null &&
          !credits.unlimited &&
          credits.credits < FreeCreditRules.readingCost) {
        throw FreeCreditsUnavailable(
          '今天的免费积分用完了（阅读一次 5 分，每天 0 点恢复）。',
          exhausted: true,
        );
      }

      // 第一步：文章 + 逐段翻译。
      final articlePayload = await _invokeFreeJson(
        'reading',
        generator.buildArticleSystemPrompt,
        generator.buildArticleUserPrompt,
        generator.parseArticle,
        deferCharge: true,
      );

      // 第二步：题目 + 解析（完形 10+10、选词 5+5 分批，避免超时和数错）。
      final questions = <dynamic>[];
      final usedAnswers = <int>{};
      for (final (start, count) in _questionChunks(
        type,
        generator.expectedQuestionCount,
      )) {
        final chunk = await _invokeFreeJson<List<dynamic>>(
          'reading_questions',
          () => generator.buildQuestionsSystemPrompt(
            start: start,
            count: count,
            usedAnswers: usedAnswers,
          ),
          () => generator.buildQuestionsUserPrompt(
            articlePayload,
            start: start,
            count: count,
          ),
          (raw) => generator.parseQuestions(raw, expectedCount: count),
          deferCharge: true,
        );
        questions.addAll(chunk);
        if (type == ExerciseType.bankedCloze ||
            type == ExerciseType.matching) {
          for (final item in chunk) {
            if (item is Map && item['answer'] is int) {
              usedAnswers.add(item['answer'] as int);
            }
          }
        }
      }

      // 校验通过并入库后才扣分，失败不扣积分。
      final article = await generator.persistSplit(articlePayload, questions);
      try {
        await _chargeFree('reading');
      } catch (error) {
        debugPrint('扣积分失败：$error');
      }
      _article = article;
      await _refreshReading();
      _article = article;
      return _article ?? article;
    } catch (error) {
      _throwFriendlyFree(error);
    } finally {
      _generatingArticle = false;
      notifyListeners();
    }
  }

  List<(int, int)> _questionChunks(ExerciseType type, int total) {
    return switch (type) {
      ExerciseType.cloze => const [(0, 10), (10, 10)],
      ExerciseType.bankedCloze => const [(0, 5), (5, 5)],
      _ => [(0, total)],
    };
  }

  /// 调免费生成并解析；解析失败时把「只输出 JSON」再交代一次后重试。
  Future<T> _invokeFreeJson<T>(
    String kind,
    String Function() system,
    String Function() user,
    T Function(String) parse, {
    bool deferCharge = false,
  }) async {
    var content = await _invokeFree(
      kind,
      system(),
      user(),
      deferCharge: deferCharge,
    );
    try {
      return parse(content);
    } on GenerationException {
      content = await _invokeFree(
        kind,
        '${system()}\n上一次输出不是合法 JSON。请只输出合法 JSON，不要解释。',
        user(),
        deferCharge: deferCharge,
      );
      return parse(content);
    }
  }

  /// 两部分都成功后再扣分，避免生成失败也扣积分。
  Future<void> _chargeFree(String kind, {int units = 1}) async {
    if (!signedIn) return;
    await CloudConfig.initializeClient();
    late final FunctionResponse response;
    try {
      response = await CloudConfig.client.functions.invoke(
        'free-generate',
        body: {'action': 'charge', 'kind': kind, 'units': units},
      );
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] != null) {
        throw FreeCreditsUnavailable(details['error'].toString());
      }
      throw FreeCreditsUnavailable('扣积分时连不上服务器，稍后再试？');
    }
    final data = response.data;
    if (data is Map) {
      _applyCreditConfig(data);
      final state = FreeCreditState.fromJson(data);
      if (state != null) {
        _freeCredits = state;
        notifyListeners();
      }
      final error = data['error'];
      if (error != null) {
        throw FreeCreditsUnavailable(error.toString());
      }
    }
  }

  GenerationException _friendlyFreeError(Object error) {
    if (error is GenerationException) return error;
    final text = error.toString();
    if (text.contains('FunctionsFetchException') ||
        text.contains('connection abort') ||
        text.contains('ClientException') ||
        text.contains('SocketException')) {
      return GenerationException('网络好像断了一下，再试一次？');
    }
    return GenerationException(text);
  }

  /// 免费积分不可用时抛出原始异常（区分“额度用完”和“网络失败”）。
  Never _throwFriendlyFree(Object error) {
    if (error is FreeCreditsUnavailable) throw error;
    throw _friendlyFreeError(error);
  }

  /// 先试免费积分，额度用完再回落到自己的 Key。
  Future<T> _freeFirst<T>({
    required Future<T> Function() free,
    required Future<T> Function() own,
    required bool ownUsable,
    required String noCreditHint,
  }) async {
    if (signedIn) {
      try {
        return await free();
      } on FreeCreditsUnavailable catch (error) {
        if (!error.exhausted) rethrow;
        if (!ownUsable) {
          throw GenerationException('$noCreditHint\n${error.message}');
        }
        return own();
      }
    }
    if (ownUsable) return own();
    throw GenerationException('$noCreditHint\n登录后每天有免费积分，或在设置里填自己的 AI Key。');
  }

  Future<WritingLesson> freeGenerateWriting() async {
    final generator = WritingGenerator(
      repository: _writing,
      config: AiConfig(),
      level: _examLevel,
    );
    _generatingWriting = true;
    notifyListeners();
    try {
      final content = await _invokeFree(
        'writing',
        generator.buildSystemPrompt(),
        generator.buildUserPrompt(),
      );
      final lesson = await generator.persistContent(content);
      _writingLesson = lesson;
      await _refreshReading();
      _writingLesson = lesson;
      return lesson;
    } catch (error) {
      _throwFriendlyFree(error);
    } finally {
      _generatingWriting = false;
      notifyListeners();
    }
  }

  /// 生成一份写作素材：先扣免费积分，积分用完用自己的 Key。
  Future<WritingLesson> createWriting() async {
    final config = _aiConfig ?? await AiConfig.load();
    return _freeFirst(
      free: () => freeGenerateWriting(),
      own: () => generateWriting(),
      ownUsable: config.isWritingUsable,
      noCreditHint: '暂时不能生成写作素材。',
    );
  }

  /// 生成一篇练习：先扣免费积分，积分用完用自己的 Key。
  Future<ReadingArticle> createArticle(ExerciseType type) async {
    final config = _aiConfig ?? await AiConfig.load();
    return _freeFirst(
      free: () => freeGenerateArticle(type),
      own: () => generateArticle(type),
      ownUsable: config.isReadingUsable,
      noCreditHint: '暂时不能生成阅读题。',
    );
  }

  /// 给缺音标或释义的词批量补全，返回成功更新的词数。
  Future<int> fillMissingDefinitions({
    int limit = FreeCreditRules.maxEnrichBatch,
  }) async {
    final missing = _words
        .where(
          (item) => item.word.phonetic.isEmpty || item.word.translation.isEmpty,
        )
        .take(limit)
        .toList(growable: false);
    if (missing.isEmpty) return 0;

    const system =
        '你是考研英语词典编辑。为给定的英文单词列表补全音标和中文释义，'
        '输出 JSON：{"entries":[{"word":"单词","phonetic":"/.../",'
        '"translation":"1. 义项；2. 义项"}]}。'
        'phonetic 用国际音标并带斜杠，短语可以留空；'
        'translation 用简洁中文，最多 30 字，只输出 JSON，不要解释。';
    final prompt = missing.map((item) => item.word.word).join('\n');
    final config = _aiConfig ?? await AiConfig.load();

    final content = await _freeFirst(
      free: () => _invokeFree('enrich', system, prompt, units: missing.length),
      own: () async {
        final buffer = <Map<String, String>>[];
        for (final item in missing) {
          final enriched = await WordEnricher(config: config)
              .enrich(item.word.word);
          if (enriched == null) continue;
          buffer.add({
            'word': item.word.word,
            'phonetic': enriched.phonetic,
            'translation': enriched.meaning,
          });
        }
        await AiConfig.recordUsage(kind: 'enrich');
        return jsonEncode({'entries': buffer});
      },
      ownUsable: config.isEnrichUsable,
      noCreditHint: '暂时不能补全释义。',
    );

    final entries = _parseEnrichEntries(content);
    var updated = 0;
    for (final item in missing) {
      final entry = entries[item.word.word.trim().toLowerCase()];
      if (entry == null) continue;
      final phonetic = entry.$1;
      final translation = entry.$2;
      if (phonetic.isEmpty && translation.isEmpty) continue;
      await _repository.updateWordDetails(
        item.word.id,
        phonetic: item.word.phonetic.isEmpty ? phonetic : '',
        translation: item.word.translation.isEmpty ? translation : '',
      );
      updated++;
    }
    await refresh();
    return updated;
  }

  Map<String, (String, String)> _parseEnrichEntries(String raw) {
    final result = <String, (String, String)>{};
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start < 0 || end <= start) return result;
    Object? decoded;
    try {
      decoded = jsonDecode(raw.substring(start, end + 1));
    } catch (_) {
      return result;
    }
    if (decoded is! Map || decoded['entries'] is! List) return result;
    for (final item in decoded['entries'] as List) {
      if (item is! Map) continue;
      final word = (item['word'] ?? '').toString().trim().toLowerCase();
      if (word.isEmpty) continue;
      result[word] = (
        (item['phonetic'] ?? '').toString().trim(),
        (item['translation'] ?? '').toString().trim(),
      );
    }
    return result;
  }

  /// 注销账号：删除云端全部记录和账号本身，再切回游客库。
  Future<void> deleteAccount() async {
    if (!signedIn) {
      throw GenerationException('当前没有登录账号。');
    }
    await CloudConfig.initializeClient();
    final response = await CloudConfig.client.functions.invoke(
      'delete-account',
    );
    final data = response.data;
    if (data is Map && data['error'] != null) {
      throw GenerationException(data['error'].toString());
    }
    if (response.status != 200) {
      throw GenerationException('注销没成功（HTTP ${response.status}），稍后再试？');
    }

    await _database.wipeAll();
    try {
      await CloudConfig.client.auth.signOut();
    } catch (error) {
      debugPrint('清空登录状态失败：$error');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _sync = null;
    _article = null;
    _recentArticles = const [];
    _writingLesson = null;
    _writingHistory = const [];
    _favorites = const [];
    _favoriteKeys = const {};
    _externalPosts = const [];
    _words = const [];
    _summary = null;
    _statistics = null;
    _currentCard = null;
    _aiConfig = null;
    _freeCredits = null;
    _forumNickname = null;

    // 有外层会话时由它切回游客库并重建界面，否则就地重新初始化。
    final hook = onAuthChanged;
    if (hook != null) {
      await hook(false, null);
    } else {
      await initialize();
    }
  }

  /// 免费查词：离线词典没有时，先扣免费积分，再用自己的 Key。
  Future<DictionaryEntry?> freeLookupWord(String word) async {
    const system =
        '你是英汉词典编辑。为给定英文单词输出 JSON：'
        '{"phonetic":"/xxx/","translation":"1. 中文义项\\n2. 中文义项",'
        '"definition":"简短英文释义"}。只输出 JSON，不要解释。';
    final config = _aiConfig ?? await AiConfig.load();
    final content = await _freeFirst(
      free: () => _invokeFree('enrich', system, word),
      own: () async {
        final enriched = await WordEnricher(config: config).enrich(word);
        if (enriched == null) throw GenerationException('这次没查到，再试一次？');
        await AiConfig.recordUsage(kind: 'enrich');
        return jsonEncode({
          'phonetic': enriched.phonetic,
          'translation': enriched.meaning,
          'definition': '',
        });
      },
      ownUsable: config.isEnrichUsable,
      noCreditHint: '词典里没有这个词。',
    );
    final text = content.trim();
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw GenerationException('这次没查到，再试一次？');
    }
    final decoded = jsonDecode(text.substring(start, end + 1));
    if (decoded is! Map) throw GenerationException('这次没查到，再试一次？');
    return DictionaryEntry(
      word: word,
      phonetic: (decoded['phonetic'] ?? '').toString(),
      translation: (decoded['translation'] ?? '').toString(),
      definition: (decoded['definition'] ?? '').toString(),
      tags: '',
      collins: 0,
      oxford: 0,
      bnc: 0,
      frq: 0,
      exchange: '',
    );
  }

  /// 给旧文章补一份逐段中文翻译：先扣免费积分，积分用完用自己的 Key。
  Future<void> translateArticle(ReadingArticle article) async {
    final extras = parseArticleBody(article.body);
    if (extras.translations.isNotEmpty) return;

    final config = _aiConfig ?? await AiConfig.load();
    Future<List<String>> own() async {
      final result = await ArticleTranslator(config: config).translate(
        title: article.title,
        body: extras.body,
        paragraphs: splitParagraphs(extras.body).length,
      );
      await AiConfig.recordUsage();
      return result;
    }

    final translations = await _freeFirst(
      free: () => _freeTranslate(extras.body),
      own: own,
      ownUsable: config.isReadingUsable,
      noCreditHint: '暂时不能生成译文。',
    );
    await _saveTranslations(article, extras, translations);
  }

  Future<List<String>> _freeTranslate(String body) async {
    final paragraphs = splitParagraphs(body).length;
    final system =
        '你是英译中译者。把下面的英文逐段翻译成中文，严格保持 $paragraphs 段，'
        '输出 JSON：{"translations":["第 1 段中文","第 2 段中文"]}。'
        '只输出 JSON，不要解释，不要输出原文。';
    final content = await _invokeFree('translate', system, body);
    return _parseTranslations(content);
  }

  List<String> _parseTranslations(String raw) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start < 0 || end <= start) return const [];
    try {
      final decoded = jsonDecode(raw.substring(start, end + 1));
      if (decoded is Map && decoded['translations'] is List) {
        return [
          for (final item in decoded['translations'] as List)
            if (item is String && item.trim().isNotEmpty) item.trim(),
        ];
      }
    } catch (_) {}
    return const [];
  }

  Future<void> _saveTranslations(
    ReadingArticle article,
    ArticleBody extras,
    List<String> translations,
  ) async {
    if (translations.isEmpty) {
      throw GenerationException('这次没拿到译文，再试一次？');
    }
    final buffer = StringBuffer(extras.body);
    if (extras.bank.isNotEmpty) {
      buffer
        ..write(wordBankMarker)
        ..write(jsonEncode(extras.bank));
    }
    buffer
      ..write(translationMarker)
      ..write(jsonEncode(translations));

    await _reading.updateBody(article.id, buffer.toString());
    final updated = await _reading.articleById(article.id);
    _article = updated;
    await _refreshReading();
    _article = updated;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 每日外刊（共享内容，只读）
  // ---------------------------------------------------------------------------

  List<ExternalPost> get externalPosts => _externalPosts;
  bool get externalLoading => _externalLoading;
  bool get externalGenerating => _externalGenerating;
  int get externalProgressDone => _externalProgressDone;
  int get externalProgressTotal => _externalProgressTotal;

  Future<void> loadExternalPosts() async {
    _externalPosts = await _dailyPosts.recent();
    notifyListeners();
  }

  /// 从云端拉最近 7 天的外刊并落到本地；返回本地可见条数。
  Future<int> refreshExternalPosts() async {
    if (_externalLoading) return _externalPosts.length;
    _externalLoading = true;
    notifyListeners();
    try {
      await CloudConfig.initializeClient();
      final startDate = DateTime.now().subtract(const Duration(days: 6));
      final start = _day(startDate);
      final response = await CloudConfig.client
          .from('daily_posts')
          .select()
          .gte('day', start);
      final rows = (response as List).cast<Map<String, dynamic>>();
      final keep = {for (final row in rows) (row['id'] ?? '').toString()};
      await _dailyPosts.removeMissingSince(startDate, keep);
      await _dailyPosts.upsertRemote(rows);
      _externalPosts = await _dailyPosts.recent();
      return _externalPosts.length;
    } finally {
      _externalLoading = false;
      notifyListeners();
    }
  }

  Future<void> markExternalRead(String id) async {
    await _dailyPosts.markRead(id);
    _externalPosts = await _dailyPosts.recent();
    await _syncPushCompletion();
    notifyListeners();
  }

  Future<DictionaryEntry?> lookupOffline(String word) async {
    final dictionary = _dictionary;
    if (dictionary == null) return null;
    return dictionary.lookup(word);
  }

  /// 离线查词：先精确匹配，再按前缀列出相关词。
  Future<List<DictionaryEntry>> searchDictionary(
    String query, {
    int limit = 30,
  }) async {
    final dictionary = _dictionary;
    if (dictionary == null) return const [];
    if (dictionary is DictionarySearch) {
      return (dictionary as DictionarySearch).search(query, limit: limit);
    }
    final entry = await dictionary.lookup(query);
    return entry == null ? const [] : [entry];
  }

  Future<int> dictionaryTagCount(List<String> tags) async {
    final dictionary = _dictionary;
    if (dictionary is DictionaryTagSearch) {
      return (dictionary as DictionaryTagSearch).countByTags(tags);
    }
    return 0;
  }

  /// 按 ECDICT 标签导入单词到复习队列（自动跳过词库里已有的词）。
  Future<({int added, int skipped})> importWordsByTags(
    List<String> tags, {
    int limit = 100,
  }) async {
    return _runBusy(() async {
      final dictionary = _dictionary;
      if (dictionary is! DictionaryTagSearch) {
        throw GenerationException('词库暂不支持按标签导入。');
      }
      final source = dictionary as DictionaryTagSearch;
      final existing = await _repository.normalizedWordSet();
      final target = limit <= 0 ? 100000 : limit;
      final selected = <DictionaryEntry>[];
      var skipped = 0;
      var offset = 0;
      const pageSize = 200;
      while (selected.length < target) {
        final page = await source.listByTags(
          tags,
          limit: pageSize,
          offset: offset,
        );
        if (page.isEmpty) break;
        for (final entry in page) {
          final normalized = normalizeWord(entry.word);
          if (normalized.isEmpty) continue;
          if (existing.contains(normalized)) {
            skipped++;
            continue;
          }
          existing.add(normalized);
          selected.add(entry);
          if (selected.length >= target) break;
        }
        offset += page.length;
        if (page.length < pageSize) break;
        if (limit <= 0 && selected.length >= target) break;
      }
      if (selected.isEmpty) {
        return (added: 0, skipped: skipped);
      }
      final result = await _repository.importDictionaryEntries(selected);
      await refresh();
      return (added: result.added, skipped: skipped + result.skipped);
    });
  }

  /// 渐进发布外刊：兼容旧入口，按当天缺失的新闻 / 栏目自动补全。
  Future<void> publishExternalPosts({
    required bool tomorrow,
    void Function(DailyPostDraft draft)? onPost,
  }) async {
    final day = _day(DateTime.now().add(Duration(days: tomorrow ? 1 : 0)));
    await publishMissingExternalPosts(day, onPost: onPost);
  }

  /// 发布者补全某天缺少的篇目：自动比较设置数量与实际数量，缺新闻补新闻、缺栏目补栏目。
  Future<int> publishMissingExternalPosts(
    String day, {
    void Function(DailyPostDraft draft)? onPost,
  }) async {
    if (_externalGenerating) {
      throw GenerationException('外刊正在生成中，稍等一下？');
    }
    final config = _aiConfig ?? await AiConfig.load();
    if (!config.isConfigured) {
      throw GenerationException('先在设置里填好 AI 接口，再发布外刊。');
    }
    if (!signedIn) {
      throw GenerationException('发布外刊要先登录（内容要写到云端）');
    }
    await loadAppConfig();
    final newsCount = _appConfig.newsCount.clamp(1, 10);
    final featureCount = _appConfig.featureCount.clamp(0, 5);
    final dayPosts = _externalPosts.where((post) => post.day == day).toList();
    final existingNews = dayPosts.where((post) => post.isNews).length;
    final existingFeatures = dayPosts.where((post) => !post.isNews).length;
    final missingNews = max(0, newsCount - existingNews);
    final missingFeatures = max(0, featureCount - existingFeatures);
    if (missingNews == 0 && missingFeatures == 0) return 0;

    _externalGenerating = true;
    _externalProgressDone = 0;
    _externalProgressTotal = missingNews + missingFeatures;
    notifyListeners();
    var published = 0;
    try {
      final recent = await _recentExternalArticles();
      final excludeUrls = {
        for (final article in recent)
          if (article.url.isNotEmpty) article.url,
      };
      final avoidTitles = {
        for (final article in recent) ...[
          if (article.sourceTitle.trim().isNotEmpty)
            article.sourceTitle.trim(),
          if (article.title.trim().isNotEmpty) article.title.trim(),
        ],
      };
      final pool = await NewsSource.fetchPool(
        avoidTitles: avoidTitles,
        excludeUrls: excludeUrls,
      );
      if (pool.headline == null &&
          pool.domestic.isEmpty &&
          pool.news.isEmpty &&
          pool.features.isEmpty) {
        throw GenerationException('服务端新闻源暂时不可用，稍后再试？');
      }

      final generator = DailyPostGenerator(config: config);
      var nextSortOrder = dayPosts.isEmpty
          ? 0
          : dayPosts.map((post) => post.sortOrder).reduce(max) + 1;
      final usedIds = {for (final post in _externalPosts) post.id};
      int allocateSlot(String kind, int start) {
        var slot = start;
        while (usedIds.contains('$day-$kind-$slot')) {
          slot++;
        }
        usedIds.add('$day-$kind-$slot');
        return slot;
      }

      final newsQueue = missingNews > 0
          ? _pickNewsQueue(pool, missingNews, recent, day)
          : const <NewsCandidate>[];
      var newsDone = 0;
      for (final candidate in newsQueue) {
        if (newsDone >= missingNews) break;
        final slot = allocateSlot('news', existingNews);
        try {
          final draft = await generator.rewriteNews(
            candidate,
            id: '$day-news-$slot',
            day: day,
            index: nextSortOrder,
          );
          if (draft.warnings.isNotEmpty) {
            debugPrint('新闻未通过事实检查：${draft.warnings.join('；')}');
            continue;
          }
          await _uploadSingle(draft);
          onPost?.call(draft);
          newsDone++;
          published++;
          nextSortOrder++;
          _externalProgressDone = published;
          notifyListeners();
        } catch (error) {
          debugPrint('补全新闻失败：$error');
        }
      }

      var featureQueue = missingFeatures > 0
          ? _pickFeatureQueue(pool, missingFeatures, recent, day)
          : const <NewsCandidate>[];
      if (missingFeatures > 0 && featureQueue.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 900));
        final retryPool = await NewsSource.fetchPool(
          avoidTitles: avoidTitles,
          excludeUrls: excludeUrls,
        );
        featureQueue = _pickFeatureQueue(
          retryPool,
          missingFeatures,
          recent,
          day,
        );
      }
      var featureDone = 0;
      for (final candidate in featureQueue) {
        if (featureDone >= missingFeatures) break;
        final slot = allocateSlot('feature', existingFeatures);
        try {
          final draft = await generator.rewriteNews(
            candidate,
            id: '$day-feature-$slot',
            day: day,
            index: nextSortOrder,
          );
          if (draft.warnings.isNotEmpty) {
            debugPrint('栏目未通过事实检查：${draft.warnings.join('；')}');
            continue;
          }
          await _uploadSingle(draft);
          onPost?.call(draft);
          featureDone++;
          published++;
          nextSortOrder++;
          _externalProgressDone = published;
          notifyListeners();
        } catch (error) {
          debugPrint('补全栏目失败：$error');
        }
      }

      if (published == 0) {
        throw GenerationException('这次没有找到不重复的新素材，稍后再试？');
      }
      return published;
    } finally {
      _externalGenerating = false;
      notifyListeners();
    }
  }

  /// 发布者删除一篇外刊（云端 + 本机）。
  Future<void> deleteExternalPost(ExternalPost post) async {
    if (accountEmail != ownerEmail) {
      throw GenerationException('只有发布者可以管理外刊。');
    }
    await CloudConfig.initializeClient();
    await CloudConfig.client.from('daily_posts').delete().eq('id', post.id);
    await _dailyPosts.deleteById(post.id);
    _externalPosts = await _dailyPosts.recent();
    notifyListeners();
  }

  /// 发布者替换一篇外刊：只从不同来源、不同题材且不重复的素材里重新生成，顶替原位置。
  Future<void> regenerateExternalPost(ExternalPost post) async {
    if (_externalGenerating) {
      throw GenerationException('外刊正在生成中，稍等一下？');
    }
    if (accountEmail != ownerEmail) {
      throw GenerationException('只有发布者可以管理外刊。');
    }
    final config = _aiConfig ?? await AiConfig.load();
    if (!config.isConfigured) {
      throw GenerationException('先在设置里填好 AI 接口，再发布外刊。');
    }
    if (!signedIn) {
      throw GenerationException('发布外刊要先登录（内容要写到云端）');
    }
    final generator = DailyPostGenerator(config: config);
    _externalGenerating = true;
    _externalProgressDone = 0;
    _externalProgressTotal = 1;
    notifyListeners();
    try {
      final recent = await _recentExternalArticles();
      final excludeUrls = {
        for (final article in recent)
          if (article.url.isNotEmpty) article.url,
      };
      final avoidTitles = {
        for (final article in recent) ...[
          if (article.sourceTitle.trim().isNotEmpty)
            article.sourceTitle.trim(),
          if (article.title.trim().isNotEmpty) article.title.trim(),
        ],
      };
      final oldSourceName = _sourceNameFromSource(post.source);
      final otherSourcesToday = {
        for (final article in recent)
          if (article.day == post.day &&
              article.id != post.id &&
              article.sourceName.isNotEmpty)
            article.sourceName,
      };
      final pool = await NewsSource.fetchPool(
        avoidTitles: avoidTitles,
        excludeUrls: excludeUrls,
      );
      var candidates = post.isNews
          ? <NewsCandidate>[
              if (pool.headline != null) pool.headline!,
              ...pool.domestic,
              ...pool.news,
            ]
          : [...pool.features]
              ..sort((a, b) {
                final left = a.tag == post.tag ? 1 : 0;
                final right = b.tag == post.tag ? 1 : 0;
                return left.compareTo(right);
              });
      candidates = candidates.where((candidate) {
        if (candidate.isFeature == post.isNews) return false;
        if (post.isNews && !candidate.hasEnoughMaterial) return false;
        final canonical = canonicalNewsUrl(candidate.url);
        if (canonical.isEmpty || excludeUrls.contains(canonical)) return false;
        if (avoidTitles.contains(candidate.title)) return false;
        return true;
      }).toList();
      int sourceScore(NewsCandidate candidate) {
        var score = 0;
        if (otherSourcesToday.contains(candidate.sourceName)) score += 2;
        if (candidate.sourceName == oldSourceName) score += 1;
        return score;
      }

      final indexed = candidates.asMap().entries.toList()
        ..sort((left, right) {
          final diff = sourceScore(left.value) - sourceScore(right.value);
          return diff != 0 ? diff : left.key.compareTo(right.key);
        });
      for (final entry in indexed) {
        final candidate = entry.value;
        if (_candidateSimilarToRecent(candidate, recent)) continue;
        try {
          final draft = await generator.rewriteNews(
            candidate,
            id: post.id,
            day: post.day,
            index: post.sortOrder,
          );
          if (draft.warnings.isNotEmpty) continue;
          await _uploadSingle(draft);
          _externalProgressDone = 1;
          return;
        } catch (error) {
          debugPrint('重新生成失败：$error');
        }
      }
      throw GenerationException('没有找到不重复的新素材（近期同类新闻已用过），稍后再试？');
    } finally {
      _externalGenerating = false;
      notifyListeners();
    }
  }

  Future<void> _uploadSingle(DailyPostDraft draft) async {
    await CloudConfig.initializeClient();
    await CloudConfig.client.from('daily_posts').upsert([draft.toRemote()]);
    await _dailyPosts.upsertRemote([draft.toRemote()]);
    _externalPosts = await _dailyPosts.recent();
    notifyListeners();
  }

  String _sourceNameFromSource(String source) =>
      source.split(' · ').first.trim();

  String? _sourceUrlFromSource(String source) {
    for (final part in source.split(' · ').reversed) {
      final value = part.trim();
      if (value.startsWith('http')) return canonicalNewsUrl(value);
    }
    return null;
  }

  Future<List<_RecentExternalArticle>> _recentExternalArticles() async {
    final byId = <String, _RecentExternalArticle>{};
    void addFromPost(ExternalPost post) {
      final urlRaw = post.sourceUrl.trim();
      final url = urlRaw.isNotEmpty
          ? canonicalNewsUrl(urlRaw)
          : (_sourceUrlFromSource(post.source) ?? '');
      byId[post.id] = _RecentExternalArticle(
        id: post.id,
        day: post.day,
        title: post.title,
        summary: post.summary,
        sourceName: _sourceNameFromSource(post.source),
        url: url,
        sourceTitle: post.sourceTitle.trim(),
        fingerprint: post.sourceFingerprint.trim(),
        tag: post.tag,
      );
    }

    for (final post in _externalPosts) {
      addFromPost(post);
    }
    if (signedIn) {
      try {
        await CloudConfig.initializeClient();
        final start = _day(DateTime.now().subtract(const Duration(days: 13)));
        final response = await CloudConfig.client
            .from('daily_posts')
            .select(
              'id, day, title, summary, source, tag, source_url, source_title, source_fingerprint',
            )
            .gte('day', start);
        for (final row in (response as List).cast<Map<String, dynamic>>()) {
          final id = (row['id'] ?? '').toString();
          if (id.isEmpty) continue;
          final source = (row['source'] ?? '').toString();
          final sourceUrl = (row['source_url'] ?? '').toString().trim();
          final url = sourceUrl.isNotEmpty
              ? canonicalNewsUrl(sourceUrl)
              : (_sourceUrlFromSource(source) ?? '');
          byId[id] = _RecentExternalArticle(
            id: id,
            day: (row['day'] ?? '').toString(),
            title: (row['title'] ?? '').toString(),
            summary: (row['summary'] ?? '').toString(),
            sourceName: _sourceNameFromSource(source),
            url: url,
            sourceTitle: (row['source_title'] ?? '').toString().trim(),
            fingerprint: (row['source_fingerprint'] ?? '').toString().trim(),
            tag: (row['tag'] ?? '').toString(),
          );
        }
      } catch (_) {
        // 最近记录读不到时只用本地缓存。
      }
    }
    return byId.values.toList();
  }

  bool _candidateSimilarToRecent(
    NewsCandidate candidate,
    List<_RecentExternalArticle> recent,
  ) {
    final candidateUrl = canonicalNewsUrl(candidate.url);
    final candidateFp = newsFingerprint(candidate.title, candidate.content);
    for (final article in recent) {
      if (article.url.isNotEmpty && candidateUrl == article.url) return true;
      if (article.fingerprint.isNotEmpty) {
        if (newsMaterialsSimilar(
          titleA: candidate.title,
          fingerprintA: candidateFp,
          titleB: article.sourceTitle.trim().isNotEmpty
              ? article.sourceTitle
              : article.title,
          fingerprintB: article.fingerprint,
        )) {
          return true;
        }
      } else if (article.sourceTitle.isNotEmpty) {
        if (newsTitleSimilar(candidate.title, article.sourceTitle)) return true;
      } else {
        if (newsTitleSimilar(candidate.title, article.title)) return true;
        final legacyFp = newsFingerprint(article.title, article.summary);
        if (newsJaccard(
              newsFingerprintTokens(candidateFp),
              newsFingerprintTokens(legacyFp),
            ) >=
            0.28) {
          return true;
        }
      }
    }
    return false;
  }

  bool _candidateSimilarToCandidate(NewsCandidate a, NewsCandidate b) {
    return newsMaterialsSimilar(
      titleA: a.title,
      fingerprintA: newsFingerprint(a.title, a.content),
      titleB: b.title,
      fingerprintB: newsFingerprint(b.title, b.content),
    );
  }

  List<NewsCandidate> _pickNewsQueue(
    NewsPool pool,
    int count,
    List<_RecentExternalArticle> recent,
    String day,
  ) {
    if (count <= 0) return const [];
    final result = <NewsCandidate>[];
    final usedUrls = {
      for (final article in recent)
        if (article.url.isNotEmpty) article.url,
    };
    final settledSources = <String>{
      for (final article in recent)
        if (article.day == day && article.sourceName.isNotEmpty)
          article.sourceName,
    };
    final limit = count + 4;

    bool usable(NewsCandidate candidate) {
      if (!candidate.hasEnoughMaterial) return false;
      final canonical = canonicalNewsUrl(candidate.url);
      if (canonical.isEmpty || usedUrls.contains(canonical)) return false;
      if (_candidateSimilarToRecent(candidate, recent)) return false;
      for (final chosen in result) {
        if (_candidateSimilarToCandidate(candidate, chosen)) return false;
      }
      return true;
    }

    void add(NewsCandidate candidate, {required bool countSource}) {
      result.add(candidate);
      usedUrls.add(canonicalNewsUrl(candidate.url));
      if (countSource && candidate.sourceName.isNotEmpty) {
        settledSources.add(candidate.sourceName);
      }
    }

    NewsCandidate? pickFrom(
      Iterable<NewsCandidate> candidates, {
      required bool requireUnusedSource,
    }) {
      for (final candidate in candidates) {
        if (result.contains(candidate)) continue;
        if (!usable(candidate)) continue;
        if (requireUnusedSource &&
            settledSources.contains(candidate.sourceName)) {
          continue;
        }
        return candidate;
      }
      return null;
    }

    final headline = pool.headline;
    if (headline != null &&
        !settledSources.contains(headline.sourceName)) {
      final picked = pickFrom([headline], requireUnusedSource: true);
      if (picked != null) add(picked, countSource: true);
    }

    for (final candidate in pool.domestic) {
      if (result.length >= count) break;
      final picked = pickFrom([candidate], requireUnusedSource: true);
      if (picked != null) {
        add(picked, countSource: true);
        break;
      }
    }

    // 其余新闻尽量来自与头条/国内不同的来源；同一天每个来源最多 1 篇，按日期轮换。
    for (final source in _rotatingNewsSources(day)) {
      if (result.length >= count) break;
      if (settledSources.contains(source)) continue;
      final picked = pickFrom(
        pool.news.where((candidate) => candidate.sourceName == source),
        requireUnusedSource: true,
      );
      if (picked != null) add(picked, countSource: true);
    }

    // 候选不够时先放宽来源轮换，再放宽来源唯一；每次都仍要做链接和相似度去重。
    while (result.length < count) {
      final picked = pickFrom(pool.news, requireUnusedSource: true);
      if (picked == null) break;
      add(picked, countSource: true);
    }
    while (result.length < count) {
      final picked = pickFrom(pool.news, requireUnusedSource: false);
      if (picked == null) break;
      add(picked, countSource: true);
    }

    // 多备几条候选，供事实核查失败时顺延。
    while (result.length < limit) {
      final picked =
          pickFrom(pool.news, requireUnusedSource: true) ??
          pickFrom(pool.news, requireUnusedSource: false);
      if (picked == null) break;
      add(picked, countSource: false);
    }
    return result;
  }

  List<String> _rotatingNewsSources(String day) {
    const sources = [
      'The Guardian',
      'DW',
      'NPR',
      'France 24',
      'ScienceDaily',
      'Al Jazeera',
    ];
    final parsed = DateTime.tryParse(day);
    final offset = parsed == null
        ? DateTime.now().day % sources.length
        : parsed.difference(DateTime(2026, 1, 1)).inDays.abs() %
              sources.length;
    return [...sources.skip(offset), ...sources.take(offset)];
  }

  List<NewsCandidate> _pickFeatureQueue(
    NewsPool pool,
    int count,
    List<_RecentExternalArticle> recent,
    String day,
  ) {
    if (count <= 0) return const [];
    final result = <NewsCandidate>[];
    final usedUrls = {
      for (final article in recent)
        if (article.url.isNotEmpty) article.url,
    };
    final yesterdayTags = {
      for (final post in _externalPosts)
        if (post.day != day) post.tag,
    };
    final sorted = [...pool.features]
      ..sort((a, b) {
        final left = yesterdayTags.contains(a.tag) ? 1 : 0;
        final right = yesterdayTags.contains(b.tag) ? 1 : 0;
        return left.compareTo(right);
      });
    final limit = count + 4;
    for (final candidate in sorted) {
      if (result.length >= limit) break;
      final canonical = canonicalNewsUrl(candidate.url);
      if (canonical.isEmpty || usedUrls.contains(canonical)) continue;
      if (_candidateSimilarToRecent(candidate, recent)) continue;
      if (result.any((chosen) => _candidateSimilarToCandidate(candidate, chosen))) {
        continue;
      }
      result.add(candidate);
      usedUrls.add(canonical);
    }
    return result;
  }

  static String _day(DateTime value) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)}';
  }

  Future<void> saveAiConfig(AiConfig config) async {
    await config.save();
    _aiConfig = config;
    _aiUsageToday = await AiConfig.usageToday();
    notifyListeners();
  }

  Future<void> searchWords(String query) async {
    _searchQuery = query;
    _words = await _repository.listWords(query: query);
    notifyListeners();
  }

  Future<ImportPreview?> pickCsvPreview() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['csv'],
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    return _repository.previewShanbayCsv(bytes, picked.name);
  }

  Future<ImportPreview> previewCsvBytes(Uint8List bytes, String fileName) {
    return Future.value(_repository.previewShanbayCsv(bytes, fileName));
  }

  /// 用扇贝 API 拉取今天的错词，直接写库，不用再导出 CSV。
  Future<ShanbayImportOutcome> fetchShanbayToday() async {
    final key = await ShanbayApi.loadKey();
    if (key.isEmpty) {
      throw ShanbayException('还没有填写扇贝 API Key');
    }
    final snapshot = await ShanbayApi.fetchToday(key);
    await ShanbayApi.markPulled();
    if (snapshot.unknownWords == 0) {
      return ShanbayImportOutcome(snapshot: snapshot);
    }
    final result = await _runBusy(() async {
      final preview = _repository.previewShanbayCsv(
        utf8.encode(snapshot.csv),
        '扇贝 API',
      );
      if (!preview.isValid) {
        throw ShanbayException(
          preview.errors.isEmpty ? '没有可导入的词' : preview.errors.first,
        );
      }
      return _repository.importPreview(preview);
    });
    await refresh();
    return ShanbayImportOutcome(snapshot: snapshot, result: result);
  }

  /// 回到前台时，距上次拉取超过 2 小时才再拉一次。
  Future<void> maybeFetchShanbayOnResume() async {
    if (!await ShanbayApi.autoFetchEnabled()) return;
    if ((await ShanbayApi.loadKey()).isEmpty) return;
    final last = await ShanbayApi.lastPulledAt();
    if (last != null &&
        DateTime.now().difference(last) < const Duration(hours: 2)) {
      return;
    }
    try {
      await fetchShanbayToday();
    } catch (error) {
      debugPrint('回到前台拉取扇贝失败：$error');
    }
  }

  /// 开发辅助：启动时导入一次 CSV 快照（按「日期 + 单词」去重）。
  Future<void> importCsvSnapshot(File file) async {
    final preview = _repository.previewShanbayCsv(
      await file.readAsBytes(),
      file.uri.pathSegments.last,
    );
    if (!preview.isValid) return;
    await _repository.importPreview(preview);
    await refresh();
  }

  Future<ImportResult> confirmImport(ImportPreview preview) async {
    return _runBusy(() async {
      final result = await _repository.importPreview(preview);
      await refresh();
      return result;
    });
  }

  Future<Word?> addWord(String value, {String note = ''}) async {
    return _runBusy(() async {
      final word = await _repository.addManualWord(value, note: note);
      await refresh();
      return word;
    });
  }

  Future<ReviewResult?> review(
    fsrs.Rating rating, {
    required int durationMs,
  }) async {
    final card = _currentCard;
    if (card == null) return null;
    return _runBusy(() async {
      final result = await _repository.submitReview(
        wordId: card.word.id,
        rating: rating,
        durationMs: durationMs,
      );
      await refresh();
      return result;
    });
  }

  Future<void> saveSettings(StudySettingsCompanion values) async {
    await _runBusy(() async {
      await _repository.saveSettings(values);
      await refresh();
    });
  }

  // ---------------------------------------------------------------- 云同步

  SyncService? get sync => _sync;
  bool get syncAvailable => _sync != null;
  bool get signedIn => _sync?.isSignedIn ?? false;
  String? get accountEmail => _sync?.email;
  String? get accountUserId => _sync?.user?.id;

  Future<void> signInToCloud(String email, String password) async {
    final service = _sync;
    if (service == null) throw StateError('尚未配置云同步地址。');
    await _runBusy(() => service.signIn(email, password));
  }

  Future<void> signUpToCloud(String email, String password) async {
    final service = _sync;
    if (service == null) throw StateError('尚未配置云同步地址。');
    await _runBusy(() => service.signUp(email, password));
  }

  Future<void> signOutFromCloud() async {
    final service = _sync;
    if (service == null) return;
    await _runBusy(service.signOut);
    _freeCredits = null;
    _forumNickname = null;
    final hook = onAuthChanged;
    if (hook != null) {
      await hook(false, null);
    } else {
      notifyListeners();
    }
  }

  /// 手动同步。成功后顺带刷新华丽界面数据。
  Future<SyncReport> syncNow({bool full = false}) async {
    final service = _sync;
    if (service == null) throw StateError('尚未配置云同步地址。');

    _syncing = true;
    _syncMessage = null;
    notifyListeners();
    try {
      final report = await service.sync(full: full);
      _lastSyncAt = report.finishedAt;
      _syncMessage = '同步完成：上传 ${report.pushed} 条，下载 ${report.pulled} 条';
      await refresh();
      return report;
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  /// 启动时静默同步：未配置、未登录或网络失败都不打扰用户。
  Future<void> autoSync() async {
    final service = _sync;
    if (service == null || !service.isSignedIn || _syncing) return;
    _syncing = true;
    notifyListeners();
    try {
      final report = await service.sync();
      _lastSyncAt = report.finishedAt;
      _syncMessage = '自动同步：上传 ${report.pushed} 条，下载 ${report.pulled} 条';
      await refresh();
    } catch (error) {
      // 离线时静默失败，不打断学习；日志里保留原因便于排查。
      debugPrint('自动同步失败：$error');
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  Future<T> _runBusy<T>(Future<T> Function() action) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      return await action();
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _activityTimer?.cancel();
    _autoSyncTimer?.cancel();
    pronunciation.dispose();
    super.dispose();
  }
}

/// 扇贝 API 拉取的结果：快照信息 + 实际写库的统计（没有错词时 result 为 null）。
class ShanbayImportOutcome {
  const ShanbayImportOutcome({required this.snapshot, this.result});

  final ShanbaySnapshot snapshot;
  final ImportResult? result;
}
