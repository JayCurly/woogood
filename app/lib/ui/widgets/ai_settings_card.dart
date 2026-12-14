import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/ai_config.dart';
import '../../services/exam_level.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: value ? primary.withValues(alpha: 0.06) : null,
          border: Border.all(
            color: value
                ? primary.withValues(alpha: 0.45)
                : Theme.of(context).dividerColor,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            IgnorePointer(
              child: Switch(value: value, onChanged: onChanged),
            ),
          ],
        ),
      ),
    );
  }
}

/// 设置页里的「AI 出题」区块。
///
/// 默认关闭；关闭时不发任何请求，也不产生费用。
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
  var _enabled = false;
  var _writingEnabled = false;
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
          _enabled = config.enabled;
          _writingEnabled = config.writingEnabled;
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
                      Icons.auto_awesome_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'AI 出题',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ExamLevel>(
                  initialValue: widget.controller.examLevel,
                  decoration: const InputDecoration(
                    labelText: '学习目标 / 难度',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final level in ExamLevel.values)
                      DropdownMenuItem(
                        value: level,
                        child: Text('${level.label} · ${level.examName}'),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) widget.controller.setExamLevel(value);
                  },
                ),
                if (widget.controller.signedIn) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.toll_outlined,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _creditLabel(widget.controller),
                            style: const TextStyle(fontSize: 12.5, height: 1.45),
                          ),
                        ),
                        TextButton(
                          onPressed: () => widget.controller.refreshFreeCredits(),
                          child: const Text('刷新'),
                        ),
                      ],
                    ),
                  ),
                ],
                // 两个开关互相独立：可以只开阅读、只开写作，或都开。
                Row(
                  children: [
                    Expanded(
                      child: _ToggleTile(
                        title: '阅读题',
                        subtitle: '允许 AI 生成阅读题，不会自动生成',
                        value: _enabled,
                        onChanged: (value) => _toggle(reading: value),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ToggleTile(
                        title: '写作素材',
                        subtitle: '允许 AI 生成范文，不会自动生成',
                        value: _writingEnabled,
                        onChanged: (value) => _toggle(writing: value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _ToggleTile(
                  title: '生词补全',
                  subtitle: '词典没有音标或释义时，允许用 AI 补齐',
                  value: _enrichEnabled,
                  onChanged: (value) => _toggle(enrich: value),
                ),
                const SizedBox(height: 6),
                Text(
                  '这里是「是否允许用 AI」的开关，不会自动生成。'
                  '想每天自动出题，到「设置 → 推送提醒 → 每日推送」设置时间。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  _enabled || _writingEnabled || _enrichEnabled
                      ? '已启用。每次生成会调用一次接口。Key 只保存在这台设备上，另一台设备不填 Key 也能看到同步过去的文章和范文。'
                      : '默认全部关闭。关闭时不会调用任何 AI 接口，也不产生费用。Key 只保存在这台设备上，不会同步。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (_enabled || _writingEnabled || _enrichEnabled) ...[
                  if (_missingFields.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.appColors.warning.withValues(
                          alpha: 0.10,
                        ),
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
                              '还差 ${_missingFields.join('、')}。填完后即可生成，开关已经保存。',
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
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        '今日 阅读 ${widget.controller.aiUsageToday} · '
                        '写作 ${widget.controller.aiWritingUsageToday}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '只用 OpenAI 兼容接口（/v1/chat/completions）。'
                    'Key 只保存在本机，不会随云同步上传，也不会同步到其他设备。',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (widget.controller.signedIn &&
                      widget.controller.accountEmail ==
                          '1974103524@qq.com') ...[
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
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(
                        Icons.cloud_done_outlined,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _savedOnce ? '已自动保存，开关改动立即生效' : '开关和连接信息会自动保存，无需手动确认',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _testing ? null : _test,
                        icon: _testing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.wifi_tethering),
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
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _creditLabel(AppController controller) {
    final credits = controller.freeCredits;
    if (credits == null) {
      return '今日免费积分：读取中…（阅读/写作 5 分，补词/翻译 1 分）';
    }
    if (credits.unlimited) return '免费生成不限次数（发布者账号）';
    return '今日免费积分 ${credits.credits} 分'
        '（阅读/写作 5 分，补词/翻译 1 分；每天 0 点重置）';
  }

  AiConfig _currentConfig() {
    return AiConfig(
      baseUrl: _baseUrlController.text.trim(),
      apiKey: _keyController.text.trim(),
      model: _modelController.text.trim(),
      enabled: _enabled,
      writingEnabled: _writingEnabled,
      enrichEnabled: _enrichEnabled,
    );
  }

  Future<void> _toggle({bool? reading, bool? writing, bool? enrich}) async {
    setState(() {
      if (reading != null) _enabled = reading;
      if (writing != null) _writingEnabled = writing;
      if (enrich != null) _enrichEnabled = enrich;
    });
    await _persist();
    if (!mounted) return;

    final turnedOn = reading ?? writing ?? enrich ?? false;
    final label = reading != null ? '阅读题' : (writing != null ? '写作素材' : '生词补全');
    if (!turnedOn) {
      _show('$label已关闭');
    } else if (_missingFields.isNotEmpty) {
      _show('$label已开启；填完连接信息后即可生成');
    } else {
      _show('$label已开启');
    }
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
          .showSnackBar(SnackBar(content: Text('同步失败：$error')));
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
      setState(() => _testResult = '连接失败：$error');
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
