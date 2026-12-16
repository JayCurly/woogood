import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../app_session.dart';
import '../../services/cloud_config.dart';
import '../theme/app_spacing.dart';

/// 设置页里的“云同步”区块。
class CloudSyncCard extends StatefulWidget {
  const CloudSyncCard({super.key, required this.controller});

  final AppController controller;

  @override
  State<CloudSyncCard> createState() => _CloudSyncCardState();
}

class _CloudSyncCardState extends State<CloudSyncCard> {
  final _urlController = TextEditingController(
    text: CloudConfig.url ?? CloudConfig.defaultUrl,
  );
  final _keyController = TextEditingController(
    text: CloudConfig.anonKey ?? CloudConfig.defaultKey,
  );
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _obscure = true;
  var _showConfig = false;

  @override
  void dispose() {
    _urlController.dispose();
    _keyController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final configured = widget.controller.syncAvailable;
        final signedIn = controller.signedIn;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.cloud_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('云同步', style: Theme.of(context).textTheme.titleLarge),
                    const Spacer(),
                    if (signedIn)
                      Chip(
                        avatar: const Icon(Icons.check_circle, size: 16),
                        label: Text(
                          controller.accountEmail ?? '已登录',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  configured
                      ? '登录后错词、文章、范文、收藏和批注会在设备之间同步；只在一台设备上用可以不登录。'
                            '同一台设备上每个账号的本机数据互相独立。AI 和扇贝的 Key 永远不会同步。'
                      : '服务器地址和密钥已经内置，保存后就能注册自己的账号。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),

                if (!configured || _showConfig) ...[
                  TextField(
                    controller: _urlController,
                    decoration: const InputDecoration(
                      labelText: 'Project URL',
                      hintText: 'https://xxxx.supabase.co',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _keyController,
                    decoration: const InputDecoration(
                      labelText: 'Publishable key',
                      hintText: 'sb_publishable_...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilledButton(
                        onPressed: _saveConfig,
                        child: const Text('保存配置'),
                      ),
                      const Text(
                        '保存后需要重启 App 生效；地址和密钥只存在本机。',
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ],

                if (configured && !signedIn) ...[
                  const Divider(height: 28),
                  Text('登录账号', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    '用自己的邮箱注册；账号之间数据互相隔离。',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: '邮箱',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: '密码（至少 6 位）',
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
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: controller.busy ? null : _signIn,
                        icon: const Icon(Icons.login),
                        label: const Text('登录'),
                      ),
                      OutlinedButton.icon(
                        onPressed: controller.busy ? null : _signUp,
                        icon: const Icon(Icons.person_add_alt),
                        label: const Text('注册新账号'),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _showConfig = true),
                        child: const Text('修改配置'),
                      ),
                    ],
                  ),
                ],

                if (configured && signedIn) ...[
                  const Divider(height: 28),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: controller.syncing ? null : () => _syncNow(),
                        icon: controller.syncing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.sync),
                        label: Text(controller.syncing ? '同步中…' : '立即同步'),
                      ),
                      OutlinedButton.icon(
                        onPressed: controller.syncing ? null : _signOut,
                        icon: const Icon(Icons.logout),
                        label: const Text('退出登录'),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _showConfig = true),
                        child: const Text('修改配置'),
                      ),
                    ],
                  ),
                  if (controller.syncMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      controller.syncMessage!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (controller.lastSyncAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '上次同步：${_formatTime(controller.lastSyncAt!)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const Divider(height: 28),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: controller.syncing ? null : _deleteAccount,
                      icon: const Icon(Icons.delete_forever, size: 18),
                      label: const Text('注销账号'),
                    ),
                  ),
                  Text(
                    '会删除账号以及本机和云端的全部学习记录，无法恢复。',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveConfig() async {
    final url = CloudConfig.normalizeUrl(_urlController.text);
    final key = _keyController.text.trim();
    if (url.isEmpty || key.isEmpty) {
      _toast('地址和 key 都填一下吧');
      return;
    }
    if (!url.startsWith('https://')) {
      _toast('地址要以 https:// 开头');
      return;
    }
    await CloudConfig.save(url: url, anonKey: key);
    if (!mounted) return;
    setState(() => _showConfig = false);
    _toast('配置已保存，请重启 App 后生效。');
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      _toast('邮箱和密码都填一下吧');
      return;
    }
    try {
      await widget.controller.signInToCloud(email, password);
    } catch (error) {
      _toast('登录没成功：$error，检查一下再试？');
      return;
    }
    await _enterAccount();
  }

  Future<void> _signUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.length < 6) {
      _toast('邮箱填一下，密码至少 6 位');
      return;
    }
    try {
      await widget.controller.signUpToCloud(email, password);
    } catch (error) {
      _toast('注册没成功：$error');
      return;
    }
    await _enterAccount();
  }

  /// 登录 / 注册成功后切到这个账号自己的本机数据库。
  Future<void> _enterAccount() async {
    final userId = widget.controller.accountUserId;
    if (userId == null) {
      _toast('登录成功');
      return;
    }

    final accountExists = await AppSession.hasLocalData(userId);
    var copyGuest = false;
    var clearGuest = false;
    if (!accountExists) {
      final hasGuestData =
          widget.controller.words.isNotEmpty ||
          widget.controller.favorites.isNotEmpty;
      if (hasGuestData && mounted) {
        final choice = await _askGuestData();
        if (choice == null) return;
        copyGuest = choice == 'bring';
        clearGuest = choice == 'clear';
      }
    }

    await AppSession.switchTo(userId, copyGuest: copyGuest);
    if (clearGuest) await AppSession.clearGuestData();
  }

  Future<String?> _askGuestData() {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('当前设备上的学习数据'),
        content: const Text(
          '这个账号在本机还没有数据。游客状态下的错词、复习进度和收藏要怎么处理？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('keep'),
            child: const Text('保留游客数据'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('clear'),
            child: const Text('清除游客数据'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop('bring'),
            child: const Text('带入账号'),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    try {
      await widget.controller.signOutFromCloud();
    } catch (error) {
      _toast('退出没成功：$error');
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('注销账号'),
        content: const Text(
          '会删除账号、云端的全部记录，以及本机的学习数据。\n'
          '删除后无法恢复，确定继续吗？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确定注销'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final userId = widget.controller.accountUserId;
    try {
      await widget.controller.deleteAccount();
      if (userId != null) await AppSession.clearAccount(userId);
      if (!mounted) return;
      _toast('账号已注销，本机数据已清空');
    } catch (error) {
      _toast('注销没成功：$error');
    }
  }

  Future<void> _syncNow() async {
    try {
      final report = await widget.controller.syncNow();
      _toast('同步完成：上传 ${report.pushed} 条，下载 ${report.pulled} 条');
    } catch (error) {
      _toast('这次没同步上：$error');
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatTime(DateTime value) {
    final local = value.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${local.month}月${local.day}日 ${two(local.hour)}:${two(local.minute)}';
  }
}

/// 设置 → 同步与账号：论坛昵称查看与修改。
class ForumNicknameCard extends StatefulWidget {
  const ForumNicknameCard({super.key, required this.controller});

  final AppController controller;

  @override
  State<ForumNicknameCard> createState() => _ForumNicknameCardState();
}

class _ForumNicknameCardState extends State<ForumNicknameCard> {
  var _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!widget.controller.signedIn) return;
    if (mounted) setState(() => _loading = true);
    await widget.controller.loadForumNickname();
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _edit() async {
    final controller = widget.controller;
    if (!controller.signedIn) return;
    final current =
        controller.forumNickname ?? await controller.loadForumNickname() ?? '';
    if (!mounted) return;
    final input = TextEditingController(text: current);
    String? error;
    var saving = false;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('论坛昵称'),
          content: TextField(
            controller: input,
            maxLength: 16,
            decoration: InputDecoration(
              labelText: '昵称',
              hintText: '英文或中文，2–16 个字，不能重名',
              border: const OutlineInputBorder(),
              errorText: error,
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final name = input.text.trim();
                      if (name.length < 2 || name.length > 16) {
                        setDialogState(() => error = '昵称长度要在 2–16 个字之间');
                        return;
                      }
                      setDialogState(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        await controller.setForumNickname(name);
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(true);
                        }
                      } catch (e) {
                        if (dialogContext.mounted) {
                          setDialogState(() {
                            saving = false;
                            error = '$e';
                          });
                        }
                      }
                    },
              child: Text(saving ? '保存中…' : '保存'),
            ),
          ],
        ),
      ),
    );
    input.dispose();
    if (saved == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('昵称已保存')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final signedIn = controller.signedIn;
        final nickname = controller.forumNickname;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.badge_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '论坛昵称',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    if (signedIn)
                      TextButton(
                        onPressed: _edit,
                        child: Text(nickname == null ? '设置' : '修改'),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                if (!signedIn)
                  Text(
                    '登录后可查看和修改回声论坛昵称',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else if (_loading && nickname == null)
                  Text('正在读取…', style: Theme.of(context).textTheme.bodySmall)
                else if (nickname == null)
                  Text(
                    '还没有昵称，点击设置',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else ...[
                  Text('回声和主页显示为', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    nickname,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '2–16 个字，不能与别人重名',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
