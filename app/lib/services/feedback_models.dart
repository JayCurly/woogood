class FeedbackSubmitResult {
  const FeedbackSubmitResult({
    required this.rewarded,
    required this.alreadyRewardedToday,
  });

  final int rewarded;
  final bool alreadyRewardedToday;
}

class UserFeedbackItem {
  const UserFeedbackItem({
    required this.id,
    required this.email,
    required this.category,
    required this.content,
    required this.platform,
    required this.appVersion,
    required this.rewarded,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String category;
  final String content;
  final String platform;
  final String appVersion;
  final int rewarded;
  final DateTime createdAt;

  String get categoryLabel => switch (category) {
    'bug' => '问题',
    'suggestion' => '建议',
    _ => '其他',
  };

  factory UserFeedbackItem.fromMap(Map<String, dynamic> row) {
    return UserFeedbackItem(
      id: (row['id'] ?? '').toString(),
      email: (row['email'] ?? '').toString(),
      category: (row['category'] ?? 'other').toString(),
      content: (row['content'] ?? '').toString(),
      platform: (row['platform'] ?? '').toString(),
      appVersion: (row['app_version'] ?? '').toString(),
      rewarded: (row['rewarded'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse((row['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
    );
  }
}
