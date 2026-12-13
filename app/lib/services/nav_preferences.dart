import 'package:shared_preferences/shared_preferences.dart';

import '../ui/navigation/nav_section.dart';

/// 导航顺序保存在本机，不参与云同步：电脑和手机的屏幕宽度不同，
/// 顺序往往需要分别调整。
class NavPreferences {
  static const _key = 'nav_order';

  static Future<List<NavSection>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key);
    if (raw == null || raw.isEmpty) return NavSection.defaultOrder;
    final order = <NavSection>[];
    for (final id in raw) {
      // 旧版本的「阅读」「写作」已经合并成「练习」。
      final mapped = switch (id) {
        'reading' || 'writing' => 'practice',
        _ => id,
      };
      final section = NavSection.byId(mapped);
      if (section != null) order.add(section);
    }
    return NavSection.normalize(order);
  }

  static Future<void> save(List<NavSection> order) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [for (final section in order) section.id]);
  }
}
