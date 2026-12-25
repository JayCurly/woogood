import 'cloud_config.dart';

/// 从 AI 写作建议里提取「3. 更好的写法」部分的候选句子，供一键收藏。
List<String> extractBetterWritingLines(String feedback) {
  final lines = feedback.split(RegExp(r'\r?\n'));
  var inside = false;
  final result = <String>[];
  for (final raw in lines) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final isPart3 = RegExp(r'^(?:3[.、．]|三[、.．])\s*更好的写法').hasMatch(line);
    final isPart4 = RegExp(r'^(?:4[.、．]|四[、.．])\s*总评').hasMatch(line);
    if (isPart3) {
      inside = true;
      continue;
    }
    if (inside && isPart4) break;
    if (!inside) continue;
    var cleaned = line
        .replaceFirst(RegExp(r'^[-*•·\d]+[.、．)）:：\s]*'), '')
        .replaceFirst(RegExp(r'^(?:改写|版本|示例|更好的写法)\s*\d*\s*[:：]\s*'), '')
        .trim();
    if (cleaned.length < 6) continue;
    if (cleaned.startsWith('```')) continue;
    result.add(cleaned);
    if (result.length >= 4) break;
  }
  return result;
}

/// 论坛帖子图片：保存 Storage 路径和宽高，展示时拼公开地址。
class ForumImage {
  const ForumImage({
    required this.path,
    this.width = 0,
    this.height = 0,
  });

  final String path;
  final int width;
  final int height;

  bool get isEmpty => path.trim().isEmpty;

  String get url {
    final base = (CloudConfig.url ?? CloudConfig.defaultUrl).replaceAll(
      RegExp(r'/+$'),
      '',
    );
    final encoded = path
        .split('/')
        .where((part) => part.isNotEmpty)
        .map(Uri.encodeComponent)
        .join('/');
    return '$base/storage/v1/object/public/forum-images/$encoded';
  }

  factory ForumImage.fromMap(Map<String, dynamic> row) {
    return ForumImage(
      path: (row['path'] ?? '').toString().trim(),
      width: (row['width'] as num?)?.toInt() ?? 0,
      height: (row['height'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'path': path,
    'width': width,
    'height': height,
  };
}

class ForumPost {
  const ForumPost({
    required this.id,
    required this.userId,
    required this.nickname,
    required this.title,
    required this.body,
    required this.month,
    required this.featured,
    required this.createdAt,
    this.featuredAt,
    this.updatedAt,
    this.topicDay = '',
    this.topic = '',
    this.topicTranslation = '',
    this.translation = '',
    this.images = const [],
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByMe = false,
  });

  final String id;
  final String userId;
  final String nickname;
  final String title;
  final String body;
  final String month;
  final bool featured;
  final DateTime? featuredAt;
  final DateTime? updatedAt;
  final String topicDay;
  final String topic;
  final String topicTranslation;
  final String translation;
  final List<ForumImage> images;
  final DateTime createdAt;
  final int likeCount;
  final int commentCount;
  final bool likedByMe;

  bool get edited => updatedAt != null;

  factory ForumPost.fromMap(Map<String, dynamic> row) {
    final images = <ForumImage>[];
    final rawImages = row['images'];
    if (rawImages is List) {
      for (final raw in rawImages) {
        if (raw is! Map) continue;
        final image = ForumImage.fromMap(Map<String, dynamic>.from(raw));
        if (!image.isEmpty) images.add(image);
      }
    }
    return ForumPost(
      id: (row['id'] ?? '').toString(),
      userId: (row['user_id'] ?? '').toString(),
      nickname: (row['nickname'] ?? '').toString(),
      title: (row['title'] ?? '').toString(),
      body: (row['body'] ?? '').toString(),
      month: (row['month'] ?? '').toString(),
      featured: row['featured'] == true,
      featuredAt: DateTime.tryParse(
        (row['featured_at'] ?? '').toString(),
      )?.toLocal(),
      updatedAt: DateTime.tryParse(
        (row['updated_at'] ?? '').toString(),
      )?.toLocal(),
      topicDay: (row['topic_day'] ?? '').toString(),
      topic: (row['topic_text'] ?? '').toString(),
      topicTranslation: (row['topic_translation'] ?? '').toString(),
      translation: (row['translation'] ?? '').toString(),
      images: images,
      createdAt:
          DateTime.tryParse((row['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
    );
  }

  ForumPost copyWith({
    String? title,
    String? body,
    String? translation,
    bool? featured,
    DateTime? featuredAt,
    bool clearFeaturedAt = false,
    DateTime? updatedAt,
    String? topicDay,
    String? topic,
    String? topicTranslation,
    List<ForumImage>? images,
    int? likeCount,
    int? commentCount,
    bool? likedByMe,
    String? nickname,
  }) {
    return ForumPost(
      id: id,
      userId: userId,
      nickname: nickname ?? this.nickname,
      title: title ?? this.title,
      body: body ?? this.body,
      month: month,
      featured: featured ?? this.featured,
      featuredAt: clearFeaturedAt ? null : (featuredAt ?? this.featuredAt),
      updatedAt: updatedAt ?? this.updatedAt,
      topicDay: topicDay ?? this.topicDay,
      topic: topic ?? this.topic,
      topicTranslation: topicTranslation ?? this.topicTranslation,
      translation: translation ?? this.translation,
      images: images ?? this.images,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      likedByMe: likedByMe ?? this.likedByMe,
    );
  }
}

class ForumDailyTopic {
  const ForumDailyTopic({
    required this.day,
    required this.topic,
    this.topicZh = '',
    this.category = '',
  });

  final String day;
  final String topic;
  final String topicZh;
  final String category;

  factory ForumDailyTopic.fromMap(Map<String, dynamic> row) {
    return ForumDailyTopic(
      day: (row['day'] ?? '').toString(),
      topic: (row['topic'] ?? '').toString(),
      topicZh: (row['topic_zh'] ?? '').toString(),
      category: (row['category'] ?? '').toString().trim(),
    );
  }
}

class ForumTopicCandidate {
  const ForumTopicCandidate({
    required this.topic,
    required this.topicZh,
    this.category = '',
  });

  final String topic;
  final String topicZh;
  final String category;

  bool get isEmpty => topic.trim().isEmpty;

  factory ForumTopicCandidate.fromMap(Map<String, dynamic> row) {
    return ForumTopicCandidate(
      topic: (row['en'] ?? row['topic'] ?? '').toString().trim(),
      topicZh: (row['zh'] ?? row['topicZh'] ?? row['topic_zh'] ?? '')
          .toString()
          .trim(),
      category: (row['category'] ?? '').toString().trim(),
    );
  }
}

class ForumComment {
  const ForumComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.nickname,
    required this.body,
    required this.month,
    required this.createdAt,
    this.translation = '',
    this.replyToId = '',
    this.replyToNickname = '',
    this.likeCount = 0,
    this.likedByMe = false,
  });

  final String id;
  final String postId;
  final String userId;
  final String nickname;
  final String body;
  final String month;
  final String translation;
  final String replyToId;
  final String replyToNickname;
  final DateTime createdAt;
  final int likeCount;
  final bool likedByMe;

  factory ForumComment.fromMap(Map<String, dynamic> row) {
    return ForumComment(
      id: (row['id'] ?? '').toString(),
      postId: (row['post_id'] ?? '').toString(),
      userId: (row['user_id'] ?? '').toString(),
      nickname: (row['nickname'] ?? '').toString(),
      body: (row['body'] ?? '').toString(),
      month: (row['month'] ?? '').toString(),
      translation: (row['translation'] ?? '').toString(),
      replyToId: (row['reply_to_id'] ?? '').toString().trim(),
      replyToNickname: (row['reply_to_nickname'] ?? '').toString().trim(),
      createdAt:
          DateTime.tryParse((row['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
    );
  }

  ForumComment copyWith({
    String? translation,
    String? replyToId,
    String? replyToNickname,
    int? likeCount,
    bool? likedByMe,
  }) {
    return ForumComment(
      id: id,
      postId: postId,
      userId: userId,
      nickname: nickname,
      body: body,
      month: month,
      translation: translation ?? this.translation,
      replyToId: replyToId ?? this.replyToId,
      replyToNickname: replyToNickname ?? this.replyToNickname,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      likedByMe: likedByMe ?? this.likedByMe,
    );
  }
}

/// 论坛 AI 写作建议生成的可编辑修改稿，保存前不会覆盖原帖。
class ForumRevision {
  const ForumRevision({required this.title, required this.body});

  final String title;
  final String body;

  bool get isEmpty => title.trim().isEmpty || body.trim().isEmpty;

  factory ForumRevision.fromMap(Map<String, dynamic> row) {
    return ForumRevision(
      title: (row['title'] ?? '').toString().trim(),
      body: (row['body'] ?? '').toString().trim(),
    );
  }
}

/// 「我的评论」列表项：自己的评论 + 所属帖子标题。
class MyForumComment {
  const MyForumComment({required this.comment, required this.postTitle});

  final ForumComment comment;
  final String postTitle;
}

/// 回声 App 内消息通知。
class ForumNotification {
  const ForumNotification({
    required this.id,
    required this.userId,
    required this.actorId,
    required this.actorNickname,
    required this.type,
    required this.createdAt,
    this.postId = '',
    this.commentId = '',
    this.excerpt = '',
    this.readAt,
  });

  final String id;
  final String userId;
  final String actorId;
  final String actorNickname;

  /// post_like / comment_like / post_comment / comment_reply
  final String type;
  final String postId;
  final String commentId;
  final String excerpt;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  String get actionText => switch (type) {
    'post_like' => '赞了你的帖子',
    'comment_like' => '赞了你的评论',
    'post_comment' => '评论了你的帖子',
    'comment_reply' => '回复了你的评论',
    _ => '与你互动了',
  };

  factory ForumNotification.fromMap(Map<String, dynamic> row) {
    return ForumNotification(
      id: (row['id'] ?? '').toString(),
      userId: (row['user_id'] ?? '').toString(),
      actorId: (row['actor_id'] ?? '').toString(),
      actorNickname: (row['actor_nickname'] ?? '').toString().trim().isEmpty
          ? '同学'
          : (row['actor_nickname'] ?? '').toString().trim(),
      type: (row['type'] ?? '').toString(),
      postId: (row['post_id'] ?? '').toString(),
      commentId: (row['comment_id'] ?? '').toString(),
      excerpt: (row['excerpt'] ?? '').toString().trim(),
      createdAt:
          DateTime.tryParse((row['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
      readAt: DateTime.tryParse(
        (row['read_at'] ?? '').toString(),
      )?.toLocal(),
    );
  }

  ForumNotification copyWith({DateTime? readAt}) {
    return ForumNotification(
      id: id,
      userId: userId,
      actorId: actorId,
      actorNickname: actorNickname,
      type: type,
      postId: postId,
      commentId: commentId,
      excerpt: excerpt,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
    );
  }
}
