import 'cloud_config.dart';

/// 发布者可以调整的全局配置（云端 app_config 单行表）。
class AppConfig {
  const AppConfig({
    this.newsCount = 5,
    this.featureCount = 1,
    this.dailyBase = 20,
    this.activeBonus = 10,
    this.globalCap = 300,
    this.feedbackBonus = 5,
    this.batteryCap = 30,
    this.firstPostBonus = 10,
    this.interactionBonus = 5,
    this.interactionDailyLimit = 3,
    this.forumTopicAuto = true,
    this.externalAutoEnabled = true,
    this.externalAutoTime = '06:30',
    this.externalAutoLastDay = '',
    this.externalAutoLastStatus = '',
    this.externalAutoLastRunAt,
  });

  final int newsCount;
  final int featureCount;
  final int dailyBase;
  final int activeBonus;
  final int globalCap;
  final int feedbackBonus;

  /// 单用户电池最大容量：所有渠道拿到的积分都不能让余额超过它。
  final int batteryCap;

  /// 每天首次发帖奖励积分。
  final int firstPostBonus;

  /// 帖子被赞/被评论、评论被赞时，内容作者每次获得的积分。
  final int interactionBonus;

  /// 每位用户每天最多领取几次互动奖励。
  final int interactionDailyLimit;

  /// 是否每天自动生成并发布回声话题。
  final bool forumTopicAuto;

  /// 是否每天按设定时间自动抓取并发布当天外刊。
  final bool externalAutoEnabled;

  /// 外刊自动抓取时间（北京时间 HH:mm）。
  final String externalAutoTime;
  final String externalAutoLastDay;
  final String externalAutoLastStatus;
  final DateTime? externalAutoLastRunAt;

  static const defaults = AppConfig();

  int get maxCredits => batteryCap;

  AppConfig copyWith({
    int? newsCount,
    int? featureCount,
    int? dailyBase,
    int? activeBonus,
    int? globalCap,
    int? feedbackBonus,
    int? batteryCap,
    int? firstPostBonus,
    int? interactionBonus,
    int? interactionDailyLimit,
    bool? forumTopicAuto,
    bool? externalAutoEnabled,
    String? externalAutoTime,
  }) {
    return AppConfig(
      newsCount: newsCount ?? this.newsCount,
      featureCount: featureCount ?? this.featureCount,
      dailyBase: dailyBase ?? this.dailyBase,
      activeBonus: activeBonus ?? this.activeBonus,
      globalCap: globalCap ?? this.globalCap,
      feedbackBonus: feedbackBonus ?? this.feedbackBonus,
      batteryCap: batteryCap ?? this.batteryCap,
      firstPostBonus: firstPostBonus ?? this.firstPostBonus,
      interactionBonus: interactionBonus ?? this.interactionBonus,
      interactionDailyLimit:
          interactionDailyLimit ?? this.interactionDailyLimit,
      forumTopicAuto: forumTopicAuto ?? this.forumTopicAuto,
      externalAutoEnabled: externalAutoEnabled ?? this.externalAutoEnabled,
      externalAutoTime: externalAutoTime ?? this.externalAutoTime,
      externalAutoLastDay: externalAutoLastDay,
      externalAutoLastStatus: externalAutoLastStatus,
      externalAutoLastRunAt: externalAutoLastRunAt,
    );
  }

  static AppConfig fromMap(Map<String, dynamic> row) {
    int read(String key, int fallback) {
      final value = row[key];
      return value is num ? value.toInt() : fallback;
    }

    return AppConfig(
      newsCount: read('news_count', 5),
      featureCount: read('feature_count', 1),
      dailyBase: read('daily_base', 20),
      activeBonus: read('active_bonus', 10),
      globalCap: read('global_cap', 300),
      feedbackBonus: read('feedback_bonus', 5),
      batteryCap: read('battery_cap', 30),
      firstPostBonus: read('first_post_bonus', 10),
      interactionBonus: read('interaction_bonus', 5),
      interactionDailyLimit: read('interaction_daily_limit', 3),
      forumTopicAuto: row['forum_topic_auto'] is bool
          ? row['forum_topic_auto'] as bool
          : true,
      externalAutoEnabled: row['external_auto_enabled'] is bool
          ? row['external_auto_enabled'] as bool
          : true,
      externalAutoTime:
          (row['external_auto_time'] ?? '').toString().trim().isNotEmpty
          ? (row['external_auto_time'] ?? '').toString().trim()
          : '06:30',
      externalAutoLastDay: (row['external_auto_last_day'] ?? '')
          .toString()
          .trim(),
      externalAutoLastStatus: (row['external_auto_last_status'] ?? '')
          .toString()
          .trim(),
      externalAutoLastRunAt: DateTime.tryParse(
        (row['external_auto_last_run_at'] ?? '').toString(),
      )?.toLocal(),
    );
  }

  Map<String, dynamic> toMap() => {
    'news_count': newsCount,
    'feature_count': featureCount,
    'daily_base': dailyBase,
    'active_bonus': activeBonus,
    'global_cap': globalCap,
    'feedback_bonus': feedbackBonus,
    'battery_cap': batteryCap,
    'first_post_bonus': firstPostBonus,
    'interaction_bonus': interactionBonus,
    'interaction_daily_limit': interactionDailyLimit,
    'forum_topic_auto': forumTopicAuto,
    'external_auto_enabled': externalAutoEnabled,
    'external_auto_time': externalAutoTime,
  };

  static Future<AppConfig> load() async {
    try {
      await CloudConfig.initializeClient();
      final row = await CloudConfig.client
          .from('app_config')
          .select()
          .eq('id', 'main')
          .maybeSingle();
      if (row != null) return AppConfig.fromMap(row);
    } catch (_) {
      // 云端读不到时使用默认值，不影响本地。
    }
    return defaults;
  }

  Future<void> save() async {
    await CloudConfig.initializeClient();
    await CloudConfig.client.from('app_config').upsert({
      'id': 'main',
      ...toMap(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
