import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/feedback_models.dart';
import '../theme/app_spacing.dart';

/// 普通用户发送反馈的页面。
class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _content = TextEditingController();
  var _category = 'suggestion';
  var _sending = false;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    final text = _content.text.trim();
    if (text.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('反馈内容太短了，多写两句吧。')),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      final result = await widget.controller.submitFeedback(
        category: _category,
        content: text,
      );
      if (!mounted) return;
      _content.clear();
      final message = result.rewarded > 0
          ? '反馈已发送，奖励 +${result.rewarded} 分（当天有效）'
          : result.alreadyRewardedToday
          ? '反馈已发送；今天已经领过反馈奖励了'
          : widget.controller.appConfig.feedbackBonus > 0
          ? '反馈已发送；积分电池已满，这次奖励没有存入'
          : '反馈已发送，谢谢！';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 4),
          showCloseIcon: true,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('没发出去：$error'),
          duration: const Duration(seconds: 4),
          showCloseIcon: true,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('意见反馈')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final signedIn = widget.controller.signedIn;
              final bonus = widget.controller.appConfig.feedbackBonus;
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  if (!signedIn)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.card),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('先登录账号', style: theme.textTheme.titleLarge),
                            const SizedBox(height: 8),
                            Text(
                              '登录账号后才能发送反馈和领取奖励。请到「设置 → 同步与账号」登录后再回来。',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.card),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('告诉开发者', style: theme.textTheme.titleLarge),
                            const SizedBox(height: 6),
                            Text(
                              '遇到问题、想要的功能，或者哪里用着别扭，都可以写在这里。'
                              '会附带你的账号、平台和 App 版本，方便定位问题。',
                              style: theme.textTheme.bodySmall?.copyWith(
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.08,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                bonus > 0
                                    ? '反馈成功奖励 +$bonus 分（每天最多 1 次，当天有效）'
                                    : '感谢你的反馈。',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final entry in const {
                                  'suggestion': '建议',
                                  'bug': '问题',
                                  'other': '其他',
                                }.entries)
                                  ChoiceChip(
                                    label: Text(entry.value),
                                    selected: _category == entry.key,
                                    onSelected: (_) =>
                                        setState(() => _category = entry.key),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _content,
                              minLines: 5,
                              maxLines: 8,
                              maxLength: 1000,
                              decoration: const InputDecoration(
                                labelText: '反馈内容',
                                hintText: '可以写清楚在哪个页面、做了什么、出现了什么情况…',
                                border: OutlineInputBorder(),
                                alignLabelWithHint: true,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '每天最多领取 1 次反馈奖励；再次反馈仍会收到，但不会重复发分。',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 14),
                            FilledButton.icon(
                              onPressed: _sending ? null : _submit,
                              icon: _sending
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.send_outlined, size: 18),
                              label: Text(_sending ? '发送中…' : '发送反馈'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// 发布者查看用户反馈的页面。
class FeedbackInboxPage extends StatefulWidget {
  const FeedbackInboxPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<FeedbackInboxPage> createState() => _FeedbackInboxPageState();
}

class _FeedbackInboxPageState extends State<FeedbackInboxPage> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      await widget.controller.loadFeedbacks();
      if (mounted) setState(() => _error = null);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('用户反馈')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final items = widget.controller.feedbacks;
              final loading = widget.controller.feedbackLoading;
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [
                    if (loading && items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_error != null && items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          '读取反馈失败：$_error',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      )
                    else if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          '还没有收到反馈。',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      )
                    else ...[
                      Text(
                        '共 ${items.length} 条反馈',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      for (final item in items)
                        _FeedbackCard(item: item),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.item});

  final UserFeedbackItem item;

  String _time(DateTime value) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final meta = [
      if (item.email.isNotEmpty) item.email,
      if (item.platform.isNotEmpty) item.platform,
      if (item.appVersion.isNotEmpty) 'v${item.appVersion}',
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.categoryLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _time(item.createdAt),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              meta,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            SelectableText(
              item.content,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
            ),
            if (item.rewarded > 0) ...[
              const SizedBox(height: 8),
              Text(
                '已奖励 +${item.rewarded} 分',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
