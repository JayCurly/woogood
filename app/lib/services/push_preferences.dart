import 'package:shared_preferences/shared_preferences.dart';

/// 每日提醒设置，保存在本机。
class PushSettings {
  const PushSettings({
    required this.systemNotify,
    required this.autoGenerate,
    required this.readingReminder,
    required this.writingReminder,
    required this.readingMinutes,
    required this.writingMinutes,
    required this.studyReminder,
    required this.studyMinutes,
    required this.lastReadingDate,
    required this.lastWritingDate,
    required this.lastStudyDate,
  });

  final bool systemNotify;

  /// 到点自动生成阅读/写作（仅电脑端，且 App 正在运行）。
  final bool autoGenerate;

  /// 每天提醒做阅读 / 写写作（手机端只有提醒）。
  final bool readingReminder;
  final bool writingReminder;

  final int readingMinutes;
  final int writingMinutes;
  final bool studyReminder;
  final int studyMinutes;
  final String lastReadingDate;
  final String lastWritingDate;
  final String lastStudyDate;

  static const defaults = PushSettings(
    systemNotify: false,
    autoGenerate: false,
    readingReminder: false,
    writingReminder: false,
    readingMinutes: 7 * 60 + 30,
    writingMinutes: 20 * 60,
    studyReminder: false,
    studyMinutes: 21 * 60,
    lastReadingDate: '',
    lastWritingDate: '',
    lastStudyDate: '',
  );

  PushSettings copyWith({
    bool? systemNotify,
    bool? autoGenerate,
    bool? readingReminder,
    bool? writingReminder,
    int? readingMinutes,
    int? writingMinutes,
    bool? studyReminder,
    int? studyMinutes,
    String? lastReadingDate,
    String? lastWritingDate,
    String? lastStudyDate,
  }) {
    return PushSettings(
      systemNotify: systemNotify ?? this.systemNotify,
      autoGenerate: autoGenerate ?? this.autoGenerate,
      readingReminder: readingReminder ?? this.readingReminder,
      writingReminder: writingReminder ?? this.writingReminder,
      readingMinutes: readingMinutes ?? this.readingMinutes,
      writingMinutes: writingMinutes ?? this.writingMinutes,
      studyReminder: studyReminder ?? this.studyReminder,
      studyMinutes: studyMinutes ?? this.studyMinutes,
      lastReadingDate: lastReadingDate ?? this.lastReadingDate,
      lastWritingDate: lastWritingDate ?? this.lastWritingDate,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
    );
  }
}

class PushPreferences {
  /// 1.5.0 之后通知、提醒、自动生成都改成默认关闭。
  /// 老版本存过的 true 会在升级后一次性清掉，之后用户再手动打开就不动它。
  static const _defaultsVersionKey = 'push_defaults_v2';

  static Future<PushSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_defaultsVersionKey) ?? false)) {
      await prefs.setBool('push_system', false);
      await prefs.setBool('push_auto', false);
      await prefs.setBool('push_study_enabled', false);
      await prefs.setBool(_defaultsVersionKey, true);
    }
    const fallback = PushSettings.defaults;
    return PushSettings(
      systemNotify: prefs.getBool('push_system') ?? fallback.systemNotify,
      autoGenerate: prefs.getBool('push_auto') ?? fallback.autoGenerate,
      readingReminder:
          prefs.getBool('push_reading_enabled') ?? fallback.readingReminder,
      writingReminder:
          prefs.getBool('push_writing_enabled') ?? fallback.writingReminder,
      readingMinutes:
          prefs.getInt('push_reading_minutes') ?? fallback.readingMinutes,
      writingMinutes:
          prefs.getInt('push_writing_minutes') ?? fallback.writingMinutes,
      studyReminder:
          prefs.getBool('push_study_enabled') ?? fallback.studyReminder,
      studyMinutes: prefs.getInt('push_study_minutes') ?? fallback.studyMinutes,
      lastReadingDate: prefs.getString('push_last_reading') ?? '',
      lastWritingDate: prefs.getString('push_last_writing') ?? '',
      lastStudyDate: prefs.getString('push_last_study') ?? '',
    );
  }

  static Future<void> save(PushSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('push_system', settings.systemNotify);
    await prefs.setBool('push_auto', settings.autoGenerate);
    await prefs.setBool('push_reading_enabled', settings.readingReminder);
    await prefs.setBool('push_writing_enabled', settings.writingReminder);
    await prefs.setInt('push_reading_minutes', settings.readingMinutes);
    await prefs.setInt('push_writing_minutes', settings.writingMinutes);
    await prefs.setBool('push_study_enabled', settings.studyReminder);
    await prefs.setInt('push_study_minutes', settings.studyMinutes);
    await prefs.setString('push_last_reading', settings.lastReadingDate);
    await prefs.setString('push_last_writing', settings.lastWritingDate);
    await prefs.setString('push_last_study', settings.lastStudyDate);
  }
}
