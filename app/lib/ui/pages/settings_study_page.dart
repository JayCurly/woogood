import 'dart:math';

import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/app_database.dart';
import '../../data/study_models.dart';
import '../theme/app_spacing.dart';

/// 设置子页：复习单词的数量、新词占比、发音和复习算法。改动自动保存。
class StudyPlanSettings extends StatefulWidget {
  const StudyPlanSettings({super.key, required this.controller});

  final AppController controller;

  @override
  State<StudyPlanSettings> createState() => _StudyPlanSettingsState();
}

class _StudyPlanSettingsState extends State<StudyPlanSettings> {
  var _initialized = false;
  var _maxReviews = 50.0;
  var _newRatio = 0.2;
  var _order = 'due_first';
  var _desiredRetention = 0.9;
  var _reviewEnabled = true;
  var _audioAccent = 'uk';

  int get _maxNewWords => (_maxReviews * _newRatio).round();

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
    if (settings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_initialized) {
      _initialized = true;
      _maxReviews = settings.maxReviews.toDouble();
      final raw = _maxReviews <= 0
          ? 0.2
          : settings.maxNewWords / _maxReviews;
      // 对齐到 5% 的档位，避免初始化时拉条跳动。
      _newRatio = (raw.clamp(0.0, 0.5) * 20).round() / 20;
      _order = const {'due_first', 'random', 'ratio'}.contains(
            settings.newWordOrder,
          )
          ? settings.newWordOrder
          : 'due_first';
      _desiredRetention = settings.desiredRetention;
      _reviewEnabled = settings.reviewEnabled;
      _audioAccent = settings.audioAccent;
    }

    final summary = widget.controller.summary;
    final wordCount = widget.controller.words.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TodayCard(
          wordCount: wordCount,
          dueWords: summary?.dueWords ?? 0,
          newWords: summary?.newWords ?? 0,
          reviewedToday: summary?.reviewedToday ?? 0,
          enabled: _reviewEnabled,
        ),
        const SizedBox(height: AppSpacing.section),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('复习单词', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                _SliderSetting(
                  title: '每天最多复习',
                  valueLabel: '${_maxReviews.round()} 词',
                  value: _maxReviews,
                  min: 10,
                  max: 200,
                  divisions: 38,
                  onChanged: (value) => setState(() => _maxReviews = value),
                  onChangeEnd: (_) => _persist(),
                ),
                _SliderSetting(
                  title: '新词占比',
                  valueLabel:
                      '${(_newRatio * 100).round()}% · 新词 $_maxNewWords 个',
                  value: _newRatio,
                  min: 0,
                  max: 0.5,
                  divisions: 10,
                  onChanged: (value) => setState(() => _newRatio = value),
                  onChangeEnd: (_) => _persist(),
                ),
                Text(
                  _newLine(summary),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (_reviewEnabled) ...[
                  const SizedBox(height: 6),
                  Text(
                    _preview(summary),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text('背词顺序', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final order in const [
                      ('due_first', '先旧后新'),
                      ('random', '随机混合'),
                      ('ratio', '按比例穿插'),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: _OrderTab(
                            label: order.$2,
                            selected: _order == order.$1,
                            onTap: () {
                              setState(() => _order = order.$1);
                              _persist();
                            },
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _orderHint(summary),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('启用单词复习'),
                  subtitle: const Text('关闭后今日页不再安排单词，练习和外刊仍可打开'),
                  value: _reviewEnabled,
                  onChanged: (value) {
                    setState(() => _reviewEnabled = value);
                    _persist();
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('收藏单词自动加入复习队列'),
                  subtitle: const Text(
                    '关闭时阅读、外刊、查词收藏的单词只进单词收藏夹；可在收藏页长按批量加入复习',
                  ),
                  value: widget.controller.autoAddFavoriteWordToReview,
                  onChanged: (value) async {
                    await widget.controller.setAutoAddFavoriteWordToReview(
                      value,
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.section),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('发音', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('口音'),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'uk', label: Text('英音')),
                        ButtonSegment(value: 'us', label: Text('美音')),
                      ],
                      selected: {_audioAccent},
                      onSelectionChanged: (selection) {
                        setState(() => _audioAccent = selection.first);
                        _persist();
                      },
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('自动发音'),
                  subtitle: const Text('切换到新单词时自动朗读；只在本机生效'),
                  value: widget.controller.autoSpeak,
                  onChanged: widget.controller.setAutoSpeak,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.section),
        Card(
          child: ExpansionTile(
            shape: const Border(),
            tilePadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.card,
            ),
            title: const Text('进阶：复习算法'),
            subtitle: const Text('一般不用改，默认 90% 已经够用'),
            childrenPadding: const EdgeInsets.fromLTRB(
              AppSpacing.card,
              0,
              AppSpacing.card,
              12,
            ),
            children: [
              _SliderSetting(
                title: '目标记忆保持率',
                valueLabel: '${(_desiredRetention * 100).round()}%',
                value: _desiredRetention,
                min: 0.75,
                max: 0.97,
                divisions: 22,
                onChanged: (value) =>
                    setState(() => _desiredRetention = value),
                onChangeEnd: (_) => _persist(),
              ),
              const Text(
                '调高会复习得更频繁，调低更省时间。用默认值就行。',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  String _newLine(TodaySummary? summary) {
    final cap = _maxNewWords;
    if (cap <= 0) return '今天不安排新词。';
    final reviewed = summary?.reviewedNewWords ?? 0;
    if (reviewed > cap) {
      return '今天已复习 $reviewed 个新词（上限 $cap）。';
    }
    final actual = summary?.actualNewWords ?? 0;
    if (actual <= 0 && (summary?.newWords ?? 0) > 0) {
      return '到期词较多，今天先复习旧词。想学新词，可以把每天最多复习调高。';
    }
    if (actual >= cap) return '实际安排 $actual 个新词。';
    return '实际安排 $actual 个新词（上限 $cap）。';
  }

  String _orderHint(TodaySummary? summary) {
    switch (_order) {
      case 'random':
        return '新旧词随机出现，不固定顺序。';
      case 'ratio':
        if (_newRatio <= 0) return '新词占比为 0，暂时不插入新词。';
        final step = (1 / _newRatio).round().clamp(2, 20);
        return '每 $step 个词里插 1 个新词（按上面的 ${(_newRatio * 100).round()}%）。';
      default:
        return '先复习到期的旧词，再学新词。';
    }
  }

  String _preview(TodaySummary? summary) {
    if (summary == null) return '正在估算今天的复习量…';
    final remaining = summary.plannedWords;
    if (remaining <= 0) {
      return summary.reviewedToday > 0
          ? '今天的单词计划完成了。'
          : '今天没有要复习的词，可以休息一下。';
    }
    final minutes = max(1, summary.estimatedMinutes);
    return '今天还剩 $remaining（其中新词 ${summary.plannedNewWords}）；'
        '预计约 $minutes 分钟。';
  }

  Future<void> _persist() async {
    await widget.controller.saveSettings(
      StudySettingsCompanion(
        planMode: const drift.Value('quantity'),
        maxReviews: drift.Value(_maxReviews.round()),
        maxNewWords: drift.Value(_maxNewWords),
        newWordOrder: drift.Value(_order),
        desiredRetention: drift.Value(_desiredRetention),
        reviewEnabled: drift.Value(_reviewEnabled),
        audioAccent: drift.Value(_audioAccent),
      ),
    );
  }
}

/// 顶部一张「今天」的概览，让设置和实际数据对得上。
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.wordCount,
    required this.dueWords,
    required this.newWords,
    required this.reviewedToday,
    required this.enabled,
  });

  final int wordCount;
  final int dueWords;
  final int newWords;
  final int reviewedToday;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    Widget metric(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: primary,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('今天', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              enabled ? '扇贝负责背词书，温故只复习你点过「不认识」的词。' : '单词复习已关闭。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                metric('错词库', '$wordCount'),
                metric('待复习', '$dueWords'),
                metric('新词', '$newWords'),
                metric('今日已复习', '$reviewedToday'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderTab extends StatelessWidget {
  const _OrderTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: selected ? primary.withValues(alpha: 0.10) : null,
          border: Border.all(
            color: selected ? primary : Theme.of(context).dividerColor,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: selected ? primary : null,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _SliderSetting extends StatelessWidget {
  const _SliderSetting({
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    this.onChangeEnd,
  });

  final String title;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(title), Text(valueLabel)],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions < 1 ? null : divisions,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ],
      ),
    );
  }
}
