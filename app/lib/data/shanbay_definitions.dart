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
