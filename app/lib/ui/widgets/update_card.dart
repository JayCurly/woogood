import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/update_config.dart';
import '../../services/update_preferences.dart';
import '../../services/update_service.dart';
import '../theme/app_spacing.dart';

/// 设置页里的“软件更新”区块：检查新版本、下载并调起系统安装器。
class UpdateCard extends StatefulWidget {
  const UpdateCard({super.key});

  @override
  State<UpdateCard> createState() => _UpdateCardState();
}

class _UpdateCardState extends State<UpdateCard> {
  final _service = UpdateService.instance;

  /// 每次启动只自动检查一次，避免反复进设置页都联网。
  static var _autoChecked = false;

  var _currentVersion = '';
  var _checking = false;
  var _downloading = false;
  var _beta = false;
  var _upToDate = false;
  var _received = 0;
  var _total = 0;
  DateTime? _lastCheckedAt;
  AppUpdate? _update;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadVersion();
    _loadBeta();
    _loadCache();
    if (!_autoChecked && UpdateConfig.hasSource) {
      _autoChecked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _check(silent: true));
    }
  }

  Future<void> _loadCache() async {
    final cached = await UpdatePreferences.loadCache();
    if (cached == null || !cached.fresh) return;
    final current = await _service.currentVersion();
    if (compareVersions(cached.update.version, current) <= 0) return;
    if (!mounted) return;
    setState(() {
      _update = cached.update;
      _lastCheckedAt = cached.checkedAt;
    });
  }

  Future<void> _loadBeta() async {
    final beta = await UpdatePreferences.loadBeta();
    if (!mounted) return;
    setState(() => _beta = beta);
  }

  Future<void> _loadVersion() async {
    final version = await _service.currentVersion();
    if (!mounted) return;
    setState(() => _currentVersion = version);
  }

  Future<void> _check({bool silent = false}) async {
    if (!UpdateConfig.hasSource) {
      setState(() {
        _error = '尚未配置更新地址';
        _upToDate = false;
      });
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
      _upToDate = false;
    });
    try {
      // 装的是测试版就自动跟随测试通道，避免「beta.2 说已是最新」。
      final current = await _service.currentVersion();
      var includeBeta = _beta;
      if (!includeBeta && current.contains('-')) {
        includeBeta = true;
        await UpdatePreferences.saveBeta(true);
        if (mounted) setState(() => _beta = true);
      }
      final update = await _service.checkForUpdate(includeBeta: includeBeta);
      if (!mounted) return;
      if (update != null) {
        await UpdatePreferences.saveCache(update);
        setState(() {
          _checking = false;
          _update = update;
          _upToDate = false;
          _lastCheckedAt = DateTime.now();
        });
        return;
      }
      // 没查到更新时，可能只是 GitHub 列表缓存还没刷新：
      // 如果 24 小时内确实找到过更高版本，就沿用它，不误报「已是最新」。
      final cached = await UpdatePreferences.loadCache();
      final reuse =
          cached != null &&
          cached.fresh &&
          compareVersions(cached.update.version, current) > 0;
      setState(() {
        _checking = false;
        _update = reuse ? cached.update : null;
        _upToDate = !reuse;
        _lastCheckedAt = DateTime.now();
      });
      if (!reuse) await UpdatePreferences.clearCache();
    } catch (error) {
      if (!mounted) return;
      final cached = await UpdatePreferences.loadCache();
      final current = await _service.currentVersion();
      final reuse =
          cached != null &&
          cached.fresh &&
          compareVersions(cached.update.version, current) > 0;
      setState(() {
        _checking = false;
        if (reuse) {
          _update = cached.update;
          _upToDate = false;
          _error = '这次没连上，先显示上次找到的版本';
        } else if (!silent) {
          _error = '$error';
        }
      });
    }
  }

  Future<void> _startUpdate() async {
    final update = _update;
    if (update == null || _downloading) return;

    if (!await _service.canInstallPackages()) {
      if (!mounted) return;
      final go = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('允许安装未知应用'),
          content: const Text(
            'Android 要求手动允许一次，才能安装从网上下载的新版本。'
            '允许后返回本页，再点“立即更新”即可。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('去设置'),
            ),
          ],
        ),
      );
      if (go == true) {
        await _service.openInstallPermissionSettings();
      }
      return;
    }

    setState(() {
      _downloading = true;
      _error = null;
      _received = 0;
      _total = update.sizeBytes ?? 0;
    });
    try {
      final apk = await _service.download(
        update,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _received = received;
            if (total > 0) _total = total;
          });
        },
      );
      if (!mounted) return;
      await _service.install(apk);
      if (!mounted) return;
      setState(() => _downloading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已打开系统安装器，按提示完成安装即可')));
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _error = '这次没下载完：$error。可以再点一次「重试下载」。';
      });
    }
  }

  Future<void> _copyLink() async {
    final uri = _update?.pageUrl ?? _update?.downloadUrl;
    if (uri == null) return;
    await Clipboard.setData(ClipboardData(text: uri.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('下载链接已复制')));
  }

  /// 检查失败时给个兜底：把发布页地址复制到剪贴板，用户自己用浏览器打开。
  Future<void> _copyReleasesPage() async {
    final repo = UpdateConfig.githubRepo.trim();
    if (repo.isEmpty) return;
    await Clipboard.setData(
      ClipboardData(text: 'https://github.com/$repo/releases/latest'),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('发布页地址已复制，粘贴到浏览器打开即可')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final update = _update;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.system_update_alt, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('软件更新', style: theme.textTheme.titleLarge),
                const Spacer(),
                if (_currentVersion.isNotEmpty)
                  Text('当前 $_currentVersion', style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 6),
            Text(_subtitle(), style: theme.textTheme.bodySmall),
            if (_lastCheckedAt != null) ...[
              const SizedBox(height: 2),
              Text(
                '上次检查 ${_time(_lastCheckedAt!)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            if (_checking) ...[
              const SizedBox(height: 14),
              const LinearProgressIndicator(),
            ],
            if (update != null) ...[
              const SizedBox(height: 14),
              Text(
                '新版本 ${update.version}'
                '${update.sizeBytes == null ? '' : ' · ${_formatBytes(update.sizeBytes!)}'}',
                style: theme.textTheme.titleSmall,
              ),
              if (update.notes.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  update.notes,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
            if (_downloading) ...[
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: _total > 0 ? (_received / _total).clamp(0.0, 1.0) : null,
              ),
              const SizedBox(height: 6),
              Text(
                _total > 0
                    ? '正在下载 ${_formatBytes(_received)} / ${_formatBytes(_total)}'
                    : '正在下载 ${_formatBytes(_received)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (_upToDate) ...[
              const SizedBox(height: 10),
              Text('已是最新版本', style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _checking || _downloading ? null : _check,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(_checking ? '正在检查…' : '检查更新'),
                ),
                if (update != null && Platform.isAndroid)
                  FilledButton.tonalIcon(
                    onPressed: _downloading ? null : _startUpdate,
                    icon: const Icon(Icons.download, size: 18),
                    label: Text(
                      _downloading
                          ? '更新中…'
                          : _error != null
                          ? '重试下载'
                          : '立即更新',
                    ),
                  ),
                if (update != null && !Platform.isAndroid)
                  OutlinedButton.icon(
                    onPressed: _copyLink,
                    icon: const Icon(Icons.link, size: 18),
                    label: const Text('复制下载链接'),
                  ),
                if (update == null && _error != null)
                  OutlinedButton.icon(
                    onPressed: _copyReleasesPage,
                    icon: const Icon(Icons.open_in_browser, size: 18),
                    label: const Text('复制发布页地址'),
                  ),
              ],
            ),
            if (update != null && !Platform.isAndroid) ...[
              const SizedBox(height: 8),
              Text(
                'Windows 版暂不支持自动安装，复制链接手动下载即可。',
                style: theme.textTheme.bodySmall,
              ),
            ],
            const Divider(height: 24),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('接收测试版'),
              subtitle: Text(
                _currentVersion.contains('-')
                    ? '当前装的是测试版，会自动接收后续测试版；关掉只收正式版。'
                    : '打开后会把 GitHub 的 Pre-release 也算作更新；不打开只收正式版。',
              ),
              value: _beta,
              onChanged: (value) async {
                setState(() => _beta = value);
                await UpdatePreferences.saveBeta(value);
                await _check();
              },
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle() {
    if (!UpdateConfig.hasSource) {
      return '尚未配置更新地址。配置方法见 docs/update-guide.md。';
    }
    if (_checking) return '正在向发布页查询最新版本…';
    if (_downloading) return '下载完成后会打开系统安装器，数据不会丢失。';
    if (_update != null) return '发现新版本，可直接下载安装。';
    if (_upToDate) return '当前版本与发布页一致。';
    return '检查更新不会影响本地学习和同步数据。';
  }

  String _formatBytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  String _time(DateTime value) {
    final local = value.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(local.hour)}:${two(local.minute)}';
  }
}
