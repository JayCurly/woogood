import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/app_database.dart';
import '../theme/app_spacing.dart';

/// 设置子页：每天复习多少、发音、复习算法。改动自动保存。
class StudyPlanSettings extends StatefulWidget {
  const StudyPlanSettings({super.key, required this.controller});

  final AppController controller;

  @override
  State<StudyPlanSettings> createState() => _StudyPlanSettingsState();
}

class _StudyPlanSettingsState extends State<StudyPlanSettings> {
  var _initialized = false;
  var _planMode = 'quantity';
  var _wordMinutes = 20.0;
  var _maxReviews = 50.0;
  var _maxNewWords = 10.0;
  var _desiredRetention = 0.9;
  var _reviewEnabled = true;
  var _audioAccent = 'uk';

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
    if (settings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_initialized) {
      _initialized = true;
      _planMode = settings.planMode == 'time' ? 'time' : 'quantity';
      _wordMinutes = settings.wordMinutes.toDouble();
      _maxReviews = settings.maxReviews.toDouble();
      _maxNewWords = settings.maxNewWords.toDouble();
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
                Text('每天复习多少', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  '到上限就结束，没复习完的顺延到明天。不用担心攒下的错词太多。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'quantity', label: Text('按数量')),
                    ButtonSegment(value: 'time', label: Text('按时间')),
                  ],
                  selected: {_planMode},
                  onSelectionChanged: (selection) {
                    setState(() => _planMode = selection.first);
                    _persist();
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  _planMode == 'quantity'
                      ? '按个数安排，适合每天时间不固定。'
                      : '按分钟安排，时间到就结束。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                if (_planMode == 'quantity')
                  _SliderSetting(
                    title: '每天最多复习',
                    valueLabel: '${_maxReviews.round()} 词',
                    value: _maxReviews,
                    min: 10,
                    max: 200,
                    divisions: 38,
                    onChanged: (value) => setState(() => _maxReviews = value),
                    onChangeEnd: (_) => _persist(),
                  )
                else
                  _SliderSetting(
                    title: '每天复习时间',
                    valueLabel: '${_wordMinutes.round()} 分钟',
                    value: _wordMinutes,
                    min: 5,
                    max: 60,
                    divisions: 55,
                    onChanged: (value) => setState(() => _wordMinutes = value),
                    onChangeEnd: (_) => _persist(),
                  ),
                _SliderSetting(
                  title: '每天最多新增',
                  valueLabel: _maxNewWords <= 0
                      ? '不学新词'
                      : '${_maxNewWords.round()} 词',
                  value: _maxNewWords,
                  min: 0,
                  max: 50,
                  divisions: 50,
                  onChanged: (value) => setState(() => _maxNewWords = value),
                  onChangeEnd: (_) => _persist(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('启用单词复习'),
                  subtitle: const Text('关闭后今日页不再安排单词，只看练习和外刊'),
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

  Future<void> _persist() async {
    await widget.controller.saveSettings(
      StudySettingsCompanion(
        planMode: drift.Value(_planMode),
        wordMinutes: drift.Value(_wordMinutes.round()),
        maxReviews: drift.Value(_maxReviews.round()),
        maxNewWords: drift.Value(_maxNewWords.round()),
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
              enabled
                  ? '扇贝负责背词书，温故只复习你点过「不认识」的词。'
                  : '单词复习已关闭，今日页只显示练习和外刊。',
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
