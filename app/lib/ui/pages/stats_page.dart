import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/study_models.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/usage_charts.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key, required this.controller});

  final AppController controller;

  /// 去掉开头连续没有复习记录的日子；如果全是空的，就保留原样显示空图。
  static List<DailyReviewStat> _trimLeadingEmpty(List<DailyReviewStat> days) {
    var start = 0;
    while (start < days.length - 1 && days[start].reviewed == 0) {
      start++;
    }
    // 全都没有记录时保留完整区间，避免图表只剩一天。
    if (days[start].reviewed == 0) return days;
    return start == 0 ? days : days.sublist(start);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final stats = controller.statistics;
        if (stats == null) {
          return const Center(child: CircularProgressIndicator());
        }
        // 图表从第一次有记录的那天开始画，不要留一大段空白在左边。
        final chartDays = _trimLeadingEmpty(stats.days);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.page),
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 780 ? 4 : 2;
                    final width =
                        (constraints.maxWidth - 12 * (columns - 1)) / columns;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: width,
                          child: _Metric(
                            label: '累计复习',
                            value: '${stats.totalReviews}',
                            unit: '次',
                            icon: Icons.school,
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: _Metric(
                            label: '正确率',
                            value: (stats.accuracy * 100).toStringAsFixed(1),
                            unit: '%',
                            icon: Icons.verified_outlined,
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: _Metric(
                            label: '连续学习',
                            value: '${stats.streakDays}',
                            unit: '天',
                            icon: Icons.local_fire_department_outlined,
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: _Metric(
                            label: '已开始复习',
                            value: '${stats.learnedWords}',
                            unit: '/${stats.totalWords}',
                            icon: Icons.menu_book_outlined,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                _RatingBreakdownCard(stats: stats),
                const SizedBox(height: 16),
                UsageTimeCard(days: controller.usageDays),
                const SizedBox(height: 16),
                UsageTableCard(days: controller.usageDays),
                const SizedBox(height: 16),
                _ChartCard(
                  title: '近 14 天复习量',
                  subtitle: '从有记录的第一天开始排，最多 14 天',
                  legend: [
                    _Legend(color: context.appColors.success, text: '认识'),
                    _Legend(color: context.appColors.warning, text: '模糊'),
                    _Legend(color: context.appColors.danger, text: '不认识'),
                  ],
                  child: _ReviewBarChart(days: chartDays),
                ),
                const SizedBox(height: 16),
                _ChartCard(
                  title: '正确率趋势',
                  subtitle: '认识次数 ÷ 当天复习次数；模糊不计为正确',
                  child: _AccuracyLineChart(days: chartDays),
                ),
                const SizedBox(height: 16),
                _ChartCard(
                  title: '高频错词',
                  subtitle: '可切换按 App 错误次数或扇贝不认识次数排序',
                  child: _TopWordBars(words: stats.topWords),
                ),
                if (stats.isEmpty) ...[
                  const SizedBox(height: 16),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.card),
                      child: Text('还没有复习记录。完成几次复习后，这里会出现图表。'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RatingBreakdownCard extends StatelessWidget {
  const _RatingBreakdownCard({required this.stats});

  final StatisticsData stats;

  @override
  Widget build(BuildContext context) {
    final total = stats.ratingTotal;
    final colors = context.appColors;
    final slices = <(String, int, Color)>[
      ('不认识', stats.againCount, colors.danger),
      ('模糊', stats.hardCount, colors.warning),
      ('认识', stats.goodCount, colors.success),
    ];

    return _ChartCard(
      title: '复习评价占比',
      subtitle: total == 0 ? '完成复习后显示三档占比' : '按全部历史评价统计，共 $total 次',
      child: total == 0
          ? const SizedBox(height: 180, child: Center(child: Text('还没有评价记录')))
          : LayoutBuilder(
              builder: (context, constraints) {
                final pie = SizedBox(
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 56,
                          startDegreeOffset: -90,
                          borderData: FlBorderData(show: false),
                          sections: [
                            for (final (_, count, color) in slices)
                              if (count > 0)
                                PieChartSectionData(
                                  value: count.toDouble(),
                                  color: color,
                                  radius: 34,
                                  showTitle: true,
                                  title: '${(count * 100 / total).round()}%',
                                  titleStyle: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$total',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(
                            '次评价',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                );

                final legend = [
                  for (final (label, count, color) in slices)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(label, style: const TextStyle(fontSize: 13)),
                          const SizedBox(width: 8),
                          Text(
                            '$count 次 · ${(count * 100 / total).round()}%',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                ];

                if (constraints.maxWidth < 520) {
                  return Column(
                    children: [
                      pie,
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 18,
                        runSpacing: 4,
                        children: legend,
                      ),
                    ],
                  );
                }
                return SizedBox(
                  height: 220,
                  child: Row(
                    children: [
                      Expanded(flex: 3, child: pie),
                      Expanded(
                        flex: 2,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: legend,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _ReviewBarChart extends StatelessWidget {
  const _ReviewBarChart({required this.days});

  final List<DailyReviewStat> days;

  @override
  Widget build(BuildContext context) {
    final maxValue = days.fold<int>(
      0,
      (value, day) => day.reviewed > value ? day.reviewed : value,
    );
    final maxY = (maxValue < 5 ? 5 : (maxValue * 1.25).ceil()).toDouble();

    return SizedBox(
      height: 240,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY <= 10 ? 2 : (maxY / 4).ceilToDouble(),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipColor: (group) =>
                  Theme.of(context).colorScheme.inverseSurface,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final day = days[group.x];
                return BarTooltipItem(
                  '${day.day.month}/${day.day.day}\n'
                  '认识 ${day.good} · 模糊 ${day.hard} · 不认识 ${day.again}',
                  TextStyle(
                    color: Theme.of(context).colorScheme.onInverseSurface,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: maxY <= 10 ? 2 : (maxY / 4).ceilToDouble(),
                getTitlesWidget: (value, meta) => Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= days.length) {
                    return const SizedBox.shrink();
                  }
                  // 每隔 2 天显示一次日期，避免拥挤。
                  if (index % 3 != 0 && index != days.length - 1) {
                    return const SizedBox.shrink();
                  }
                  final day = days[index].day;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${day.day}',
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var index = 0; index < days.length; index++)
              BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: days[index].reviewed.toDouble(),
                    width: 12,
                    borderRadius: BorderRadius.circular(3),
                    rodStackItems: [
                      BarChartRodStackItem(
                        0,
                        days[index].good.toDouble(),
                        context.appColors.success,
                      ),
                      BarChartRodStackItem(
                        days[index].good.toDouble(),
                        (days[index].good + days[index].hard).toDouble(),
                        context.appColors.warning,
                      ),
                      BarChartRodStackItem(
                        (days[index].good + days[index].hard).toDouble(),
                        days[index].reviewed.toDouble(),
                        context.appColors.danger,
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _AccuracyLineChart extends StatelessWidget {
  const _AccuracyLineChart({required this.days});

  final List<DailyReviewStat> days;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    for (var index = 0; index < days.length; index++) {
      final day = days[index];
      if (day.reviewed == 0) continue;
      spots.add(FlSpot(index.toDouble(), day.accuracy * 100));
    }

    if (spots.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('最近 14 天还没有复习记录')),
      );
    }

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 100,
          minX: 0,
          maxX: (days.length - 1).toDouble(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 25,
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipColor: (spot) =>
                  Theme.of(context).colorScheme.inverseSurface,
              getTooltipItems: (touchedSpots) => [
                for (final spot in touchedSpots)
                  LineTooltipItem(
                    _tooltipText(spot),
                    TextStyle(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 38,
                interval: 25,
                getTitlesWidget: (value, meta) => Text(
                  '${value.toInt()}%',
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 3,
                getTitlesWidget: (value, meta) {
                  final index = value.round();
                  if (index < 0 || index >= days.length) {
                    return const SizedBox.shrink();
                  }
                  final day = days[index].day;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${day.day}',
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              barWidth: 3,
              color: Theme.of(context).colorScheme.primary,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Theme.of(context).colorScheme.primary
                    .withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 提示框只保留一位小数，并带日期，避免手机上溢出一长串数字。
  String _tooltipText(LineBarSpot spot) {
    final index = spot.x.round().clamp(0, days.length - 1);
    final day = days[index].day;
    return '${day.month}/${day.day}\n正确率 ${spot.y.toStringAsFixed(1)}%';
  }
}

enum _WordSort {
  total('综合'),
  app('App'),
  shanbay('扇贝');

  const _WordSort(this.label);

  final String label;

  int valueOf(TopWordStat word) => switch (this) {
    _WordSort.total => word.weight,
    _WordSort.app => word.appWrong,
    _WordSort.shanbay => word.shanbayUnknown,
  };
}

class _TopWordBars extends StatefulWidget {
  const _TopWordBars({required this.words});

  final List<TopWordStat> words;

  @override
  State<_TopWordBars> createState() => _TopWordBarsState();
}

class _TopWordBarsState extends State<_TopWordBars> {
  var _sort = _WordSort.total;

  @override
  Widget build(BuildContext context) {
    final visible = widget.words.where((word) => word.weight > 0).toList()
      ..sort((a, b) => _sort.valueOf(b).compareTo(_sort.valueOf(a)));
    if (visible.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Text('还没有错词数据'),
      );
    }

    final maxValue = _sort.valueOf(visible.first).toDouble();
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final mode in _WordSort.values)
              ChoiceChip(
                label: Text('按${mode.label}'),
                selected: _sort == mode,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => setState(() => _sort = mode),
              ),
          ],
        ),
        const SizedBox(height: 14),
        for (final word in visible.take(6))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    word.word,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final value = _sort.valueOf(word);
                      final ratio = maxValue == 0 ? 0.0 : value / maxValue;
                      return Stack(
                        children: [
                          Container(
                            height: 18,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          Container(
                            height: 18,
                            width:
                                constraints.maxWidth * ratio.clamp(0.02, 1.0),
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 96,
                  child: Text(
                    _sort == _WordSort.total
                        ? 'App ${word.appWrong} / 扇贝 ${word.shanbayUnknown}'
                        : '${_sort.label} ${_sort.valueOf(word)} 次',
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.legend = const [],
  });

  final String title;
  final String subtitle;
  final Widget child;
  final List<_Legend> legend;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                ...legend,
              ],
            ),
            const SizedBox(height: 16),
            child,
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: context.appColors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        value,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(width: 2),
                      Text(unit, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
