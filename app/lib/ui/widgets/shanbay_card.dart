import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/shanbay_api.dart';
import '../theme/app_spacing.dart';

/// 设置页里的「扇贝同步」区块：填 API Key，直接拉今天的错词。
class ShanbayCard extends StatefulWidget {
  const ShanbayCard({super.key, required this.controller});

  final AppController controller;

  @override
  State<ShanbayCard> createState() => _ShanbayCardState();
}

class _ShanbayCardState extends State<ShanbayCard> {
  final _keyController = TextEditingController();
  var _obscure = true;
  var _auto = false;
  var _busy = false;
  int? _remainingDays;
  String? _message;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final key = await ShanbayApi.loadKey();
    final auto = await ShanbayApi.autoFetchEnabled();
    final remaining = await ShanbayApi.remainingDays();
    if (!mounted) return;
    setState(() {
      _keyController.text = key;
      _auto = auto;
      _remainingDays = remaining;
    });
  }

  Future<void> _saveKey() async {
    await ShanbayApi.saveKey(_keyController.text);
    final remaining = await ShanbayApi.remainingDays();
    if (!mounted) return;
    setState(() {
      _error = null;
      _remainingDays = remaining;
      _message = 'Key 已保存，只存在这台设备上；今天算作续期，30 天有效';
    });
  }

  Future<void> _fetchNow() async {
    if (_busy) return;
    if (_keyController.text.trim().isEmpty) {
      setState(() {
        _error = '先填一下扇贝 API Key';
        _message = null;
      });
      return;
    }
    final stored = await ShanbayApi.loadKey();
    if (stored != _keyController.text.trim()) {
      await ShanbayApi.saveKey(_keyController.text);
    }
    final remaining = await ShanbayApi.remainingDays();
    setState(() {
      _busy = true;
      _remainingDays = remaining;
      _error = null;
      _message = null;
    });
    try {
      final outcome = await widget.controller.fetchShanbayToday();
      if (!mounted) return;
      final snapshot = outcome.snapshot;
      final result = outcome.result;
      setState(() {
        _busy = false;
        _message = result == null
            ? '${snapshot.date} 没有点过「不认识」的词'
            : '${snapshot.date} 拉取 ${snapshot.unknownWords} 个错词'
                  '（新增 ${result.wordsCreated}，更新 ${result.recordsChanged}）';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _toggleAuto(bool value) async {
    setState(() => _auto = value);
    await ShanbayApi.setAutoFetch(value);
  }

  Future<void> _copyKeyPage() async {
    await Clipboard.setData(const ClipboardData(text: ShanbayApi.keyPage));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Key 获取地址已复制')));
  }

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
                Icon(
                  Icons.sync_alt,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text('扇贝同步', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                TextButton(
                  onPressed: _copyKeyPage,
                  child: const Text('获取 Key'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '填自己的扇贝 API Key，就能直接拉取今天点过「不认识」的词，'
              '不用再导出 CSV。拉到的词直接进本地错词库；开启云同步后其他设备也能看到。'
              'Key 30 天有效，只保存在本机；重新保存一次就算续期。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_remainingDays != null && _remainingDays! <= 3) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _remainingDays == 0
                            ? '扇贝 Key 可能已经过期。到扇贝页面重建 Key 后，粘贴到这里保存即可。'
                            : '扇贝 Key 大约还剩 $_remainingDays 天。到扇贝页面点「续期」后，把同一个 Key 再保存一次即可重新计时。',
                        style: const TextStyle(fontSize: 12, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _keyController,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: '扇贝 API Key',
                hintText: '从扇贝 Skill 页面复制',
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
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: _saveKey,
                  child: const Text('保存 Key'),
                ),
                FilledButton.icon(
                  onPressed: _busy ? null : _fetchNow,
                  icon: _busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download, size: 18),
                  label: Text(_busy ? '拉取中…' : '立即拉取今日错词'),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('启动时自动拉取'),
              subtitle: const Text('每次打开 App 同步一次今天的错词；没填 Key 时不联网'),
              value: _auto,
              onChanged: _toggleAuto,
            ),
            if (_message != null)
              Text(_message!, style: Theme.of(context).textTheme.bodySmall),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _error!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
