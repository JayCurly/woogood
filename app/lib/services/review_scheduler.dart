import 'package:fsrs/fsrs.dart' as fsrs;

/// 对 FSRS 库的薄封装。
///
/// 首版使用默认参数，不启用随机扰动，保证相同复习历史在 Android 和 Windows
/// 上得到相同的调度结果。
class ReviewScheduler {
  ReviewScheduler({
    double desiredRetention = 0.9,
    int maximumIntervalDays = 365,
  }) : _scheduler = fsrs.Scheduler(
         desiredRetention: desiredRetention,
         maximumInterval: maximumIntervalDays,
         enableFuzzing: false,
       );

  final fsrs.Scheduler _scheduler;

  fsrs.Card createCard(int cardId, {DateTime? due}) {
    return fsrs.Card(cardId: cardId, due: (due ?? DateTime.now()).toUtc());
  }

  fsrs.Card restoreCard({
    required int cardId,
    required int state,
    required int? step,
    required double? stability,
    required double? difficulty,
    required DateTime due,
    required DateTime? lastReview,
  }) {
    return fsrs.Card(
      cardId: cardId,
      state: fsrs.State.fromValue(state),
      step: step,
      stability: stability,
      difficulty: difficulty,
      due: due.toUtc(),
      lastReview: lastReview?.toUtc(),
    );
  }

  ({fsrs.Card card, fsrs.ReviewLog reviewLog}) review(
    fsrs.Card card,
    fsrs.Rating rating, {
    DateTime? reviewedAt,
    int? durationMs,
  }) {
    return _scheduler.reviewCard(
      card,
      rating,
      reviewDateTime: (reviewedAt ?? DateTime.now()).toUtc(),
      reviewDuration: durationMs,
    );
  }

  double retrievability(fsrs.Card card, {DateTime? at}) {
    return _scheduler.getCardRetrievability(card, currentDateTime: at?.toUtc());
  }
}
