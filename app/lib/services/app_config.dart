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
  });

  final int newsCount;
  final int featureCount;
  final int dailyBase;
  final int activeBonus;
  final int globalCap;
  final int feedbackBonus;

  static const defaults = AppConfig();

  int get maxCredits => dailyBase + activeBonus;

  AppConfig copyWith({
    int? newsCount,
    int? featureCount,
    int? dailyBase,
    int? activeBonus,
    int? globalCap,
    int? feedbackBonus,
  }) {
    return AppConfig(
      newsCount: newsCount ?? this.newsCount,
      featureCount: featureCount ?? this.featureCount,
      dailyBase: dailyBase ?? this.dailyBase,
      activeBonus: activeBonus ?? this.activeBonus,
      globalCap: globalCap ?? this.globalCap,
      feedbackBonus: feedbackBonus ?? this.feedbackBonus,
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
    );
  }

  Map<String, dynamic> toMap() => {
    'news_count': newsCount,
    'feature_count': featureCount,
    'daily_base': dailyBase,
    'active_bonus': activeBonus,
    'global_cap': globalCap,
    'feedback_bonus': feedbackBonus,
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
