import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'cloud_sync_card.dart';

/// 像素风小电池：10 格，按当前每日上限均分。
class CreditBattery extends StatelessWidget {
  const CreditBattery({
    super.key,
    required this.credits,
    this.max = 30,
    this.unlimited = false,
    this.enabled = true,
  });

  final int credits;
  final int max;

  /// 发布者不限次数：全部点亮，旁边显示 ∞。
  final bool unlimited;

  /// 未登录时电池是空的，但仍然画出来，提示去登录。
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final safeMax = max <= 0 ? 1 : max;
    final safe = credits.clamp(0, max <= 0 ? 0 : max);
    final filled = unlimited
        ? 10
        : safe <= 0
        ? 0
        : ((safe * 10 + safeMax - 1) ~/ safeMax).clamp(1, 10);
    final low = !unlimited && enabled && safe > 0 && safe * 5 <= max;
    final fillColor = unlimited
        ? scheme.primary
        : low
        ? context.appColors.danger
        : enabled
        ? scheme.primary
        : scheme.outlineVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            border: Border.all(
              color: enabled ? scheme.outline : scheme.outlineVariant,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 10; i++)
                Container(
                  width: 9,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  color: i < filled
                      ? fillColor
                      : scheme.outlineVariant.withValues(alpha: 0.35),
                ),
            ],
          ),
        ),
        Container(
          width: 4,
          height: 10,
          decoration: BoxDecoration(
            color: enabled ? scheme.outline : scheme.outlineVariant,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(1),
            ),
          ),
        ),
      ],
    );
  }
}

/// 设置页「练习与 AI」顶部的免费积分卡。
class FreeCreditsCard extends StatelessWidget {
  const FreeCreditsCard({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final signedIn = controller.signedIn;
        final state = controller.freeCredits;
        final appConfig = controller.appConfig;
        final unlimited = signedIn && (state?.unlimited ?? false);
        final credits = signedIn ? (state?.credits ?? 0) : 0;
        final used = signedIn ? (state?.used ?? 0) : 0;
        final maxCredits = state?.maxCredits ?? appConfig.maxCredits;
        final noFreeCredits = maxCredits <= 0;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bolt_outlined, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text('免费积分', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(width: 2),
                    IconButton(
                      tooltip: '积分规则',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _showRules(
                        context,
                        maxCredits: maxCredits,
                        noFreeCredits: noFreeCredits,
                      ),
                      icon: const Icon(Icons.help_outline, size: 19),
                    ),
                    const Spacer(),
                    if (signedIn)
                      IconButton(
                        tooltip: '刷新',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => controller.refreshFreeCredits(),
                        icon: const Icon(Icons.refresh, size: 18),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    CreditBattery(
                      credits: credits,
                      max: maxCredits,
                      unlimited: unlimited,
                      enabled: signedIn,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        !signedIn
                            ? (noFreeCredits
                                  ? '暂时没有免费积分'
                                  : '登录后电池容量 $maxCredits 分')
                            : unlimited
                            ? '不限次数'
                            : state == null
                            ? '正在读取…'
                            : noFreeCredits
                            ? '免费积分暂停发放'
                            : '剩余 $credits / $maxCredits 分',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: signedIn
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (noFreeCredits && !unlimited) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '开发者暂时没有预算提供免费积分了😅\n'
                      '可以填写自己的 AI Key 继续使用 AI 功能。',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.5,
                      ),
                    ),
                  ),
                  if (!signedIn) ...[
                    const SizedBox(height: 8),
                    FilledButton.tonalIcon(
                      onPressed: () => _openLogin(context),
                      icon: const Icon(Icons.login, size: 18),
                      label: const Text('去登录'),
                    ),
                  ],
                ] else if (!signedIn) ...[
                  Text(
                    '登录后可使用每日免费积分，点上方问号查看规则。',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: () => _openLogin(context),
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('去登录'),
                  ),
                ] else ...[
                  Text(
                    unlimited
                        ? '发布者账号不扣分，也不计入全局上限。'
                        : '已用 $used 分 · 阅读/写作 5 分 · 每天 0 点恢复',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showRules(
    BuildContext context, {
    required int maxCredits,
    required bool noFreeCredits,
  }) async {
    final config = controller.appConfig;
    Widget line(String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            fontSize: 13,
            height: 1.55,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          children: [
            TextSpan(
              text: '$title：',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: body),
          ],
        ),
      ),
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline, size: 20),
            SizedBox(width: 8),
            Text('免费积分规则'),
          ],
        ),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                line(
                  '电池容量',
                  '$maxCredits 分${noFreeCredits ? '（当前暂停发放，可填写自己的 AI Key）' : ''}',
                ),
                line(
                  '启动充电',
                  '每天首次打开 +${config.dailyBase} 分；当天使用满 15 分钟再 +${config.activeBonus} 分（每天一次）',
                ),
                line(
                  '额外充电',
                  '意见反馈 +${config.feedbackBonus}（每天最多 1 次）；'
                      '每日首次发帖 +${config.firstPostBonus}；'
                      '帖子被赞/被评论、评论被赞 +${config.interactionBonus}'
                      '（同人同内容只算一次，每天最多 ${config.interactionDailyLimit} 次）',
                ),
                line(
                  '电池规则',
                  '所有来源加起来不能超过电池容量；电池满时奖励不会溢出，花掉积分后有空位可以继续充电，每天 0 点恢复。',
                ),
                line(
                  '消耗',
                  '阅读/写作 5 分，AI 翻译/写作建议 2 分，补词 1 分/词。',
                ),
                line(
                  '其他',
                  '先用免费积分，不够再用自己的 AI Key；发布者账号不扣分；'
                      '所有用户当天合计最多消耗 ${config.globalCap} 分。',
                ),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('登录账号')),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [CloudSyncCard(controller: controller)],
          ),
        ),
      ),
    );
  }
}
