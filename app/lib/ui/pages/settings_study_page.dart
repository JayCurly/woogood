import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/app_database.dart';
import '../theme/app_spacing.dart';

/// 设置子页：学习计划与复习算法。改动自动保存。
class StudyPlanSettings extends StatefulWidget {
  const StudyPlanSettings({super.key, required this.controller});

  final AppController controller;

  @override
  State<StudyPlanSettings> createState() => _StudyPlanSettingsState();
}

class _StudyPlanSettingsState extends State<StudyPlanSettings> {
  var _initialized = false;
  var _planMode = 'time';
  var _dailyMinutes = 45.0;
  var _wordMinutes = 20.0;
  var _maxReviews = 50.0;
  var _maxNewWords = 10.0;
  var _desiredRetention = 0.9;
  var _reviewEnabled = true;
  var _readingEnabled = true;
  var _audioAccent = 'uk';

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
    if (settings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_initialized) {
      _initialized = true;
      _planMode = settings.planMode;
      _dailyMinutes = settings.dailyMinutes.toDouble();
      _wordMinutes = settings.wordMinutes.toDouble();
      _maxReviews = settings.maxReviews.toDouble();
      _maxNewWords = settings.maxNewWords.toDouble();
      _desiredRetention = settings.desiredRetention;
      _reviewEnabled = settings.reviewEnabled;
      _readingEnabled = settings.readingEnabled;
      _audioAccent = settings.audioAccent;
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('学习计划', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _planMode,
                  decoration: const InputDecoration(
                    labelText: '计划模式',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'time', child: Text('按时间学习')),
                    DropdownMenuItem(value: 'quantity', child: Text('按任务量学习')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _planMode = value);
                    _persist();
                  },
                ),
                const SizedBox(height: 20),
                _SliderSetting(
                  title: '每日总时长',
                  valueLabel: '${_dailyMinutes.round()} 分钟',
                  value: _dailyMinutes,
                  min: 10,
                  max: 60,
                  divisions: 50,
                  onChanged: (value) {
                    setState(() {
                      _dailyMinutes = value;
                      if (_wordMinutes > value) _wordMinutes = value;
                    });
                  },
                  onChangeEnd: (_) => _persist(),
                ),
                _SliderSetting(
                  title: '单词时间预算',
                  valueLabel: '${_wordMinutes.round()} 分钟',
                  value: _wordMinutes,
                  min: 5,
                  max: _dailyMinutes.clamp(5, 60),
                  divisions: (_dailyMinutes.clamp(5, 60) - 5).round(),
                  onChanged: (value) => setState(() => _wordMinutes = value),
                  onChangeEnd: (_) => _persist(),
                ),
                _SliderSetting(
                  title: '每日最多复习',
                  valueLabel: '${_maxReviews.round()} 词',
                  value: _maxReviews,
                  min: 10,
                  max: 200,
                  divisions: 38,
                  onChanged: (value) => setState(() => _maxReviews = value),
                  onChangeEnd: (_) => _persist(),
                ),
                _SliderSetting(
                  title: '每日最多新增',
                  valueLabel: '${_maxNewWords.round()} 词',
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
                  subtitle: const Text('关闭后今日计划不再安排单词，阅读/写作仍可使用'),
                  value: _reviewEnabled,
                  onChanged: (value) {
                    setState(() => _reviewEnabled = value);
                    _persist();
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('为每日阅读预留时间'),
                  subtitle: const Text('在今日计划中给阅读留出时间'),
                  value: _readingEnabled,
                  onChanged: (value) {
                    setState(() => _readingEnabled = value);
                    _persist();
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('发音偏好'),
                    const SizedBox(width: 16),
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
                  subtitle: const Text('切换到新单词时自动朗读；仅本机生效'),
                  value: widget.controller.autoSpeak,
                  onChanged: widget.controller.setAutoSpeak,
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
                Text('复习算法', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text('使用 FSRS 默认参数。目标保持率越高，复习越频繁。'),
                const SizedBox(height: 12),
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
              ],
            ),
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
        dailyMinutes: drift.Value(_dailyMinutes.round()),
        wordMinutes: drift.Value(_wordMinutes.round()),
        maxReviews: drift.Value(_maxReviews.round()),
        maxNewWords: drift.Value(_maxNewWords.round()),
        desiredRetention: drift.Value(_desiredRetention),
        reviewEnabled: drift.Value(_reviewEnabled),
        readingEnabled: drift.Value(_readingEnabled),
        audioAccent: drift.Value(_audioAccent),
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
