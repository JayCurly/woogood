import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../services/exam_level.dart';
import '../services/onboarding.dart';
import 'theme/app_spacing.dart';

/// 首次启动的 4 屏引导。设置里也可以重新打开。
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
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8, top: 4),
                child: TextButton(
                  onPressed: _finish,
                  child: Text(widget.firstRun ? '跳过' : '关闭'),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (value) => setState(() => _index = value),
                children: [
                  _Slide(
                    icon: Icons.auto_stories_outlined,
                    title: '欢迎使用温故',
                    body: '背单词、做阅读、练写作，再加上收藏与批注，一个 App 就够了。',
                    bullets: const [
                      '单词按遗忘曲线安排复习',
                      '阅读和写作由 AI 生成，每天一篇',
                      '选中的句子和单词随手收藏',
                    ],
                  ),
                  _Slide(
                    icon: Icons.phone_android_outlined,
                    title: '先本地用，不登录也行',
                    body:
                        '不登录也能背单词，记录先存在这台设备上。'
                        '等你想在手机和电脑之间同步，再注册账号。',
                    bullets: const ['不联网也能复习', '数据只保存在本机', '想同步时随时登录'],
                  ),
                  _Slide(
                    icon: Icons.cloud_outlined,
                    title: '云同步：两台设备一份记录',
                    body:
                        '服务器地址和密钥已经填好，你只需要注册自己的账号。'
                        '每个人的账号互相看不到对方的数据。',
                    bullets: const [
                      '手机和电脑用同一个账号登录',
                      '注册时如果要求验证邮箱，去邮箱点确认链接再回来登录',
                    ],
                  ),
                  _LevelSlide(
                    level: _level,
                    onChanged: (value) => setState(() => _level = value),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                8,
                AppSpacing.page,
                20,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i <= _lastIndex; i++)
                        Container(
                          width: i == _index ? 18 : 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: i == _index
                                ? colors.primary
                                : colors.outlineVariant,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _index == _lastIndex ? _finish : _next,
                      child: Text(_index == _lastIndex ? '开始使用' : '下一步'),
                    ),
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

  Future<void> _finish() async {
    await widget.controller.setExamLevel(_level);
    await OnboardingStore.complete();
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.icon,
    required this.title,
    required this.body,
    this.bullets = const [],
  });

  final IconData icon;
  final String title;
  final String body;
  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 42, color: colors.primary),
              ),
              const SizedBox(height: 28),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                body,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              if (bullets.isNotEmpty) ...[
                const SizedBox(height: 24),
                for (final bullet in bullets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 18,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            bullet,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelSlide extends StatelessWidget {
  const _LevelSlide({required this.level, required this.onChanged});

  final ExamLevel level;
  final ValueChanged<ExamLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.flag_outlined,
                  size: 42,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                '选择你的考试目标',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                '阅读的篇幅、写作的字数和题目难度会按目标调整，之后可以在设置里改。',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (final item in ExamLevel.values)
                    ChoiceChip(
                      label: Text(item.label),
                      selected: item == level,
                      onSelected: (_) => onChanged(item),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '当前：${level.examName} · 阅读约 ${level.readingWords} 词 · 作文约 ${level.writingWords} 词',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.computer_outlined,
                      size: 20,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'AI 生成需要一台填了 Key 的电脑；手机只读取同步过来的文章和范文。',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
