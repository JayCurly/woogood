import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../services/app_config.dart';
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

  static const _lastIndex = 5;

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
                  _NavSlide(config: widget.controller.appConfig),
                  const _LoopSlide(),
                  const _ShanbaySlide(),
                  const _SyncSlide(),
                  _AiSlide(config: widget.controller.appConfig),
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

class _NavSlide extends StatelessWidget {
  const _NavSlide({required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final featureText = config.featureCount > 0
        ? ' + ${config.featureCount} 篇人文栏目'
        : '';
    return _SlideScaffold(
      icon: Icons.apps_outlined,
      title: '五个栏目，各管一件事',
      subtitle: '五个栏目，导航顺序可以在「设置 → 外观与交互」里调整。',
      child: Column(
        children: [
          const _MiniRow(
            icon: Icons.today_outlined,
            title: '今日',
            detail: '当天的计划、完成度、连续天数，点一下就开始',
          ),
          const _MiniRow(
            icon: Icons.school_outlined,
            title: '单词',
            detail: '错词复习，三档自评；点「中文释义」可切成英文',
          ),
          const _MiniRow(
            icon: Icons.edit_note_outlined,
            title: '练习',
            detail: '阅读、完形、七选五和写作素材，按目标出题',
          ),
          _MiniRow(
            icon: Icons.newspaper_outlined,
            title: '外刊',
            detail: '每天 ${config.newsCount} 篇新闻$featureText，可离线查词、看译文',
          ),
          const _MiniRow(
            icon: Icons.forum_outlined,
            title: '回声',
            detail: '纯文字英语论坛，可发帖、评论、AI 翻译和写作建议',
          ),
          const _MiniRow(
            icon: Icons.bookmark_border,
            title: '收藏',
            detail: '在手机右上角的书签进入：单词、句子、文章、整套题目都在这里',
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
      icon: Icons.repeat_rounded,
      title: '每天这样用',
      subtitle: '扇贝负责背词书，温故只复习你点过「不认识」的错词。',
      child: Column(
        children: [
          _MiniRow(
            icon: Icons.phone_android,
            title: '先在扇贝背今天的新词',
            detail: '点过「不认识」的词会进到温故的错词库',
          ),
          _MiniRow(
            icon: Icons.school_outlined,
            title: '回到温故复习错词',
            detail: '三档自评：不认识 / 模糊 / 认识',
          ),
          _MiniRow(
            icon: Icons.menu_book_outlined,
            title: '有余力再做练习和外刊',
            detail: '每天一篇阅读或一段外刊，培养手感',
          ),
        ],
      ),
    );
  }
}

class _ShanbaySlide extends StatelessWidget {
  const _ShanbaySlide();

  @override
  Widget build(BuildContext context) {
    return const _SlideScaffold(
      icon: Icons.sync_alt,
      title: '推荐绑定扇贝 API',
      subtitle: '把扇贝的错词自动拉过来，不用每天导出 CSV。',
      child: Column(
        children: [
          _MiniRow(
            icon: Icons.link,
            title: '在扇贝领取 API Key',
            detail: '扇贝网页版「Skill」页面复制，30 天有效',
          ),
          _MiniRow(
            icon: Icons.settings_outlined,
            title: '填到温故里',
            detail: '设置 → 数据与关于 → 扇贝同步',
          ),
          _MiniRow(
            icon: Icons.autorenew,
            title: '保存一次就算续期',
            detail: 'Key 快到期时设置页会提醒，重新保存即可',
          ),
          _MiniRow(
            icon: Icons.file_upload_outlined,
            title: '不想绑也能用',
            detail: '单词页仍然可以手动导入扇贝 CSV',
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
      subtitle: '登录同一个账号，换设备也能接着背。',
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
  const _AiSlide({required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _SlideScaffold(
      icon: Icons.auto_awesome_outlined,
      title: 'AI 是可选加速器',
      subtitle: '每台设备都能单独填 Key 生成；登录后还有每日免费积分。',
      child: Column(
        children: [
          _MiniRow(
            icon: Icons.toll_outlined,
            title: '免费积分',
            detail: config.maxCredits <= 0
                ? '免费积分暂时暂停发放，可以在设置里填写自己的 AI Key'
                : '电池最多 ${config.batteryCap} 分：每天基础 ${config.dailyBase} 分，'
                      '用满 15 分钟再 +${config.activeBonus}；发帖和收到互动可继续充电；'
                      '阅读/写作 5 分，补词 1 分/词',
          ),
          const _MiniRow(
            icon: Icons.devices_other_outlined,
            title: '用自己的 Key',
            detail: '设置 → 练习与 AI，填 Base URL、Key 和模型名',
          ),
          const _MiniRow(
            icon: Icons.sync,
            title: '只填一台也行',
            detail: '另一台不填 Key，直接读同步过来的文章和范文',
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
              '先用免费积分，不够才用你自己的 Key；所有 AI 开关默认关闭，不启用不产生费用。',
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
