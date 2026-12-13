import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../services/exam_level.dart';
import '../services/onboarding.dart';
import 'theme/app_spacing.dart';

/// 首次启动的引导。设置里也可以重新打开。
///
/// 先选目标，再讲清楚「怎么用」「记录怎么同步」「AI 在哪儿填」，不去堆功能介绍。
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.controller,
    this.firstRun = false,
  });

  final AppController controller;
  final bool firstRun;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pages = PageController();
  var _index = 0;
  late ExamLevel _level = widget.controller.examLevel;

  static const _lastIndex = 3;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
              child: Row(
                children: [
                  Text(
                    '温故',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                  const Spacer(),
                  if (_index < _lastIndex)
                    TextButton(
                      onPressed: _finish,
                      child: Text(widget.firstRun ? '跳过' : '关闭'),
                    )
                  else
                    const SizedBox(height: 40),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (value) => setState(() => _index = value),
                children: [
                  _GoalSlide(
                    level: _level,
                    onChanged: (value) => setState(() => _level = value),
                  ),
                  const _LoopSlide(),
                  const _SyncSlide(),
                  const _AiSlide(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i <= _lastIndex; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: i == _index ? 20 : 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: i == _index
                                ? scheme.primary
                                : scheme.outlineVariant,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (_index > 0)
                        OutlinedButton(
                          onPressed: _back,
                          child: const Text('上一步'),
                        ),
                      if (_index > 0) const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _index == _lastIndex ? _finish : _next,
                          child: Text(_index == _lastIndex ? '开始使用' : '下一步'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _next() {
    _pages.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  void _back() {
    _pages.previousPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  Future<void> _finish() async {
    await widget.controller.setExamLevel(_level);
    await OnboardingStore.complete();
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

/// 每一屏共用的骨架：图标、标题、正文、内容区。
class _SlideScaffold extends StatelessWidget {
  const _SlideScaffold({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 30, color: scheme.primary),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
              ),
              if (child != null) ...[const SizedBox(height: 24), child!],
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalSlide extends StatelessWidget {
  const _GoalSlide({required this.level, required this.onChanged});

  final ExamLevel level;
  final ValueChanged<ExamLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _SlideScaffold(
      icon: Icons.flag_outlined,
      title: '先选你的目标',
      subtitle: '阅读篇幅、作文词数和题目难度都按它来，之后可以在设置里改。',
      child: Column(
        children: [
          for (final item in ExamLevel.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => onChanged(item),
                borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: item == level
                        ? scheme.primary.withValues(alpha: 0.08)
                        : null,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.buttonRadius,
                    ),
                    border: Border.all(
                      color: item == level
                          ? scheme.primary
                          : scheme.outlineVariant,
                      width: item == level ? 1.6 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item == level
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        size: 20,
                        color: item == level ? scheme.primary : scheme.outline,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.examName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '阅读约 ${item.readingWords} 词 · 作文约 ${item.writingWords} 词',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LoopSlide extends StatelessWidget {
  const _LoopSlide();

  @override
  Widget build(BuildContext context) {
    return const _SlideScaffold(
      icon: Icons.today_outlined,
      title: '每天三步：背、读、写',
      subtitle: '不用自己安排，首页会给一份当天的计划。',
      child: Column(
        children: [
          _MiniRow(
            icon: Icons.checklist_rounded,
            title: '今日计划',
            detail: '按剩余时间排好要背的词，做完就结束',
          ),
          _MiniRow(
            icon: Icons.school_outlined,
            title: '单词复习',
            detail: '三档自评：不认识 / 模糊 / 认识',
          ),
          _MiniRow(
            icon: Icons.menu_book_outlined,
            title: '阅读与写作',
            detail: '每天一篇，答完题可以看逐段中文翻译',
          ),
        ],
      ),
    );
  }
}

class _SyncSlide extends StatelessWidget {
  const _SyncSlide();

  @override
  Widget build(BuildContext context) {
    return const _SlideScaffold(
      icon: Icons.devices_outlined,
      title: '记录跟着你走',
      subtitle: '手机和电脑用同一个账号，背到哪同步到哪。',
      child: Column(
        children: [
          _MiniRow(
            icon: Icons.offline_bolt_outlined,
            title: '不登录也能用',
            detail: '只在一台设备用，不登录也不缺功能；登录只是为了跨设备',
          ),
          _MiniRow(
            icon: Icons.person_outline,
            title: '注册自己的账号',
            detail: '服务器已内置，填邮箱密码即可；账号之间互不可见',
          ),
          _MiniRow(
            icon: Icons.lock_outline,
            title: 'AI Key 不在云端',
            detail: '只留在填写它的设备上，不会同步给别人',
          ),
        ],
      ),
    );
  }
}

class _AiSlide extends StatelessWidget {
  const _AiSlide();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _SlideScaffold(
      icon: Icons.auto_awesome_outlined,
      title: 'AI 是可选加速器',
      subtitle: '手机、电脑都能填 Key 生成；不填也能背单词、做已同步的题。',
      child: Column(
        children: [
          const _MiniRow(
            icon: Icons.devices_other_outlined,
            title: '任何设备都能生成',
            detail: '设置 → AI 与云同步，填 Base URL、Key 和模型名',
          ),
          const _MiniRow(
            icon: Icons.sync,
            title: '只填一台也行',
            detail: '另一台不填 Key，直接读同步过来的文章和范文',
          ),
          const _MiniRow(
            icon: Icons.sync_alt,
            title: '扇贝 Key 可选',
            detail: '数据与关于 → 扇贝同步，自动拉今天的错词',
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '所有 AI 开关默认关闭，不启用不产生费用；Key 只存在填它的那台设备上。',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniRow extends StatelessWidget {
  const _MiniRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: scheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
