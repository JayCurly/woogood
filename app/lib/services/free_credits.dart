/// 免费积分的规则常量与状态。
///
/// 真正的发放和扣减都在 Edge Function `free-generate` 里，
/// 客户端只负责展示余额、上报使用时长。
class FreeCreditRules {
  const FreeCreditRules._();

  /// 每天首次打开赠送。
  static const dailyBase = 20;

  /// 当天使用满 15 分钟再加。
  static const activeBonus = 10;
  static const activeSeconds = 15 * 60;

  /// 所有用户当天合计上限（发布者不计入）。
  static const globalDailyCap = 300;

  /// 单次消耗。
  static const readingCost = 5;
  static const writingCost = 5;
  static const translateCost = 2;
  static const enrichCost = 1;

  static const maxEnrichBatch = 20;
}

class FreeCreditState {
  const FreeCreditState({
    required this.credits,
    required this.granted,
    required this.used,
    required this.unlimited,
    required this.activeGranted,
    this.maxCredits = FreeCreditRules.dailyBase + FreeCreditRules.activeBonus,
  });

  final int credits;
  final int granted;
  final int used;
  final bool unlimited;
  final bool activeGranted;
  final int maxCredits;

  static const unknown = FreeCreditState(
    credits: 0,
    granted: 0,
    used: 0,
    unlimited: false,
    activeGranted: false,
  );

  static FreeCreditState? fromJson(Object? data) {
    if (data is! Map) return null;
    final credits = data['credits'];
    if (credits is! num) return null;
    return FreeCreditState(
      credits: credits.toInt(),
      granted: (data['granted'] as num?)?.toInt() ?? 0,
      used: (data['used'] as num?)?.toInt() ?? 0,
      unlimited: data['unlimited'] == true,
      activeGranted: data['activeGranted'] == true,
      maxCredits: (data['max'] as num?)?.toInt() ??
          ((data['granted'] as num?)?.toInt() ?? 0) +
              FreeCreditRules.activeBonus,
    );
  }
}

/// 免费积分不可用：没登录、额度用完或撞到全局上限。
///
/// [exhausted] 为 true 时可以回落到用户自己的 AI Key。
class FreeCreditsUnavailable implements Exception {
  FreeCreditsUnavailable(this.message, {this.exhausted = false});

  final String message;
  final bool exhausted;

  @override
  String toString() => message;
}
