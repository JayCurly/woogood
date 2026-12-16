import 'package:kaoyan_english_app/data/dictionary_repository.dart';

class FakeDictionary
    implements DictionaryLookup, DictionarySearch, DictionaryTagSearch {
  @override
  Future<DictionaryEntry?> lookup(String word) async {
    return DictionaryEntry(
      word: word,
      phonetic: '/test/',
      translation: '测试释义：$word',
      definition: 'test definition for $word',
      tags: 'ky',
      collins: 0,
      oxford: 0,
      bnc: 0,
      frq: 0,
      exchange: '',
    );
  }

  @override
  Future<List<DictionaryEntry>> search(String query, {int limit = 30}) async {
    final word = query.trim();
    if (word.isEmpty) return const [];
    final entry = await lookup(word);
    return entry == null ? const [] : [entry];
  }

  @override
  Future<int> countByTags(List<String> tags) async => tags.isEmpty ? 0 : 1;

  @override
  Future<List<DictionaryEntry>> listByTags(
    List<String> tags, {
    int limit = 200,
    int offset = 0,
  }) async {
    if (tags.isEmpty || offset > 0) return const [];
    final entry = await lookup('abandon');
    return entry == null ? const [] : [entry];
  }
}
