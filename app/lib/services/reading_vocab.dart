import 'dart:convert';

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
