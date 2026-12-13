import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../services/push_preferences.dart';
import '../theme/app_spacing.dart';

/// 设置页里的「每日推送」：自动/手动、阅读写作时间、学习提醒。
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
                    Text('每日推送', style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '自动模式会在到点时生成当天内容（需要这台设备填了 AI Key），并同步到其他设备；手动模式只在你点生成时才产生内容。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('自动生成并推送'),
                  subtitle: const Text('关闭后改为手动生成'),
                  value: settings.autoGenerate,
                  onChanged: (value) =>
                      _save(settings.copyWith(autoGenerate: value)),
                ),
                if (settings.autoGenerate) ...[
                  _TimeRow(
                    label: '阅读推送时间',
                    minutes: settings.readingMinutes,
                    onChanged: (minutes) =>
                        _save(settings.copyWith(readingMinutes: minutes)),
                  ),
                  _TimeRow(
                    label: '写作推送时间',
                    minutes: settings.writingMinutes,
                    onChanged: (minutes) =>
                        _save(settings.copyWith(writingMinutes: minutes)),
                  ),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('系统通知'),
                  subtitle: const Text('关闭后只保留 App 内提示'),
                  value: settings.systemNotify,
                  onChanged: (value) =>
                      _save(settings.copyWith(systemNotify: value)),
                ),
                const Divider(height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('学习提醒'),
                  value: settings.studyReminder,
                  onChanged: (value) =>
                      _save(settings.copyWith(studyReminder: value)),
                ),
                if (settings.studyReminder)
                  _TimeRow(
                    label: '提醒时间',
                    minutes: settings.studyMinutes,
                    onChanged: (minutes) =>
                        _save(settings.copyWith(studyMinutes: minutes)),
                  ),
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
