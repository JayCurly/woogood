import 'package:material_ui/material_ui.dart';

/// 主导航的六个板块。顺序可由用户在设置里调整。
enum NavSection {
  today(
    id: 'today',
    label: '今日',
    title: '今日学习',
    icon: Icons.today_outlined,
    selectedIcon: Icons.today,
  ),
  words(
    id: 'words',
    label: '单词',
    title: '单词',
    icon: Icons.school_outlined,
    selectedIcon: Icons.school,
  ),
  favorites(
    id: 'favorites',
    label: '收藏',
    title: '收藏',
    icon: Icons.bookmark_border,
    selectedIcon: Icons.bookmark,
  ),
  practice(
    id: 'practice',
    label: '练习',
    title: '阅读与写作',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book,
  ),
  external(
    id: 'external',
    label: '外刊',
    title: '每日外刊',
    icon: Icons.newspaper_outlined,
    selectedIcon: Icons.newspaper,
  ),
  forum(
    id: 'forum',
    label: '回声',
    title: '回声 · Echo',
    icon: Icons.forum_outlined,
    selectedIcon: Icons.forum,
  ),
  stats(
    id: 'stats',
    label: '统计',
    title: '学习统计',
    icon: Icons.bar_chart_outlined,
    selectedIcon: Icons.bar_chart,
  );

  const NavSection({
    required this.id,
    required this.label,
    required this.title,
    required this.icon,
    required this.selectedIcon,
  });

  final String id;
  final String label;
  final String title;
  final IconData icon;
  final IconData selectedIcon;

  static const defaultOrder = [
    NavSection.today,
    NavSection.words,
    NavSection.favorites,
    NavSection.practice,
    NavSection.external,
    NavSection.forum,
    NavSection.stats,
  ];

  /// 手机底部导航固定显示的 5 个栏目（收藏移到右上角，统计也在右上角）。
  static const mobileBottomOrder = [
    NavSection.today,
    NavSection.words,
    NavSection.practice,
    NavSection.external,
    NavSection.forum,
  ];

  static NavSection? byId(String id) {
    for (final section in values) {
      if (section.id == id) return section;
    }
    return null;
  }

  /// 补齐缺失项、去掉重复项，保证导航里六个板块都出现且只出现一次。
  static List<NavSection> normalize(Iterable<NavSection> order) {
    final result = <NavSection>[];
    for (final section in order) {
      if (!result.contains(section)) result.add(section);
    }
    for (final section in defaultOrder) {
      if (!result.contains(section)) result.add(section);
    }
    return result;
  }
}
