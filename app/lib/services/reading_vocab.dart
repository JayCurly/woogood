import 'dart:convert';

import '../data/dictionary_repository.dart';

/// 外刊每段的重点词 / 短语（发布时由 AI 生成，随文章同步）。
class KeyWordItem {
  const KeyWordItem({
    required this.paragraph,
    required this.word,
    required this.meaning,
    this.type = 'word',
  });

  /// 0-based 段落序号。
  final int paragraph;
  final String word;
  final String meaning;

  /// word 或 phrase。
  final String type;

  Map<String, dynamic> toMap() => {
    'paragraph': paragraph,
    'word': word,
    'meaning': meaning,
    'type': type,
  };

  static KeyWordItem? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final paragraph = (raw['paragraph'] as num?)?.toInt();
    final word = (raw['word'] ?? '').toString().trim();
    final meaning = (raw['meaning'] ?? '').toString().trim();
    if (paragraph == null || paragraph < 0 || word.isEmpty || meaning.isEmpty) {
      return null;
    }
    return KeyWordItem(
      paragraph: paragraph,
      word: word,
      meaning: meaning,
      type: (raw['type'] ?? 'word').toString() == 'phrase' ? 'phrase' : 'word',
    );
  }
}

List<KeyWordItem> parseKeyWords(String raw) {
  if (raw.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    final result = <KeyWordItem>[];
    for (final item in decoded) {
      final word = KeyWordItem.fromMap(item);
      if (word != null) result.add(word);
    }
    return result;
  } catch (_) {
    return const [];
  }
}

String encodeKeyWords(List<KeyWordItem> items) {
  if (items.isEmpty) return '';
  return jsonEncode([for (final item in items) item.toMap()]);
}

const _localStopWords = {
  'the', 'and', 'for', 'that', 'this', 'with', 'from', 'have', 'has',
  'had', 'are', 'was', 'were', 'been', 'being', 'will', 'would',
  'could', 'should', 'can', 'may', 'might', 'must', 'not', 'but',
  'its', 'their', 'they', 'them', 'there', 'here', 'when', 'where',
  'which', 'while', 'what', 'who', 'whom', 'whose', 'how', 'why',
  'into', 'over', 'under', 'after', 'before', 'about', 'against',
  'between', 'through', 'during', 'without', 'within', 'than',
  'then', 'also', 'more', 'most', 'some', 'such', 'only', 'very',
  'just', 'even', 'still', 'other', 'another', 'because', 'though',
  'although', 'however', 'therefore', 'said', 'says', 'say', 'one',
  'two', 'three', 'many', 'much', 'make', 'made', 'take', 'took',
  'year', 'years', 'people', 'time', 'like', 'well', 'back', 'new',
};

/// 旧文章没有 AI 重点词时，用离线词典的考研/四六级/托福标签兜底挑 1–3 个。
Future<List<KeyWordItem>> extractLocalKeyWords({
  required int paragraphIndex,
  required String paragraph,
  required Future<DictionaryEntry?> Function(String word) lookup,
}) async {
  final tokens = <String>[];
  final seen = <String>{};
  for (final match in RegExp(r"[A-Za-z][A-Za-z'-]{2,}").allMatches(paragraph)) {
    var word = match.group(0)!.toLowerCase();
    if (word.endsWith("'s")) word = word.substring(0, word.length - 2);
    if (word.length < 4 || _localStopWords.contains(word)) continue;
    if (seen.add(word)) tokens.add(word);
  }
  final scored = <({String word, double score, String meaning})>[];
  for (final word in tokens) {
    final entry = await lookup(word);
    if (entry == null || entry.translation.trim().isEmpty) continue;
    final tags = entry.tags.toLowerCase().split(RegExp(r'\s+')).toSet();
    var score = 0.0;
    if (tags.contains('ky')) score += 8;
    if (tags.contains('toefl') || tags.contains('ielts') || tags.contains('gre')) {
      score += 4;
    }
    if (tags.contains('cet6')) score += 3;
    if (tags.contains('cet4')) score += 1;
    if (entry.frq > 0 && entry.frq <= 5000) score += 1;
    if (score < 3) continue;
    final meaning = entry.translation
        .replaceAll('\\n', '；')
        .split('\n')
        .first
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    scored.add((
      word: word,
      score: score,
      meaning: meaning.length > 42 ? '${meaning.substring(0, 42)}…' : meaning,
    ));
  }
  scored.sort((a, b) => b.score.compareTo(a.score));
  return [
    for (final item in scored.take(3))
      KeyWordItem(
        paragraph: paragraphIndex,
        word: item.word,
        meaning: item.meaning,
      ),
  ];
}
