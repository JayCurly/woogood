import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/services/app_config.dart';

void main() {
  test('积分电池与论坛奖励配置可以解析并序列化', () {
    const defaults = AppConfig.defaults;
    expect(defaults.maxCredits, 30);
    expect(defaults.firstPostBonus, 10);
    expect(defaults.interactionBonus, 5);
    expect(defaults.interactionDailyLimit, 3);

    final config = AppConfig.fromMap({
      'daily_base': 15,
      'active_bonus': 8,
      'battery_cap': 40,
      'first_post_bonus': 6,
      'interaction_bonus': 4,
      'interaction_daily_limit': 2,
    });
    expect(config.batteryCap, 40);
    expect(config.maxCredits, 40);
    expect(config.firstPostBonus, 6);
    expect(config.interactionBonus, 4);
    expect(config.interactionDailyLimit, 2);

    final map = config.toMap();
    expect(map['battery_cap'], 40);
    expect(map['first_post_bonus'], 6);
    expect(map['interaction_bonus'], 4);
    expect(map['interaction_daily_limit'], 2);

    final copied = config.copyWith(batteryCap: 0);
    expect(copied.maxCredits, 0);
    expect(copied.dailyBase, 15);

    final external = AppConfig.fromMap({
      'external_auto_enabled': false,
      'external_auto_time': '07:15',
    });
    expect(external.externalAutoEnabled, isFalse);
    expect(external.externalAutoTime, '07:15');
    expect(external.toMap()['external_auto_time'], '07:15');
  });
}
