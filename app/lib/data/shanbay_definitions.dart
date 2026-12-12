import 'dart:convert';

import '../core/word_text.dart';

/// 一条释义，例如「adj. 独自的，单独的」。
class SenseLine {
  const SenseLine({
    required this.language,
    required this.partOfSpeech,
    required this.definition,
  });

  final String language;
  final String partOfSpeech;
  final String definition;

  String get display =>
      partOfSpeech.isEmpty ? definition : '$partOfSpeech $definition';
}

/// 一个单词的完整词条信息。
class WordDefinitionEntry {
  const WordDefinitionEntry({
    required this.word,
    required this.phoneticUk,
    required this.phoneticUs,
    required this.audioUkUrl,
    required this.audioUsUrl,
    required this.senses,
  });

  final String word;
  final String phoneticUk;
  final String phoneticUs;
  final String audioUkUrl;
  final String audioUsUrl;
  final List<SenseLine> senses;

  String get normalized => normalizeWord(word);
}

class DefinitionImport {
  const DefinitionImport({
    required this.entries,
    required this.errors,
    required this.source,
  });

  final List<WordDefinitionEntry> entries;
  final List<String> errors;
  final String source;

  bool get isValid => entries.isNotEmpty;
}

class DefinitionImportResult {
  const DefinitionImportResult({
    required this.wordsMatched,
    required this.wordsMissing,
    required this.sensesWritten,
  });

  final int wordsMatched;
  final int wordsMissing;
  final int sensesWritten;
}

/// 解析 `shanbay_definitions.json`。
///
/// 兼容两种顶层结构：
///   {"words": [ {...}, {...} ]}
///   {"words": { "solitary": {...} }}
DefinitionImport parseDefinitionJson(String text, String source) {
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    throw const FormatException('释义文件不是有效的 JSON。');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('释义文件顶层必须是 JSON 对象。');
  }

  final raw = decoded['words'];
  final entries = <WordDefinitionEntry>[];
  final errors = <String>[];

  Iterable<Map<String, dynamic>> items() sync* {
    if (raw is List) {
      for (final item in raw) {
        if (item is Map<String, dynamic>) yield item;
      }
    } else if (raw is Map<String, dynamic>) {
      for (final entry in raw.entries) {
        if (entry.value is Map<String, dynamic>) {
          yield {'word': entry.key, ...entry.value as Map<String, dynamic>};
        }
      }
    }
  }

  var index = 0;
  for (final item in items()) {
    index++;
    final word = (item['word'] as String? ?? '').trim();
    if (word.isEmpty) {
      errors.add('第 $index 条：缺少 word 字段。');
      continue;
    }

    final rawSenses = item['senses'];
    final senses = <SenseLine>[];
    if (rawSenses is List) {
      for (final sense in rawSenses) {
        if (sense is! Map<String, dynamic>) continue;
        final definition = (sense['def'] as String? ?? '').trim();
        if (definition.isEmpty) continue;
        senses.add(
          SenseLine(
            language: (sense['lang'] as String? ?? 'cn').toLowerCase(),
            partOfSpeech: (sense['pos'] as String? ?? '').trim(),
            definition: definition,
          ),
        );
      }
    }
    if (senses.isEmpty) {
      errors.add('$word：没有任何释义。');
      continue;
    }

    entries.add(
      WordDefinitionEntry(
        word: word,
        phoneticUk: (item['phonetic_uk'] as String? ?? '').trim(),
        phoneticUs: (item['phonetic_us'] as String? ?? '').trim(),
        audioUkUrl: (item['audio_uk'] as String? ?? '').trim(),
        audioUsUrl: (item['audio_us'] as String? ?? '').trim(),
        senses: senses,
      ),
    );
  }

  if (entries.isEmpty && errors.isEmpty) {
    errors.add('释义文件里没有可用数据。');
  }
  return DefinitionImport(entries: entries, errors: errors, source: source);
}
