import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../services/onboarding.dart';
import 'navigation/nav_section.dart';
import 'onboarding_page.dart';
import 'pages/external_posts_page.dart';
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

class _HomeShellState extends State<HomeShell> {
  NavSection _selected = NavSection.today;
  bool _showSettings = false;
  Timer? _pushTimer;
  final _practiceKey = GlobalKey<PracticeHubPageState>();

  @override
  void initState() {
    super.initState();
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.checkDailyPush();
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
    });
  }

  @override
  void dispose() {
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
                  // 手机上左右滑动切换板块；平板/电脑保持原样。
                  child: wide
                      ? IndexedStack(index: currentIndex, children: pages)
                      : GestureDetector(
                          onHorizontalDragEnd: (details) {
                            final velocity = details.primaryVelocity ?? 0;
                            if (velocity.abs() < 80) return;
                            _swipePages(velocity < 0 ? 1 : -1);
                          },
                          child: IndexedStack(
                            index: currentIndex,
                            children: pages,
                          ),
                        ),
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
                              onPressed: () =>
                                  setState(() => _showSettings = true),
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
                .where((section) => section != NavSection.stats)
                .toList();
            return Scaffold(
              appBar: AppBar(
                title: Text(title),
                actions: [
                  IconButton(
                    tooltip: '刷新',
                    onPressed: controller.refresh,
                    icon: const Icon(Icons.refresh),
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
                onReorder: (order) =>
                    controller.setNavOrder([...order, NavSection.stats]),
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
          onOpenStats: () =>
              wide ? _select(NavSection.stats) : _openStats(context),
        );
      case NavSection.words:
        return WordHubPage(
          key: const ValueKey('words'),
          controller: controller,
          active: !_showSettings && _selected == NavSection.words,
          onSwipeSection: _swipePages,
        );
      case NavSection.favorites:
        return FavoritesPage(
          key: const ValueKey('favorites'),
          controller: controller,
        );
      case NavSection.practice:
        return PracticeHubPage(
          key: _practiceKey,
          controller: controller,
          onSwipeSection: _swipePages,
        );
      case NavSection.external:
        return ExternalPostsPage(
          key: const ValueKey('external'),
          controller: controller,
        );
      case NavSection.stats:
        return StatsPage(key: const ValueKey('stats'), controller: controller);
    }
  }

  void _select(NavSection section) {
    setState(() {
      _selected = section;
      _showSettings = false;
    });
  }

  void _swipePages(int direction) {
    final order = widget.controller.navOrder
        .where((section) => section != NavSection.stats)
        .toList();
    final index = order.indexOf(_selected);
    if (index < 0) return;
    final next = (index + direction).clamp(0, order.length - 1);
    if (next != index) _select(order[next]);
  }

  void _openStats(BuildContext context) {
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

/// 手机底部导航：一行图标，长按拖动换位。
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
