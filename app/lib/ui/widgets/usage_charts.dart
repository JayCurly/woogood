import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/study_models.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// 今日 / 本周的时间分布：两个扁平的实心饼，用折线引出数据。
class UsageTimeCard extends StatelessWidget {
  const UsageTimeCard({super.key, required this.days});

  final List<DailyUsageEntry> days;

  @override
  Widget build(BuildContext context) {
    final today = days.isEmpty ? null : days.first;
    final week = _sum(days.take(7));
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final todayChart = _UsagePie(
      title: '今日',
      words: today?.wordsMinutes ?? 0,
      practice: today?.practiceMinutes ?? 0,
      external: today?.externalMinutes ?? 0,
      wordColor: scheme.primary,
      practiceColor: colors.accent,
      externalColor: colors.success,
    );
    final weekChart = _UsagePie(
      title: '本周',
      words: week.wordsMinutes,
      practice: week.practiceMinutes,
      external: week.externalMinutes,
      wordColor: scheme.primary,
      practiceColor: colors.accent,
      externalColor: colors.success,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('时间分布', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '今天和最近 7 天，分别花在单词、练习和外刊上的时间（分钟）。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 700) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: todayChart),
                      const SizedBox(width: 16),
                      Expanded(child: weekChart),
                    ],
                  );
                }
                return Column(
                  children: [todayChart, const SizedBox(height: 12), weekChart],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static _Minutes _sum(Iterable<DailyUsageEntry> entries) {
    var words = 0;
    var practice = 0;
    var external = 0;
    for (final entry in entries) {
      words += entry.wordsMinutes;
      practice += entry.practiceMinutes;
      external += entry.externalMinutes;
    }
    return _Minutes(words, practice, external);
  }
}

class _Minutes {
  const _Minutes(this.wordsMinutes, this.practiceMinutes, this.externalMinutes);

  final int wordsMinutes;
  final int practiceMinutes;
  final int externalMinutes;

  int get total => wordsMinutes + practiceMinutes + externalMinutes;
}

class _UsagePie extends StatelessWidget {
  const _UsagePie({
    required this.title,
    required this.words,
    required this.practice,
    required this.external,
    required this.wordColor,
    required this.practiceColor,
    required this.externalColor,
  });

  final String title;
  final int words;
  final int practice;
  final int external;
  final Color wordColor;
  final Color practiceColor;
  final Color externalColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = words + practice + external;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(
              total == 0 ? '—' : '$total 分钟',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 150,
          width: double.infinity,
          child: CustomPaint(
            painter: _UsagePiePainter(
              slices: [
                if (words > 0) _PieSlice('单词', words, wordColor),
                if (practice > 0) _PieSlice('练习', practice, practiceColor),
                if (external > 0) _PieSlice('外刊', external, externalColor),
              ],
              total: total,
              textColor: scheme.onSurface,
              mutedColor: context.appColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

class _PieSlice {
  const _PieSlice(this.label, this.minutes, this.color);

  final String label;
  final int minutes;
  final Color color;
}

class _PieLabel {
  _PieLabel(this.slice, this.mid, this.edge);

  final _PieSlice slice;
  final double mid;
  final Offset edge;
  Offset anchor = Offset.zero;
  double endX = 0;
  double labelY = 0;
  int dir = 1;
}

class _UsagePiePainter extends CustomPainter {
  _UsagePiePainter({
    required this.slices,
    required this.total,
    required this.textColor,
    required this.mutedColor,
  });

  final List<_PieSlice> slices;
  final int total;
  final Color textColor;
  final Color mutedColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rx = math.min(size.width * 0.24, 62.0);
    final ry = rx * 0.85;
    final rect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: rx * 2,
      height: ry * 2,
    );

    if (total <= 0 || slices.isEmpty) {
      final paint = Paint()
        ..color = mutedColor.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawOval(rect, paint);
      _drawText(
        canvas,
        '还没有记录',
        Offset(cx, cy),
        const TextStyle(fontSize: 11),
        mutedColor,
      );
      return;
    }

    var start = -math.pi / 2;
    final labels = <_PieLabel>[];
    for (final slice in slices) {
      final sweep = 2 * math.pi * slice.minutes / total;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.fill;
      // 留一点缝隙，深色主题也能分清扇区。
      canvas.drawArc(
        rect,
        start + 0.01,
        math.max(sweep - 0.02, 0.01),
        true,
        paint,
      );
      final mid = start + sweep / 2;
      final edge = Offset(cx + rx * math.cos(mid), cy + ry * math.sin(mid));
      labels.add(_PieLabel(slice, mid, edge));
      start += sweep;
    }

    final left = <_PieLabel>[];
    final right = <_PieLabel>[];
    for (final label in labels) {
      final rightSide = math.cos(label.mid) >= 0;
      label.dir = rightSide ? 1 : -1;
      label.anchor = Offset(
        cx + rx * 1.22 * math.cos(label.mid),
        cy + ry * 1.55 * math.sin(label.mid),
      );
      label.endX = label.anchor.dx + label.dir * 12;
      (rightSide ? right : left).add(label);
    }

    void resolve(List<_PieLabel> group) {
      group.sort((a, b) => a.anchor.dy.compareTo(b.anchor.dy));
      var previous = double.negativeInfinity;
      for (final label in group) {
        var y = label.anchor.dy.clamp(12.0, size.height - 12.0);
        if (y - previous < 18) y = previous + 18;
        label.labelY = y;
        previous = y;
      }
    }

    resolve(left);
    resolve(right);

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final label in [...left, ...right]) {
      linePaint.color = label.slice.color.withValues(alpha: 0.75);
      canvas.drawLine(label.edge, label.anchor, linePaint);
      canvas.drawLine(
        label.anchor,
        Offset(label.endX, label.labelY),
        linePaint,
      );
      canvas.drawCircle(label.edge, 2.2, Paint()..color = label.slice.color);

      final text = '${label.slice.label} ${label.slice.minutes}';
      final style = TextStyle(fontSize: 10.5, color: textColor, height: 1.2);
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 110);
      final dx = label.dir > 0
          ? label.endX + 4
          : label.endX - 4 - painter.width;
      painter.paint(canvas, Offset(dx, label.labelY - painter.height / 2));
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center,
    TextStyle style,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(color: color),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _UsagePiePainter oldDelegate) {
    return oldDelegate.total != total ||
        oldDelegate.slices.length != slices.length ||
        oldDelegate.textColor != textColor;
  }
}

/// 每天各栏目的时间表。
class UsageTableCard extends StatefulWidget {
  const UsageTableCard({super.key, required this.days});

  final List<DailyUsageEntry> days;

  @override
  State<UsageTableCard> createState() => _UsageTableCardState();
}

class _UsageTableCardState extends State<UsageTableCard> {
  var _range = 7;

  @override
  Widget build(BuildContext context) {
    final entries = widget.days.take(_range).toList(growable: false);
    final scheme = Theme.of(context).colorScheme;
    final muted = context.appColors.muted;
    final totalWords = entries.fold(0, (sum, e) => sum + e.wordsMinutes);
    final totalPractice = entries.fold(0, (sum, e) => sum + e.practiceMinutes);
    final totalExternal = entries.fold(0, (sum, e) => sum + e.externalMinutes);
    final totalAll = totalWords + totalPractice + totalExternal;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('每日时间', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 7, label: Text('7 天')),
                    ButtonSegment(value: 14, label: Text('14 天')),
                    ButtonSegment(value: 30, label: Text('30 天')),
                  ],
                  selected: {_range},
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12)),
                  ),
                  onSelectionChanged: (value) =>
                      setState(() => _range = value.first),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '单位：分钟。只统计停在这个 App 且前台的时间。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
                4: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  children: [
                    _cell('日期', muted, bold: true),
                    _cell('单词', muted, bold: true, alignRight: true),
                    _cell('练习', muted, bold: true, alignRight: true),
                    _cell('外刊', muted, bold: true, alignRight: true),
                    _cell('合计', muted, bold: true, alignRight: true),
                  ],
                ),
                for (var i = 0; i < entries.length; i++)
                  TableRow(
                    decoration: BoxDecoration(
                      color: i.isEven
                          ? scheme.surfaceContainerHighest.withValues(
                              alpha: 0.25,
                            )
                          : null,
                    ),
                    children: [
                      _cell(_dateLabel(entries[i].day, i == 0), null),
                      _cell(
                        _minutes(entries[i].wordsMinutes),
                        null,
                        alignRight: true,
                      ),
                      _cell(
                        _minutes(entries[i].practiceMinutes),
                        null,
                        alignRight: true,
                      ),
                      _cell(
                        _minutes(entries[i].externalMinutes),
                        null,
                        alignRight: true,
                      ),
                      _cell(
                        _minutes(entries[i].totalMinutes),
                        null,
                        alignRight: true,
                      ),
                    ],
                  ),
                TableRow(
                  children: [
                    _cell('合计', scheme.primary, bold: true),
                    _cell(
                      '$totalWords',
                      scheme.primary,
                      bold: true,
                      alignRight: true,
                    ),
                    _cell(
                      '$totalPractice',
                      scheme.primary,
                      bold: true,
                      alignRight: true,
                    ),
                    _cell(
                      '$totalExternal',
                      scheme.primary,
                      bold: true,
                      alignRight: true,
                    ),
                    _cell(
                      '$totalAll',
                      scheme.primary,
                      bold: true,
                      alignRight: true,
                    ),
                  ],
                ),
              ],
            ),
            if (totalAll == 0) ...[
              const SizedBox(height: 8),
              Text(
                '还没有时间记录。去背几个单词、做一篇阅读，这里就会开始统计。',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cell(
    String text,
    Color? color, {
    bool bold = false,
    bool alignRight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Text(
        text,
        textAlign: alignRight ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          fontSize: 12,
          fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
          color: color,
        ),
      ),
    );
  }

  String _minutes(int value) => value <= 0 ? '—' : '$value';

  String _dateLabel(DateTime day, bool today) {
    if (today) return '今天';
    return '${day.month}/${day.day}';
  }
}
