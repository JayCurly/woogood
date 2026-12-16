import 'package:material_ui/material_ui.dart';

import '../../data/study_models.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// 最近 7 天，每天各栏目的使用时间表。
class UsageTableCard extends StatelessWidget {
  const UsageTableCard({super.key, required this.days});

  final List<DailyUsageEntry> days;

  @override
  Widget build(BuildContext context) {
    final entries = days.take(7).toList(growable: false);
    final scheme = Theme.of(context).colorScheme;
    final muted = context.appColors.muted;
    final totalWords = entries.fold(0, (sum, e) => sum + e.wordsMinutes);
    final totalPractice = entries.fold(0, (sum, e) => sum + e.practiceMinutes);
    final totalExternal = entries.fold(0, (sum, e) => sum + e.externalMinutes);
    final totalForum = entries.fold(0, (sum, e) => sum + e.forumMinutes);
    final totalAll =
        totalWords + totalPractice + totalExternal + totalForum;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('每日时间', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '最近 7 天，单位：分钟。只统计 App 在前台且停在对应栏目的时间。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.3),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
                4: FlexColumnWidth(1),
                5: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  children: [
                    _cell('日期', muted, bold: true),
                    _cell('单词', muted, bold: true, alignRight: true),
                    _cell('练习', muted, bold: true, alignRight: true),
                    _cell('外刊', muted, bold: true, alignRight: true),
                    _cell('回声', muted, bold: true, alignRight: true),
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
                        _minutes(entries[i].forumMinutes),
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
                      '$totalForum',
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
