import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/ui/pages/favorite_reader_page.dart';
import 'package:material_ui/material_ui.dart';

FavoriteItem _item({
  required FavoriteKind kind,
  required String title,
  required String content,
  required Map<String, Object?> extra,
}) {
  return FavoriteItem(
    id: '${kind.id}:test',
    kind: kind,
    refId: 'test',
    title: title,
    subtitle: '测试副标题',
    content: content,
    note: '',
    extra: extra,
    createdAt: DateTime(2026, 12, 16),
  );
}

void main() {
  testWidgets('整套阅读题收藏展示正文、题目、选项、解析和翻译', (tester) async {
    final item = _item(
      kind: FavoriteKind.question,
      title: 'A Quiet Change',
      content: 'First paragraph.\n\nSecond paragraph.',
      extra: {
        'source': 'reading_set',
        'exerciseType': 'reading',
        'typeLabel': '英语一 · 阅读理解',
        'wordCount': 2,
        'instructions': 'Read the passage and choose the best answer.',
        'body': 'First paragraph.\n\nSecond paragraph.',
        'bank': <String, String>{},
        'translations': ['第一段。', '第二段。'],
        'questions': [
          {
            'stem': 'What is the main idea?',
            'options': ['Option A', 'Option B'],
            'answerIndex': 1,
            'evidence': 'Second paragraph.',
            'explanation': 'B 正确，因为第二段点题。',
          },
        ],
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: FavoriteSnapshotView(item: item)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A Quiet Change'), findsOneWidget);
    expect(find.text('What is the main idea?'), findsOneWidget);
    expect(find.text('Option B'), findsOneWidget);
    expect(find.text('答案：B'), findsOneWidget);
    expect(find.textContaining('第二段点题'), findsOneWidget);
    expect(find.text('第一段。'), findsNothing);

    await tester.tap(find.text('查看中文翻译'));
    await tester.pumpAndSettle();
    expect(find.text('第一段。'), findsOneWidget);

    final text = favoritePlainText(item);
    expect(text, contains('Option A'));
    expect(text, contains('答案：B'));
    expect(text, contains('解析：B 正确'));
    expect(text, contains('第一段。'));
  });

  testWidgets('写作整套收藏展示题目要求、范文、好词好句和提示', (tester) async {
    final item = _item(
      kind: FavoriteKind.question,
      title: 'Online Learning',
      content: 'Essay body.',
      extra: {
        'source': 'writing',
        'promptCn': '写一篇关于线上学习的短文。',
        'essay': 'Essay body.',
        'phrases': [
          {'en': 'in the long run', 'zh': '从长远看', 'note': '适用于结尾'},
        ],
        'tips': ['注意三段结构'],
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: FavoriteSnapshotView(item: item)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('题目要求'), findsOneWidget);
    expect(find.text('写一篇关于线上学习的短文。'), findsOneWidget);
    expect(find.text('Essay body.'), findsOneWidget);
    expect(find.text('in the long run'), findsOneWidget);
    expect(find.textContaining('注意三段结构'), findsOneWidget);

    final text = favoritePlainText(item);
    expect(text, contains('好词好句'));
    expect(text, contains('in the long run'));
  });

  testWidgets('论坛收藏话题置顶、译文和建议可折叠并同步复制顺序', (tester) async {
    final item = _item(
      kind: FavoriteKind.article,
      title: 'Practice makes perfect',
      content: 'Original post body.',
      extra: {
        'source': 'forum',
        'postId': 'p1',
        'topic': 'Should students read news every day?',
        'topicTranslation': '学生应该每天读新闻吗？',
        'postTranslation': '原帖译文。',
        'feedback': '写作建议内容。',
        'comments': [
          {
            'nickname': 'Sunny1234',
            'createdAt': '2026-12-16T10:00:00.000Z',
            'body': 'Nice post!',
            'translation': '好帖！',
            'likeCount': 2,
          },
        ],
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: FavoriteSnapshotView(item: item)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('今日话题：Should students read news'), findsOneWidget);
    expect(find.textContaining('学生应该每天读新闻吗？'), findsOneWidget);
    expect(find.text('Original post body.'), findsOneWidget);
    expect(find.text('原帖译文。'), findsOneWidget);
    expect(find.text('写作建议内容。'), findsOneWidget);
    expect(find.text('Nice post!'), findsOneWidget);
    expect(find.text('好帖！'), findsOneWidget);
    expect(find.text('赞 2'), findsOneWidget);

    final topicTop = tester.getTopLeft(find.textContaining('今日话题：')).dy;
    final bodyTop = tester.getTopLeft(find.text('Original post body.')).dy;
    expect(topicTop, lessThan(bodyTop));

    await tester.tap(find.text('AI 译文'));
    await tester.pumpAndSettle();
    expect(find.text('原帖译文。'), findsNothing);
    expect(find.text('写作建议内容。'), findsOneWidget);

    await tester.ensureVisible(find.text('AI 写作建议（仅自己可见）'));
    await tester.tap(find.text('AI 写作建议（仅自己可见）'));
    await tester.pumpAndSettle();
    expect(find.text('写作建议内容。'), findsNothing);
    expect(find.text('原帖译文。'), findsNothing);

    await tester.tap(find.text('AI 写作建议（仅自己可见）'));
    await tester.pumpAndSettle();
    expect(find.text('写作建议内容。'), findsOneWidget);

    await tester.ensureVisible(find.text('AI 译文'));
    await tester.tap(find.text('AI 译文'));
    await tester.pumpAndSettle();
    expect(find.text('原帖译文。'), findsOneWidget);

    final text = favoritePlainText(item);
    final topicIndex = text.indexOf('今日话题：');
    final bodyIndex = text.indexOf('Original post body.');
    final translationIndex = text.indexOf('AI 译文：');
    final feedbackIndex = text.indexOf('AI 写作建议（仅自己可见）：');
    final commentIndex = text.indexOf('评论 1：');
    expect(topicIndex, isNonNegative);
    expect(topicIndex, lessThan(bodyIndex));
    expect(bodyIndex, lessThan(translationIndex));
    expect(translationIndex, lessThan(feedbackIndex));
    expect(feedbackIndex, lessThan(commentIndex));
  });

  testWidgets('外刊收藏可以展开中文翻译', (tester) async {
    final item = _item(
      kind: FavoriteKind.article,
      title: 'External News',
      content: 'First paragraph.\n\nSecond paragraph.',
      extra: {
        'source': 'external',
        'day': '2026-12-16',
        'translations': ['第一段。', '第二段。'],
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: FavoriteSnapshotView(item: item)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('First paragraph.'), findsOneWidget);
    expect(find.text('第一段。'), findsNothing);
    await tester.tap(find.text('查看中文翻译'));
    await tester.pumpAndSettle();
    expect(find.text('First paragraph.'), findsOneWidget);
    expect(find.text('第一段。'), findsOneWidget);
  });
}
