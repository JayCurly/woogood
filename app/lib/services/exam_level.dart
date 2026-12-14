import 'package:shared_preferences/shared_preferences.dart';

/// 学习目标决定阅读/写作的难度与篇幅。
enum ExamLevel {
  cet4('cet4', '四级', '大学英语四级', '280-330', '120-180'),
  cet6('cet6', '六级', '大学英语六级', '350-420', '150-200'),
  english2('english2', '英语二', '考研英语二', '350-420', '150-170'),
  english1('english1', '英语一', '考研英语一', '380-450', '160-200');

  const ExamLevel(
    this.id,
    this.label,
    this.examName,
    this.readingWords,
    this.writingWords,
  );

  final String id;
  final String label;
  final String examName;
  final String readingWords;
  final String writingWords;

  String get shortLabel => switch (this) {
    ExamLevel.cet4 => '四级',
    ExamLevel.cet6 => '六级',
    ExamLevel.english2 => '英二',
    ExamLevel.english1 => '英一',
  };

  static ExamLevel byId(String? id) {
    return values.firstWhere(
      (level) => level.id == id,
      orElse: () => ExamLevel.english1,
    );
  }
}

class ExamLevelPreferences {
  static const _key = 'exam_level';

  static Future<ExamLevel> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ExamLevel.byId(prefs.getString(_key));
  }

  static Future<void> save(ExamLevel level) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, level.id);
  }
}
