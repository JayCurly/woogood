import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../onboarding_page.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/ai_settings_card.dart';
import '../widgets/cloud_sync_card.dart';
import '../widgets/nav_order_card.dart';
import '../widgets/push_settings_card.dart';
import '../widgets/review_keys_card.dart';
import '../widgets/shanbay_card.dart';
import '../widgets/theme_picker_card.dart';
import '../widgets/update_card.dart';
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
              title: '学习计划',
              subtitle: '每日时长、复习上限、记忆保持率、发音',
              onTap: () => _open(
                context,
                '学习计划',
                StudyPlanSettings(controller: controller),
              ),
            ),
            _CategoryTile(
              icon: Icons.keyboard_outlined,
              title: '复习与快捷键',
              subtitle: '显示答案与三档评价的按键',
              onTap: () => _open(
                context,
                '复习与快捷键',
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [ReviewKeysCard(controller: controller)],
                ),
              ),
            ),
            _CategoryTile(
              icon: Icons.palette_outlined,
              title: '外观与导航',
              subtitle: '四套主题、字体大小、导航顺序',
              onTap: () => _open(
                context,
                '外观与导航',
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
              icon: Icons.notifications_active_outlined,
              title: '推送提醒',
              subtitle: '自动生成、阅读/写作时间、学习提醒',
              onTap: () => _open(
                context,
                '推送提醒',
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [PushSettingsCard(controller: controller)],
                ),
              ),
            ),
            _CategoryTile(
              icon: Icons.cloud_outlined,
              title: 'AI 与云同步',
              subtitle: 'AI 接口、阅读/写作开关、Supabase 账号',
              onTap: () => _open(
                context,
                'AI 与云同步',
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [
                    AiSettingsCard(controller: controller),
                    const SizedBox(height: AppSpacing.section),
                    CloudSyncCard(controller: controller),
                    const SizedBox(height: AppSpacing.section),
                    const _UsageHelpCard(),
                  ],
                ),
              ),
            ),
            _CategoryTile(
              icon: Icons.info_outline,
              title: '数据与关于',
              subtitle: '词库来源、隐私与版本信息',
              onTap: () => _open(
                context,
                '数据与关于',
                ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [
                    const UpdateCard(),
                    const SizedBox(height: AppSpacing.section),
                    ShanbayCard(controller: controller),
                    const SizedBox(height: AppSpacing.section),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.waving_hand_outlined),
                        title: const Text('重新查看新手引导'),
                        subtitle: const Text('云同步、学习目标、AI 只在本机'),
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
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.card),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('数据与词库'),
                            SizedBox(height: 8),
                            Text('离线释义来自 ECDICT（MIT 许可）。'),
                            SizedBox(height: 6),
                            Text('扇贝数据通过本地 CSV 快照导入，仅保存在你的设备与云端。'),
                            SizedBox(height: 6),
                            Text('AI Key 只保存在填写它的设备上，不上传云端，也不会同步到其他设备。'),
                          ],
                        ),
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

/// 游客 / 登录的差别、两个 Key 的用途，放在 AI 与云同步页底部。
class _UsageHelpCard extends StatelessWidget {
  const _UsageHelpCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget line(String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 6, color: scheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.55,
                  color: scheme.onSurface,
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
          ),
        ],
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
            line('游客', '单词复习、错词库、收藏、外刊阅读都能用；数据只在本机，没有云同步和免费积分。'),
            line('登录', '错词、文章、范文、收藏、批注在设备之间同步；每个账号的本机数据互相独立。'),
            line('免费积分', '每天首次打开 20 分，当天用满 15 分钟再 +10；阅读/写作 5 分，补词/翻译 1 分，每天 0 点重置。积分用完才用自己的 Key。'),
            line('AI Key', '只保存在本机。开启后才能用 AI 出题、写作和补词；不会自动生成，自动时间在「推送提醒」里设。'),
            line('扇贝 Key', '只保存在本机。用来拉取扇贝今日错词，不再需要导出 CSV；保存一次算续期，第 27 天会提醒。'),
            line('推荐搭配', '每天先在扇贝按词书背单词，再回到这里复习错词、做一篇外刊阅读，效果最好。'),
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
