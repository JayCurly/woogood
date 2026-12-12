import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 新手引导的“看过没有”标记，只存在本机。
class OnboardingStore {
  static const _doneKey = 'onboarding_done_v1';
  static const _checklistKey = 'onboarding_checklist_hidden';

  static bool _done = false;

  /// 今日页的清单是否被手动关掉。用 ValueNotifier 让页面立刻刷新。
  static final ValueNotifier<bool> checklistHidden = ValueNotifier<bool>(false);

  static bool get done => _done;

  /// 启动时读一次，之后同步判断，不用再等异步。
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _done = prefs.getBool(_doneKey) ?? false;
    checklistHidden.value = prefs.getBool(_checklistKey) ?? false;
  }

  static Future<void> complete() async {
    _done = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doneKey, true);
  }

  static Future<void> hideChecklist() async {
    checklistHidden.value = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_checklistKey, true);
  }

  /// 设置里“重新查看新手引导”用：只把已读标记清掉，引导页自己会重新弹出。
  static Future<void> reset() async {
    _done = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doneKey, false);
  }
}
