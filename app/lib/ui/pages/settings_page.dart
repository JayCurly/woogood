import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../onboarding_page.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/ai_settings_card.dart';
import '../widgets/cloud_sync_card.dart';
import '../widgets/free_credits_card.dart';
import '../widgets/nav_order_card.dart';
import '../widgets/push_settings_card.dart';
import '../widgets/review_keys_card.dart';
import '../widgets/shanbay_card.dart';
import '../widgets/theme_picker_card.dart';
import '../widgets/update_card.dart';
import 'feedback_page.dart';
import 'publisher_admin_page.dart';
import 'recycle_bin_page.dart';
import 'settings_study_page.dart';

/// 设置首页：按类别进入子页，避免所有选项堆在一页。
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            _CategoryTile(
              icon: Icons.schedule_outlined,
              title: '学习',
              subtitle: '复习计划、发音、收藏单词入队设置',
              onTap: () => _open(
                context,
                '学习',
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [
                    StudyPlanSettings(controller: controller),
                    if (Platform.isWindows) ...[
                      const SizedBox(height: AppSpacing.section),
                      ReviewKeysCard(controller: controller),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '修改后自动保存',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            _CategoryTile(
              icon: Icons.auto_awesome_outlined,
              title: '练习与 AI',
              subtitle: '学习目标、阅读/写作开关、AI Key',
              onTap: () => _open(
                context,
                '练习与 AI',
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [
                    FreeCreditsCard(controller: controller),
                    const SizedBox(height: AppSpacing.section),
                    ExamLevelCard(controller: controller),
                    const SizedBox(height: AppSpacing.section),
                    AiSettingsCard(controller: controller),
                  ],
                ),
              ),
            ),
            _CategoryTile(
              icon: Icons.notifications_active_outlined,
              title: '提醒',
              subtitle: '系统通知、学习提醒、自动生成时间',
              onTap: () => _open(
                context,
                '提醒',
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [PushSettingsCard(controller: controller)],
                ),
              ),
            ),
            _CategoryTile(
              icon: Icons.palette_outlined,
              title: '外观与交互',
              subtitle: '四套主题、字体大小、导航顺序',
              onTap: () => _open(
                context,
                '外观与交互',
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [
                    ThemePickerCard(controller: controller),
                    const SizedBox(height: AppSpacing.section),
                    NavOrderCard(controller: controller),
                  ],
                ),
              ),
            ),
            _CategoryTile(
              icon: Icons.cloud_outlined,
              title: '同步与账号',
              subtitle: '登录、云同步、扇贝同步、注销与本机数据',
              onTap: () => _open(
                context,
                '同步与账号',
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [
                    CloudSyncCard(controller: controller),
                    const SizedBox(height: AppSpacing.section),
                    ForumNicknameCard(controller: controller),
                    const SizedBox(height: AppSpacing.section),
                    ShanbayCard(controller: controller),
                    const SizedBox(height: AppSpacing.section),
                    const _LocalDataCard(),
                  ],
                ),
              ),
            ),
            _CategoryTile(
              icon: Icons.info_outline,
              title: '数据与关于',
              subtitle: '软件更新、回收站、新手引导、查词词库与版本',
              onTap: () => _open(
                context,
                '数据与关于',
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [
                    if (controller.signedIn &&
                        controller.accountEmail ==
                            AppController.ownerEmail) ...[
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.admin_panel_settings_outlined),
                          title: const Text('发布者管理'),
                          subtitle: const Text('外刊数量、免费积分、反馈奖励与用户反馈'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) =>
                                  PublisherAdminPage(controller: controller),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.section),
                    ],
                    const UpdateCard(),
                    const SizedBox(height: AppSpacing.section),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.delete_outline),
                        title: const Text('回收站'),
                        subtitle: const Text('删除的错词和收藏，30 天内可以恢复'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                RecycleBinPage(controller: controller),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.waving_hand_outlined),
                        title: const Text('重新查看新手引导'),
                        subtitle: const Text('栏目、查词与收藏、回声、扇贝、积分'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => OnboardingPage(
                              controller: controller,
                              firstRun: false,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.menu_book_outlined),
                        title: const Text('使用说明与词库'),
                        subtitle: const Text('账号、查词、收藏、积分规则与两个 Key'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(
                          context,
                          '使用说明与词库',
                          ListView(
                            padding: const EdgeInsets.all(AppSpacing.page),
                            children: [
                              _UsageHelpCard(controller: controller),
                              const SizedBox(height: AppSpacing.section),
                              const _DataInfoCard(),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.feedback_outlined),
                        title: const Text('意见反馈'),
                        subtitle: const Text('问题、建议直接发给发布者，成功可领积分奖励'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                FeedbackPage(controller: controller),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.share_outlined),
                        title: const Text('分享给同学'),
                        subtitle: const Text('把温故推荐给一起备考的朋友'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _shareApp(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _shareChannel = MethodChannel('wengu/share');
  static const _shareUrl =
      'https://github.com/JayCurly/woogood/releases/latest';
  static const _shareText =
      '推荐一个开源免费、无广告的英语学习 App「温故 · WooGood」，'
      '支持四六级和考研英一/英二，安卓和 Windows 都能用。\n'
      '下载：$_shareUrl';

  Future<void> _shareApp(BuildContext context) async {
    if (Platform.isAndroid) {
      try {
        await _shareChannel.invokeMethod('shareText', {'text': _shareText});
        return;
      } catch (_) {
        // 系统分享不可用时退回复制链接。
      }
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('分享给同学'),
        content: const SelectableText(_shareText),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(text: _shareText));
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('分享文案和链接已复制')),
                );
              }
            },
            child: const Text('复制'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, String title, Widget child) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// 游客 / 登录的差别、两个 Key 的用途，放在「练习与 AI」页底部。
class _UsageHelpCard extends StatelessWidget {
  const _UsageHelpCard({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final config = controller.appConfig;
    Widget line(String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: TextStyle(fontSize: 12.5, height: 1.55, color: scheme.onSurface),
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.help_outline, color: scheme.primary),
                const SizedBox(width: 8),
                Text('使用说明', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 10),
            line('游客', '数据只在本机。'),
            line('登录', '跨设备同步；每个账号有独立本机数据。'),
            line(
              '查词与收藏',
              '单词页「查词」支持英文/中文查词；收藏单词默认只进收藏夹，可在「学习」设为自动入复习，或在收藏页批量加入。',
            ),
            line(
              '免费积分',
              config.maxCredits <= 0
                  ? '免费积分暂停发放；可在「练习与 AI」填写自己的 AI Key。'
                  : '电池容量 ${config.batteryCap} 分；详细规则点「练习与 AI → 免费积分」旁问号。',
            ),
            line(
              '回声',
              '纯文字论坛，游客可读；昵称唯一，注销后释放；收藏帖子可刷新同步译文和评论。',
            ),
            line('两个 Key', 'AI Key 和扇贝 Key 都只保存在本机。'),
            line('推荐搭配', '扇贝按词书背单词，温故只复习错词。'),
          ],
        ),
      ),
    );
  }
}

/// 「同步与账号」页底部：讲清楚每个账号的本机数据怎么存。
class _LocalDataCard extends StatelessWidget {
  const _LocalDataCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.folder_outlined, color: scheme.primary),
                const SizedBox(width: 8),
                Text('本机数据', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '游客和每个登录账号各有一份本机数据，切换账号不会互相覆盖。\n'
              '退出登录会回到游客数据；账号的本机数据会保留，下次登录还在。\n'
              '登录一个新账号时，会问你要不要把这台设备上游客的错词和收藏带过去。',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _DataInfoCard extends StatelessWidget {
  const _DataInfoCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('数据与词库'),
            SizedBox(height: 8),
            Text('离线释义来自 ECDICT（MIT 许可）。'),
            SizedBox(height: 6),
            Text('扇贝数据通过 API 或 CSV 导入，只保存在你的设备与云端。'),
            SizedBox(height: 6),
            Text('AI Key 只保存在填写它的设备上，不上传云端，也不会同步到其他设备。'),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 8,
          ),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              // 设置项是"入口"不是"操作"，用强调色做点缀，主色留给按钮和选中态
              color: context.appColors.soft(context.appColors.accent),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: context.appColors.accent),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}
