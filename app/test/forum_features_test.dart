import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/services/forum_comment_sort.dart';
import 'package:kaoyan_english_app/services/forum_draft_store.dart';
import 'package:kaoyan_english_app/services/forum_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('帖子草稿按账号和帖子保存、恢复、清空', () async {
    await ForumDraftStore.save(
      uid: 'user-a',
      draft: const ForumDraft(
        title: 'Draft title',
        body: 'Draft body',
        includeTopic: true,
      ),
    );
    final restored = await ForumDraftStore.load(uid: 'user-a');
    expect(restored?.title, 'Draft title');
    expect(restored?.body, 'Draft body');
    expect(restored?.includeTopic, isTrue);

    await ForumDraftStore.save(
      uid: 'user-a',
      postId: 'post-1',
      draft: const ForumDraft(title: 'Edit title', body: 'Edit body'),
    );
    expect((await ForumDraftStore.load(uid: 'user-a'))?.title, 'Draft title');
    expect(
      (await ForumDraftStore.load(uid: 'user-a', postId: 'post-1'))?.title,
      'Edit title',
    );
    expect(await ForumDraftStore.load(uid: 'user-b'), isNull);

    await ForumDraftStore.clear(uid: 'user-a');
    await ForumDraftStore.clear(uid: 'user-a', postId: 'post-1');
    expect(await ForumDraftStore.load(uid: 'user-a'), isNull);
    expect(await ForumDraftStore.load(uid: 'user-a', postId: 'post-1'), isNull);
  });

  test('AI 修改稿与普通编辑草稿分开保存和清除', () async {
    await ForumDraftStore.save(
      uid: 'user-a',
      postId: 'post-1',
      draft: const ForumDraft(title: 'My draft', body: 'Original edit body'),
    );
    await ForumDraftStore.saveRevision(
      uid: 'user-a',
      postId: 'post-1',
      draft: const ForumDraft(title: 'AI title', body: 'AI revision body'),
    );
    expect(
      (await ForumDraftStore.load(uid: 'user-a', postId: 'post-1'))?.title,
      'My draft',
    );
    expect(
      (await ForumDraftStore.loadRevision(uid: 'user-a', postId: 'post-1'))
          ?.body,
      'AI revision body',
    );
    await ForumDraftStore.clearRevision(uid: 'user-a', postId: 'post-1');
    expect(
      await ForumDraftStore.loadRevision(uid: 'user-a', postId: 'post-1'),
      isNull,
    );
    expect(
      (await ForumDraftStore.load(uid: 'user-a', postId: 'post-1'))?.title,
      'My draft',
    );
  });

  test('话题候选可以解析类别与中英文', () {
    final candidate = ForumTopicCandidate.fromMap({
      'en': ' What small habit makes you happy? ',
      'zh': ' 哪个小习惯让你开心？ ',
      'category': '生活习惯',
    });
    expect(candidate.topic, 'What small habit makes you happy?');
    expect(candidate.topicZh, '哪个小习惯让你开心？');
    expect(candidate.category, '生活习惯');
    expect(candidate.isEmpty, isFalse);
  });

  test('消息通知和评论回复字段可以解析', () {
    final notification = ForumNotification.fromMap({
      'id': 'n1',
      'user_id': 'u1',
      'actor_id': 'u2',
      'actor_nickname': 'Sunny4827',
      'type': 'comment_reply',
      'post_id': 'p1',
      'comment_id': 'c2',
      'excerpt': 'Nice point!',
      'created_at': '2026-12-17T10:00:00Z',
    });
    expect(notification.actionText, '回复了你的评论');
    expect(notification.isRead, isFalse);

    final comment = ForumComment.fromMap({
      'id': 'c2',
      'post_id': 'p1',
      'user_id': 'u2',
      'nickname': 'Sunny4827',
      'body': 'Nice point!',
      'month': '2026-12',
      'reply_to_id': 'c1',
      'reply_to_nickname': 'Jay',
      'created_at': '2026-12-17T10:00:00Z',
    });
    expect(comment.replyToId, 'c1');
    expect(comment.replyToNickname, 'Jay');
    expect(comment.copyWith(replyToId: '').replyToId, isEmpty);
    expect(comment.copyWith(replyToId: '').replyToNickname, 'Jay');
  });

  test('评论排序默认最早在前，可切换并记住最新在前', () async {
    final older = ForumComment(
      id: 'c1',
      postId: 'p1',
      userId: 'u1',
      nickname: 'A',
      body: 'old',
      month: '2026-12',
      createdAt: DateTime(2026, 12, 17, 10),
    );
    final newer = ForumComment(
      id: 'c2',
      postId: 'p1',
      userId: 'u2',
      nickname: 'B',
      body: 'new',
      month: '2026-12',
      createdAt: DateTime(2026, 12, 17, 11),
    );
    expect(await ForumCommentSortStore.load(), ForumCommentOrder.oldestFirst);
    expect(
      sortForumComments([newer, older], ForumCommentOrder.oldestFirst)
          .map((item) => item.id),
      ['c1', 'c2'],
    );
    expect(
      sortForumComments([older, newer], ForumCommentOrder.newestFirst)
          .map((item) => item.id),
      ['c2', 'c1'],
    );
    await ForumCommentSortStore.save(ForumCommentOrder.newestFirst);
    expect(await ForumCommentSortStore.load(), ForumCommentOrder.newestFirst);
  });

  test('AI 修改稿可以解析标题和正文', () {
    final revision = ForumRevision.fromMap({
      'title': ' Better title ',
      'body': ' Better body ',
    });
    expect(revision.title, 'Better title');
    expect(revision.body, 'Better body');
    expect(revision.isEmpty, isFalse);
    expect(
      ForumRevision.fromMap({'title': '', 'body': 'body'}).isEmpty,
      isTrue,
    );
  });
}
