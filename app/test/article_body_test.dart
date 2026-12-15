import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';

void main() {
  test('正文、词库、翻译可以拆开', () {
    const raw =
        'First paragraph.\n\nSecond paragraph.\n\n'
        '[[BANK]]{"A":"adapt","B":"adopt"}\n\n'
        '[[ZH]] ["第一段","第二段"]';
    final extras = parseArticleBody(raw);
    expect(extras.body, 'First paragraph.\n\nSecond paragraph.');
    expect(extras.bank['A'], 'adapt');
    expect(extras.bank.length, 2);
    expect(extras.translations, ['第一段', '第二段']);
  });

  test('没有标记时原样返回', () {
    final extras = parseArticleBody('Only text.');
    expect(extras.body, 'Only text.');
    expect(extras.bank, isEmpty);
    expect(extras.translations, isEmpty);
  });

  test('按空行分段，单换行时退化为按行分段', () {
    expect(splitParagraphs('A\n\nB\n\nC'), ['A', 'B', 'C']);
    expect(splitParagraphs('A\nB\nC'), ['A', 'B', 'C']);
    expect(splitParagraphs('A'), ['A']);
  });

  test('段落偏移能对回全文，批注不会错位', () {
    const body = 'Alpha beta.\n\n  Gamma delta.  \n\nEpsilon zeta.';
    final spans = splitParagraphSpans(body);
    expect(spans.map((span) => span.text), [
      'Alpha beta.',
      'Gamma delta.',
      'Epsilon zeta.',
    ]);
    for (final span in spans) {
      expect(body.substring(span.start, span.start + span.text.length), span.text);
    }
  });
}
