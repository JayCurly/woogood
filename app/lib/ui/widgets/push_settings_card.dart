import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/push_preferences.dart';
import '../theme/app_spacing.dart';

/// 设置页里的「提醒」：系统通知、三种每日提醒，电脑端还可以到点自动生成。
class PushSettingsCard extends StatelessWidget {
  const PushSettingsCard({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final settings = controller.pushSettings;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('提醒', style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  Platform.isWindows
                      ? '到点会弹系统通知；电脑端还可以直接在后台生成阅读题和写作素材。'
                      : '到点在通知栏提醒你；手机不会在后台生成内容，想生成时到练习页点一下。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('系统通知'),
                  subtitle: const Text('关闭后不再弹通知，只在打开 App 时提示'),
                  value: settings.systemNotify,
                  onChanged: (value) =>
                      _save(settings.copyWith(systemNotify: value)),
                ),
                const Divider(height: 20),
                const Text('每日提醒'),
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('单词复习'),
                  subtitle: const Text('提醒你去过一遍今天的错词'),
                  value: settings.studyReminder,
                  onChanged: (value) =>
                      _save(settings.copyWith(studyReminder: value)),
                ),
                if (settings.studyReminder)
                  _TimeRow(
                    label: '单词提醒时间',
                    minutes: settings.studyMinutes,
                    onChanged: (minutes) =>
                        _save(settings.copyWith(studyMinutes: minutes)),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('阅读练习'),
                  subtitle: const Text('提醒你做一篇阅读'),
                  value: settings.readingReminder,
                  onChanged: (value) =>
                      _save(settings.copyWith(readingReminder: value)),
                ),
                if (settings.readingReminder ||
                    (Platform.isWindows && settings.autoGenerate))
                  _TimeRow(
                    label: '阅读时间',
                    minutes: settings.readingMinutes,
                    onChanged: (minutes) =>
                        _save(settings.copyWith(readingMinutes: minutes)),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('外刊'),
                  subtitle: const Text('提醒你去看今天的外刊'),
                  value: settings.externalReminder,
                  onChanged: (value) =>
                      _save(settings.copyWith(externalReminder: value)),
                ),
                if (settings.externalReminder)
                  _TimeRow(
                    label: '外刊时间',
                    minutes: settings.externalMinutes,
                    onChanged: (minutes) =>
                        _save(settings.copyWith(externalMinutes: minutes)),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('写作素材'),
                  subtitle: const Text('提醒你看今天的写作素材'),
                  value: settings.writingReminder,
                  onChanged: (value) =>
                      _save(settings.copyWith(writingReminder: value)),
                ),
                if (settings.writingReminder ||
                    (Platform.isWindows && settings.autoGenerate))
                  _TimeRow(
                    label: '写作时间',
                    minutes: settings.writingMinutes,
                    onChanged: (minutes) =>
                        _save(settings.copyWith(writingMinutes: minutes)),
                  ),
                if (Platform.isWindows) ...[
                  const Divider(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('到点自动生成'),
                    subtitle: const Text(
                      '仅在电脑端、且 App 正在运行时生成；使用这台电脑的 AI Key，不会花免费积分',
                    ),
                    value: settings.autoGenerate,
                    onChanged: (value) =>
                        _save(settings.copyWith(autoGenerate: value)),
                  ),
                  if (settings.autoGenerate)
                    Text(
                      '到阅读/写作时间时，如果今天还没生成，会自动生成一篇阅读题或一份写作素材，再弹通知。',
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

  Future<void> _save(PushSettings settings) {
    return controller.setPushSettings(settings);
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.minutes,
    required this.onChanged,
  });

  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Text(
        _format(minutes),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
        );
        if (picked != null) {
          onChanged(picked.hour * 60 + picked.minute);
        }
      },
    );
  }

  String _format(int value) {
    final hour = (value ~/ 60).toString().padLeft(2, '0');
    final minute = (value % 60).toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
