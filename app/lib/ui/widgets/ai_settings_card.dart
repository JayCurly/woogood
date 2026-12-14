import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/ai_config.dart';
import '../../services/exam_level.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// 设置页里的「AI 连接」：只保存连接信息，是否调用由用户点生成时决定。
class AiSettingsCard extends StatefulWidget {
  const AiSettingsCard({super.key, required this.controller});

  final AppController controller;

  @override
  State<AiSettingsCard> createState() => _AiSettingsCardState();
}

class _AiSettingsCardState extends State<AiSettingsCard> {
  final _baseUrlController = TextEditingController();
  final _keyController = TextEditingController();
  final _modelController = TextEditingController();
  var _enrichEnabled = false;
  var _obscure = true;
  var _loaded = false;
  var _testing = false;
  String? _testResult;
  Timer? _saveTimer;
  var _savedOnce = false;
  var _syncing = false;

  @override
  void dispose() {
    _saveTimer?.cancel();
    _baseUrlController.dispose();
    _keyController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final config = widget.controller.aiConfig;
        if (!_loaded && config != null) {
          _loaded = true;
          _baseUrlController.text = config.baseUrl;
          _keyController.text = config.apiKey;
          _modelController.text = config.model;
          _enrichEnabled = config.enrichEnabled;
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.key_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'AI 连接',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Key 只保存在这台设备。配好后，在练习页点生成才会调用；'
                  '先用每日免费积分，不够再用这里的 Key。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (_missingFields.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.appColors.warning.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: context.appColors.warning,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '还差 ${_missingFields.join('、')}，填完就能用。',
                            style: const TextStyle(fontSize: 12, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _baseUrlController,
                  onChanged: (_) => _scheduleSave(),
                  onEditingComplete: _persist,
                  onTapOutside: (_) => _persist(),
                  decoration: const InputDecoration(
                    labelText: 'Base URL',
                    hintText: 'https://api.deepseek.com',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _keyController,
                  onChanged: (_) => _scheduleSave(),
                  onEditingComplete: _persist,
                  onTapOutside: (_) => _persist(),
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'API Key',
                    hintText: 'sk-...',
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _modelController,
                  onChanged: (_) => _scheduleSave(),
                  onEditingComplete: _persist,
                  onTapOutside: (_) => _persist(),
                  decoration: const InputDecoration(
                    labelText: '模型名',
                    hintText: 'deepseek-chat',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '只用 OpenAI 兼容接口（/v1/chat/completions）。'
                  'Key 不会随云同步上传，也不会同步到其他设备。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('收藏生词时自动补全'),
                  subtitle: const Text(
                    '遇到没有音标或释义的词，自动让 AI 补一次；'
                    '会先用免费积分。关闭后可以在单词页点「补全」。',
                  ),
                  value: _enrichEnabled,
                  onChanged: (value) {
                    setState(() => _enrichEnabled = value);
                    _persist();
                  },
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '今日 阅读 ${widget.controller.aiUsageToday} · '
                      '写作 ${widget.controller.aiWritingUsageToday}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: _testing ? null : _test,
                      icon: _testing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.wifi_tethering, size: 18),
                      label: Text(_testing ? '测试中…' : '测试连接'),
                    ),
                  ],
                ),
                if (_testResult != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _testResult!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                if (widget.controller.signedIn &&
                    widget.controller.accountEmail == '1974103524@qq.com') ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _syncing ? null : _syncToServer,
                    icon: _syncing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_upload_outlined, size: 18),
                    label: Text(_syncing ? '同步中…' : '把 Key 同步到云端（供免费积分使用）'),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '只有你的账号能写这条配置；其他用户通过 Edge Function 使用，读不到 Key。',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  _savedOnce ? '已自动保存' : '连接信息会自动保存，无需手动确认',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  AiConfig _currentConfig() {
    return AiConfig(
      baseUrl: _baseUrlController.text.trim(),
      apiKey: _keyController.text.trim(),
      model: _modelController.text.trim(),
      enrichEnabled: _enrichEnabled,
    );
  }

  List<String> get _missingFields {
    final config = _currentConfig();
    return [
      if (config.baseUrl.isEmpty) 'Base URL',
      if (config.apiKey.isEmpty) 'API Key',
      if (config.model.isEmpty) '模型名',
    ];
  }

  /// 输入框改动后稍等一下再写盘，避免每敲一个字都触发一次保存。
  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 700), () {
      _persist();
    });
  }

  Future<void> _persist() async {
    _saveTimer?.cancel();
    await widget.controller.saveAiConfig(_currentConfig());
    if (!mounted) return;
    if (!_savedOnce) setState(() => _savedOnce = true);
  }

  Future<void> _syncToServer() async {
    setState(() => _syncing = true);
    try {
      await _persist();
      await widget.controller.syncAiConfigToServer(_currentConfig());
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已同步到云端，免费积分现在可以用了')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('这次没同步上：$error')));
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _test() async {
    await _persist();
    if (!mounted) return;
    final config = _currentConfig();
    setState(() {
      _testing = true;
      _testResult = null;
    });
    try {
      final reply = await config.testConnection();
      if (!mounted) return;
      setState(() => _testResult = '连接成功：${reply.trim()}');
    } catch (error) {
      if (!mounted) return;
      setState(() => _testResult = '连接没成功：$error');
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }
}

/// 学习目标：决定阅读篇幅、作文词数和题目难度。
class ExamLevelCard extends StatelessWidget {
  const ExamLevelCard({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('学习目标', style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '决定阅读篇幅、作文词数和题目难度，之后随时可以改。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                _LevelStepper(
                  value: controller.examLevel,
                  onChanged: controller.setExamLevel,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 四个圈串成一条线，选中的那个填充。
class _LevelStepper extends StatelessWidget {
  const _LevelStepper({required this.value, required this.onChanged});

  final ExamLevel value;
  final ValueChanged<ExamLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final values = ExamLevel.values;
    final selected = values.indexOf(value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: InkWell(
                  onTap: () => onChanged(values[i]),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 20,
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 2,
                                  color: i == 0
                                      ? Colors.transparent
                                      : i <= selected
                                      ? scheme.primary
                                      : scheme.outlineVariant,
                                ),
                              ),
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i == selected
                                      ? scheme.primary
                                      : i < selected
                                      ? scheme.primary.withValues(alpha: 0.25)
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: i <= selected
                                        ? scheme.primary
                                        : scheme.outlineVariant,
                                    width: 2,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 2,
                                  color: i == values.length - 1
                                      ? Colors.transparent
                                      : i < selected
                                      ? scheme.primary
                                      : scheme.outlineVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          values[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: i == selected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: i == selected
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${value.examName} · 阅读约 ${value.readingWords} 词 · '
          '作文约 ${value.writingWords} 词',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
