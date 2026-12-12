import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/review_key_preferences.dart';
import '../theme/app_spacing.dart';

enum _KeyTarget { reveal, again, hard, good }

/// 设置页里的「复习快捷键」：点击按键本身即可录制新键。
class ReviewKeysCard extends StatelessWidget {
  const ReviewKeysCard({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final keys = controller.reviewKeys;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.keyboard_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '复习快捷键',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '点击右侧的按键即可直接改键，支持字母、数字和 F1–F12；设置只影响本机。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                _KeyRow(
                  label: '显示答案',
                  value: keys.labelFor(keys.reveal),
                  onTap: () => _capture(context, _KeyTarget.reveal),
                ),
                _KeyRow(
                  label: '不认识',
                  value: keys.labelFor(keys.again),
                  onTap: () => _capture(context, _KeyTarget.again),
                ),
                _KeyRow(
                  label: '模糊',
                  value: keys.labelFor(keys.hard),
                  onTap: () => _capture(context, _KeyTarget.hard),
                ),
                _KeyRow(
                  label: '认识',
                  value: keys.labelFor(keys.good),
                  onTap: () => _capture(context, _KeyTarget.good),
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Expanded(child: Text('显示答案后再按一次')),
                    DropdownButton<SecondPressAction>(
                      value: keys.secondPress,
                      underline: const SizedBox.shrink(),
                      items: [
                        for (final action in SecondPressAction.values)
                          DropdownMenuItem(
                            value: action,
                            child: Text(action.label),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        controller.setReviewKeys(
                          keys.copyWith(secondPress: value),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '选「不处理」后，重复按显示键不会提交评价。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () =>
                        controller.setReviewKeys(ReviewKeys.defaults),
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: const Text('恢复默认'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  LogicalKeyboardKey _keyOf(ReviewKeys keys, _KeyTarget target) {
    switch (target) {
      case _KeyTarget.reveal:
        return keys.reveal;
      case _KeyTarget.again:
        return keys.again;
      case _KeyTarget.hard:
        return keys.hard;
      case _KeyTarget.good:
        return keys.good;
    }
  }

  String _labelOf(_KeyTarget target) {
    switch (target) {
      case _KeyTarget.reveal:
        return '显示答案';
      case _KeyTarget.again:
        return '不认识';
      case _KeyTarget.hard:
        return '模糊';
      case _KeyTarget.good:
        return '认识';
    }
  }

  Future<void> _capture(BuildContext context, _KeyTarget target) async {
    final keys = controller.reviewKeys;
    final current = _keyOf(keys, target);
    final reserved = {...keys.all}..remove(current);

    final captured = await showDialog<LogicalKeyboardKey>(
      context: context,
      builder: (context) => _KeyCaptureDialog(
        actionLabel: _labelOf(target),
        current: current,
        reserved: reserved,
      ),
    );
    if (captured == null) return;

    switch (target) {
      case _KeyTarget.reveal:
        await controller.setReviewKeys(keys.copyWith(reveal: captured));
      case _KeyTarget.again:
        await controller.setReviewKeys(keys.copyWith(again: captured));
      case _KeyTarget.hard:
        await controller.setReviewKeys(keys.copyWith(hard: captured));
      case _KeyTarget.good:
        await controller.setReviewKeys(keys.copyWith(good: captured));
    }
  }
}

class _KeyRow extends StatelessWidget {
  const _KeyRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label),
          const Spacer(),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Tooltip(
              message: '点击修改',
              child: Container(
                constraints: const BoxConstraints(minWidth: 52),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: primary.withValues(alpha: 0.35)),
                ),
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyCaptureDialog extends StatefulWidget {
  const _KeyCaptureDialog({
    required this.actionLabel,
    required this.current,
    required this.reserved,
  });

  final String actionLabel;
  final LogicalKeyboardKey current;
  final Set<LogicalKeyboardKey> reserved;

  @override
  State<_KeyCaptureDialog> createState() => _KeyCaptureDialogState();
}

class _KeyCaptureDialogState extends State<_KeyCaptureDialog> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('设置「${widget.actionLabel}」的按键'),
      content: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          final key = event.logicalKey;
          if (key == LogicalKeyboardKey.escape) {
            Navigator.of(context).pop();
            return KeyEventResult.handled;
          }
          if (_isModifier(key)) return KeyEventResult.handled;
          if (widget.reserved.contains(key)) {
            setState(() => _error = '这个键已经用于其它功能');
            return KeyEventResult.handled;
          }
          Navigator.of(context).pop(key);
          return KeyEventResult.handled;
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('请直接按下想用的按键，支持字母、数字和 F1–F12。'),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('当前：'),
                const SizedBox(width: 6),
                Text(
                  widget.current.keyLabel.isEmpty
                      ? (widget.current.debugName ?? '—')
                      : widget.current.keyLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
      ],
    );
  }

  bool _isModifier(LogicalKeyboardKey key) {
    return key == LogicalKeyboardKey.shiftLeft ||
        key == LogicalKeyboardKey.shiftRight ||
        key == LogicalKeyboardKey.controlLeft ||
        key == LogicalKeyboardKey.controlRight ||
        key == LogicalKeyboardKey.altLeft ||
        key == LogicalKeyboardKey.altRight ||
        key == LogicalKeyboardKey.metaLeft ||
        key == LogicalKeyboardKey.metaRight ||
        key == LogicalKeyboardKey.capsLock;
  }
}
