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
          planned: summary?.plannedWords ?? 0,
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
                  '${_maxReviews.round()} 个里最多 $_maxNewWords 个是没复习过的新词。',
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
        Text(
          '修改后自动保存',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  String _preview(TodaySummary? summary) {
    if (summary == null) return '正在估算今天的复习量…';
    final due = summary.dueWords;
    final fresh = summary.newWords;
    final planned = min(
      _maxReviews.round(),
      due + min(_maxNewWords, fresh),
    );
    if (planned <= 0) return '今天没有要复习的词，可以休息一下。';
    final perWord = summary.plannedWords > 0
        ? summary.estimatedMinutes / summary.plannedWords
        : 0.25;
    final minutes = max(1, (planned * perWord).ceil());
    return '今天会安排 $planned 个词（其中新词 ${min(_maxNewWords, fresh)} 个），'
        '预计 $minutes 分钟。';
  }

  Future<void> _persist() async {
    await widget.controller.saveSettings(
      StudySettingsCompanion(
        planMode: const drift.Value('quantity'),
        maxReviews: drift.Value(_maxReviews.round()),
        maxNewWords: drift.Value(_maxNewWords),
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
    required this.planned,
    required this.enabled,
  });

  final int wordCount;
  final int dueWords;
  final int newWords;
  final int planned;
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
                metric('今天安排', enabled ? '$planned' : '—'),
              ],
            ),
          ],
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
