import '../data/reading_repository.dart';
import 'exam_level.dart';

/// 一个题型在某个考试里的定位。
class ReadingTypeSpec {
  const ReadingTypeSpec({
    required this.type,
    required this.label,
    required this.format,
  });

  final ExerciseType type;

  /// 展示名。同一个 `newType` 在英语一叫「七选五」，英语二叫「多项对应」。
  final String label;

  /// 格式摘要，例如「1 篇 · 10 空 · 15 词」。
  final String format;
}

/// 各考试大纲下的客观题题型。
///
/// 依据：
/// - 四六级（2016 改革后）：词汇理解（选词填空）10 空 / 15 词、长篇阅读（段落匹配）
///   10 题、仔细阅读 2 篇共 10 题；阅读合计 35%。
/// - 考研英语一：完形填空 20 空、阅读 Part A 4 篇共 20 题、Part B 新题型 5 题
///   （七选五 / 排序 / 小标题）。
/// - 考研英语二：完形填空 20 空、阅读 Part A 4 篇共 20 题、Part B 5 题
///   （多项对应 / 小标题）。
///
/// 详细说明见 `docs/reading-types.md`。
List<ReadingTypeSpec> readingTypesFor(ExamLevel level) => switch (level) {
  ExamLevel.cet4 => const [
    ReadingTypeSpec(
      type: ExerciseType.reading,
      label: '仔细阅读',
      format: '1 篇 · 5 题 · 四选一',
    ),
    ReadingTypeSpec(
      type: ExerciseType.bankedCloze,
      label: '选词填空',
      format: '1 篇 · 10 空 · 15 词',
    ),
    ReadingTypeSpec(
      type: ExerciseType.matching,
      label: '长篇阅读',
      format: '1 篇 · 10 题 · 段落匹配',
    ),
  ],
  ExamLevel.cet6 => const [
    ReadingTypeSpec(
      type: ExerciseType.reading,
      label: '仔细阅读',
      format: '1 篇 · 5 题 · 四选一',
    ),
    ReadingTypeSpec(
      type: ExerciseType.bankedCloze,
      label: '选词填空',
      format: '1 篇 · 10 空 · 15 词',
    ),
    ReadingTypeSpec(
      type: ExerciseType.matching,
      label: '长篇阅读',
      format: '1 篇 · 10 题 · 段落匹配',
    ),
  ],
  ExamLevel.english1 => const [
    ReadingTypeSpec(
      type: ExerciseType.reading,
      label: '阅读理解',
      format: '1 篇 · 5 题 · 四选一',
    ),
    ReadingTypeSpec(
      type: ExerciseType.cloze,
      label: '完形填空',
      format: '1 篇 · 20 空 · 四选一',
    ),
    ReadingTypeSpec(
      type: ExerciseType.newType,
      label: '七选五',
      format: '1 篇 · 5 空 · 7 选项',
    ),
  ],
  ExamLevel.english2 => const [
    ReadingTypeSpec(
      type: ExerciseType.reading,
      label: '阅读理解',
      format: '1 篇 · 5 题 · 四选一',
    ),
    ReadingTypeSpec(
      type: ExerciseType.cloze,
      label: '完形填空',
      format: '1 篇 · 20 空 · 四选一',
    ),
    ReadingTypeSpec(
      type: ExerciseType.newType,
      label: '多项对应',
      format: '1 篇 · 5 题 · 7 选项',
    ),
  ],
};

/// 取某个题型的展示名；不支持的组合回落到题型自带的 label。
String readingTypeLabel(ExamLevel level, ExerciseType type) {
  for (final spec in readingTypesFor(level)) {
    if (spec.type == type) return spec.label;
  }
  return type.label;
}

/// 该考试是否包含某个题型。
bool readingTypeSupported(ExamLevel level, ExerciseType type) {
  return readingTypesFor(level).any((spec) => spec.type == type);
}
