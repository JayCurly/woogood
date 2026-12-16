import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/services/article_speech.dart';
import 'package:kaoyan_english_app/services/reading_vocab.dart';

void main() {
  test('外刊朗读按句切块，长句不会塞进一整块', () {
    final chunks = ArticleSpeechController.splitSpeechChunks(
      'First sentence here. Second sentence follows! Third one? '
      '${'word ' * 80}',
    );
    expect(chunks.length, greaterThan(1));
    expect(chunks.every((chunk) => chunk.length <= 210), isTrue);
  });

  test('重点词 JSON 可以编码和解析，坏数据会被忽略', () {
    final items = [
      const KeyWordItem(
        paragraph: 0,
        word: 'take a toll',
        meaning: '造成损失',
        type: 'phrase',
      ),
      const KeyWordItem(paragraph: 2, word: 'ceasefire', meaning: '停火'),
    ];
    final parsed = parseKeyWords(encodeKeyWords(items));
    expect(parsed.length, 2);
    expect(parsed.first.word, 'take a toll');
    expect(parsed.first.type, 'phrase');
    expect(parsed.last.paragraph, 2);
    expect(parseKeyWords('not json'), isEmpty);
  });
}
