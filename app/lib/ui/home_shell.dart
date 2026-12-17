import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../services/onboarding.dart';
import 'navigation/nav_section.dart';
import 'onboarding_page.dart';
import 'pages/external_posts_page.dart';
import 'pages/forum_page.dart';
import 'pages/favorites_page.dart';
import 'pages/practice_hub_page.dart';
import 'pages/settings_page.dart';
import 'pages/stats_page.dart';
import 'pages/today_page.dart';
import 'pages/word_hub_page.dart';
import 'theme/app_theme.dart';
import 'widgets/theme_mark.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  NavSection _selected = NavSection.today;
  bool _showSettings = false;
  Timer? _pushTimer;
  final _practiceKey = GlobalKey<PracticeHubPageState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_onControllerChanged);
    widget.controller.setUsageSection(_selected);
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.checkDailyPush();
      unawaited(widget.controller.loadForumDailyTopic());
      unawaited(widget.controller.loadForumNotifications(silent: true));
      if (!OnboardingStore.done && mounted) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) =>
                OnboardingPage(controller: widget.controller, firstRun: true),
          ),
        );
      }
    });
    _pushTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      widget.controller.checkDailyPush();
      unawaited(widget.controller.loadForumNotifications(silent: true));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    widget.controller.setAppActive(resumed);
    if (resumed) {
      unawaited(widget.controller.autoSync());
      unawaited(widget.controller.maybeFetchShanbayOnResume());
      unawaited(widget.controller.loadForumNotifications(silent: true));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_onControllerChanged);
    _pushTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        if (widget.controller.initializing) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final controller = widget.controller;
        final order = controller.navOrder;
        final settingsIndex = order.length;
        final currentIndex = _showSettings
            ? settingsIndex
            : order.indexOf(_selected);
        final title = _showSettings ? '学习设置' : _selected.title;

        final pages = <Widget>[];

        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;
            pages
              ..clear()
              ..addAll([
                for (final section in order) _buildPage(section, wide),
                SettingsPage(
                  key: const ValueKey('settings'),
                  controller: controller,
                ),
              ]);
            final body = Column(
              children: [
                if (controller.busy)
                  const LinearProgressIndicator(minHeight: 2),
                if (controller.generatingArticle)
                  const _GeneratingBar(
                    text: '正在生成阅读，请保持温故在前台，可以先去外刊看看',
                  )
                else if (controller.generatingWriting)
                  const _GeneratingBar(text: '正在生成写作，请保持温故在前台'),
                if (controller.reminderMessage case final message?)
                  MaterialBanner(
                    content: Text(message),
                    actions: [
                      TextButton(
                        onPressed: controller.dismissReminder,
                        child: const Text('知道了'),
                      ),
                    ],
                  ),
                if (controller.errorMessage case final message?)
                  MaterialBanner(
                    content: Text(message),
                    actions: [
                      TextButton(
                        onPressed: controller.refresh,
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                Expanded(
                  child: IndexedStack(index: currentIndex, children: pages),
                ),
              ],
            );

            if (wide) {
              final primary = Theme.of(context).colorScheme.primary;
              return Scaffold(
                appBar: AppBar(
                  title: Text(title),
                  actions: [
                    IconButton(
                      tooltip: '刷新',
                      onPressed: controller.refresh,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                body: Row(
                  children: [
                    SizedBox(
                      width: 76,
                      child: Material(
                        color: Theme.of(context).colorScheme.surface,
                        child: Column(
                          children: [
                            Expanded(
                              child: NavigationRail(
                                backgroundColor: Colors.transparent,
                                selectedIndex: _showSettings
                                    ? null
                                    : order.indexOf(_selected),
                                onDestinationSelected: (index) =>
                                    _select(order[index]),
                                labelType: NavigationRailLabelType.all,
                                minWidth: 76,
                                groupAlignment: -1,
                                destinations: [
                                  for (final section in order)
                                    NavigationRailDestination(
                                      icon: Icon(section.icon),
                                      selectedIcon: Icon(section.selectedIcon),
                                      label: Text(section.label),
                                    ),
                                ],
                              ),
                            ),
                            // 导航栏底部固定：主题切换在上，设置在左下角。
                            Divider(
                              height: 1,
                              indent: 12,
                              endIndent: 12,
                              color: Theme.of(context).dividerColor,
                            ),
                            const SizedBox(height: 4),
                            IconButton(
                              tooltip: _themeTooltip,
                              onPressed: _toggleTheme,
                              icon: ThemeMark(
                                palette: _currentPalette,
                                size: 26,
                              ),
                            ),
                            IconButton(
                              tooltip: '设置',
                              onPressed: () {
                                widget.controller.stopUsageSection();
                                setState(() => _showSettings = true);
                              },
                              style: _showSettings
                                  ? IconButton.styleFrom(
                                      backgroundColor: primary.withValues(
                                        alpha: 0.12,
                                      ),
                                    )
                                  : null,
                              icon: Icon(
                                Icons.settings,
                                color: _showSettings ? primary : null,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: body),
                  ],
                ),
              );
            }

            final mobileOrder = order
                .where(
                  (section) =>
                      section != NavSection.stats &&
                      section != NavSection.favorites,
                )
                .toList();
            return Scaffold(
              appBar: AppBar(
                title: Text(title),
                actions: [
                  IconButton(
                    tooltip: '收藏',
                    onPressed: () => _openFavorites(context),
                    icon: const Icon(Icons.bookmark_border),
                  ),
                  IconButton(
                    tooltip: '学习统计',
                    onPressed: () => _openStats(context),
                    icon: const Icon(Icons.bar_chart_outlined),
                  ),
                  IconButton(
                    tooltip: _themeTooltip,
                    onPressed: _toggleTheme,
                    icon: ThemeMark(palette: _currentPalette, size: 24),
                  ),
                  IconButton(
                    tooltip: '设置',
                    onPressed: () => _openSettings(context),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              body: body,
              bottomNavigationBar: _MobileNavBar(
                sections: mobileOrder,
                selected: _selected,
                onSelect: _select,
                onReorder: (order) => controller.setNavOrder([
                  ...order,
                  NavSection.favorites,
                  NavSection.stats,
                ]),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPage(NavSection section, bool wide) {
    final controller = widget.controller;
    switch (section) {
      case NavSection.today:
        return TodayPage(
          key: const ValueKey('today'),
          controller: controller,
          onStartReview: () => _select(NavSection.words),
          onOpenReading: () {
            _practiceKey.currentState?.selectTab(0);
            _select(NavSection.practice);
          },
          onOpenWriting: () {
            _practiceKey.currentState?.selectTab(1);
            _select(NavSection.practice);
          },
          onOpenExternal: () => _select(NavSection.external),
          onOpenForum: () => _select(NavSection.forum),
          onOpenStats: () =>
              wide ? _select(NavSection.stats) : _openStats(context),
        );
      case NavSection.words:
        return WordHubPage(
          key: const ValueKey('words'),
          controller: controller,
          active: !_showSettings && _selected == NavSection.words,
        );
      case NavSection.favorites:
        return FavoritesPage(
          key: const ValueKey('favorites'),
          controller: controller,
        );
      case NavSection.practice:
        return PracticeHubPage(key: _practiceKey, controller: controller);
      case NavSection.external:
        return ExternalPostsPage(
          key: const ValueKey('external'),
          controller: controller,
        );
      case NavSection.forum:
        return ForumPage(key: const ValueKey('forum'), controller: controller);
      case NavSection.stats:
        return StatsPage(key: const ValueKey('stats'), controller: controller);
    }
  }

  bool _wasGeneratingArticle = false;

  void _onControllerChanged() {
    final generating = widget.controller.generatingArticle;
    final finished = _wasGeneratingArticle && !generating;
    _wasGeneratingArticle = generating;
    if (!finished || !mounted) return;
    if (widget.controller.article == null) return;
    if (_selected == NavSection.practice) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('阅读练习已生成'),
        action: SnackBarAction(
          label: '查看',
          onPressed: () => _select(NavSection.practice),
        ),
      ),
    );
  }

  void _select(NavSection section) {
    setState(() {
      _selected = section;
      _showSettings = false;
    });
    widget.controller.setUsageSection(section);
    if (section == NavSection.stats) {
      unawaited(widget.controller.refreshUsage());
    }
  }

  void _openFavorites(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('收藏')),
          body: FavoritesPage(controller: widget.controller),
        ),
      ),
    );
  }

  void _openStats(BuildContext context) {
    unawaited(widget.controller.refreshUsage());
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('学习统计')),
          body: StatsPage(controller: widget.controller),
        ),
      ),
    );
  }

  AppPalette get _currentPalette => AppPalette.byId(widget.controller.themeId);

  AppPalette get _nextPalette {
    final index = AppPalette.all.indexOf(_currentPalette);
    return AppPalette.all[(index + 1) % AppPalette.all.length];
  }

  String get _themeTooltip {
    final current = _currentPalette;
    final target = _nextPalette;
    return '当前：${current.label}（${current.subtitle}）\n'
        '点击切换到 ${target.label}（${target.subtitle}）';
  }

  void _toggleTheme() {
    widget.controller.setTheme(_nextPalette.id);
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('学习设置')),
          body: SettingsPage(controller: widget.controller),
        ),
      ),
    );
  }
}

/// 生成期间在顶部显示一条细提示，允许用户先去别的页面。
class _GeneratingBar extends StatelessWidget {
  const _GeneratingBar({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Material(
      color: primary.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: 12, color: primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _MobileNavBar extends StatelessWidget {
  const _MobileNavBar({
    required this.sections,
    required this.selected,
    required this.onSelect,
    required this.onReorder,
  });

  final List<NavSection> sections;
  final NavSection selected;
  final ValueChanged<NavSection> onSelect;
  final ValueChanged<List<NavSection>> onReorder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      child: SafeArea(
        top: false,
        child: Container(
          height: 62,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: Theme.of(context).dividerColor),
            ),
          ),
          child: Row(
            children: [
              for (var index = 0; index < sections.length; index++)
                Expanded(
                  child: DragTarget<NavSection>(
                    onAcceptWithDetails: (details) {
                      final from = sections.indexOf(details.data);
                      if (from < 0 || from == index) return;
                      final next = [...sections];
                      next.removeAt(from);
                      next.insert(index.clamp(0, next.length), details.data);
                      onReorder(next);
                    },
                    builder: (context, candidate, rejected) {
                      final active = selected == sections[index];
                      final item = _NavItem(
                        section: sections[index],
                        active: active,
                        highlighted: candidate.isNotEmpty,
                        onTap: () => onSelect(sections[index]),
                      );
                      return LongPressDraggable<NavSection>(
                        data: sections[index],
                        feedback: Material(
                          color: Colors.transparent,
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: scheme.primary,
                            child: Icon(
                              sections[index].selectedIcon,
                              color: scheme.onPrimary,
                            ),
                          ),
                        ),
                        childWhenDragging: Opacity(opacity: 0.35, child: item),
                        child: item,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.section,
    required this.active,
    required this.highlighted,
    required this.onTap,
  });

  final NavSection section;
  final bool active;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = active ? scheme.primary : scheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Container(
        color: highlighted ? scheme.primary.withValues(alpha: 0.06) : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(active ? section.selectedIcon : section.icon, color: color),
            const SizedBox(height: 2),
            Text(section.label, style: TextStyle(fontSize: 10, color: color)),
          ],
        ),
      ),
    );
  }
}
