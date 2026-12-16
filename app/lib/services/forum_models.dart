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
  final DateTime createdAt;
  final int likeCount;
  final int commentCount;
  final bool likedByMe;

  bool get edited => updatedAt != null;

  factory ForumPost.fromMap(Map<String, dynamic> row) {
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
  });

  final String day;
  final String topic;
  final String topicZh;

  factory ForumDailyTopic.fromMap(Map<String, dynamic> row) {
    return ForumDailyTopic(
      day: (row['day'] ?? '').toString(),
      topic: (row['topic'] ?? '').toString(),
      topicZh: (row['topic_zh'] ?? '').toString(),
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
      createdAt:
          DateTime.tryParse((row['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
    );
  }

  ForumComment copyWith({
    String? translation,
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
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      likedByMe: likedByMe ?? this.likedByMe,
    );
  }
}
