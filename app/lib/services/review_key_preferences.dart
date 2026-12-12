import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 显示答案后再次按同一个键时的行为。
enum SecondPressAction {
  none('none', '不处理'),
  again('again', '不认识'),
  hard('hard', '模糊'),
  good('good', '认识');

  const SecondPressAction(this.id, this.label);

  final String id;
  final String label;

  static SecondPressAction byId(String? id) {
    for (final action in values) {
      if (action.id == id) return action;
    }
    return SecondPressAction.good;
  }
}

/// 复习页用到的四个按键，以及「再按一次」的行为。
class ReviewKeys {
  const ReviewKeys({
    required this.reveal,
    required this.again,
    required this.hard,
    required this.good,
    required this.secondPress,
  });

  final LogicalKeyboardKey reveal;
  final LogicalKeyboardKey again;
  final LogicalKeyboardKey hard;
  final LogicalKeyboardKey good;
  final SecondPressAction secondPress;

  static final defaults = ReviewKeys(
    reveal: LogicalKeyboardKey.space,
    again: LogicalKeyboardKey.digit1,
    hard: LogicalKeyboardKey.digit2,
    good: LogicalKeyboardKey.digit3,
    secondPress: SecondPressAction.good,
  );

  ReviewKeys copyWith({
    LogicalKeyboardKey? reveal,
    LogicalKeyboardKey? again,
    LogicalKeyboardKey? hard,
    LogicalKeyboardKey? good,
    SecondPressAction? secondPress,
  }) {
    return ReviewKeys(
      reveal: reveal ?? this.reveal,
      again: again ?? this.again,
      hard: hard ?? this.hard,
      good: good ?? this.good,
      secondPress: secondPress ?? this.secondPress,
    );
  }

  List<LogicalKeyboardKey> get all => [reveal, again, hard, good];

  String labelFor(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.space) return '空格';
    final label = key.keyLabel;
    if (label.isNotEmpty) return label;
    return key.debugName ?? '?';
  }
}

/// 快捷键按设备保存：电脑上改键不会影响手机。
class ReviewKeyPreferences {
  static const _revealKey = 'review_key_reveal';
  static const _againKey = 'review_key_again';
  static const _hardKey = 'review_key_hard';
  static const _goodKey = 'review_key_good';
  static const _secondPressKey = 'review_second_press';

  static Future<ReviewKeys> load() async {
    final prefs = await SharedPreferences.getInstance();
    final reveal = _decode(prefs.getString(_revealKey));
    final again = _decode(prefs.getString(_againKey));
    final hard = _decode(prefs.getString(_hardKey));
    final good = _decode(prefs.getString(_goodKey));

    final keys = [
      reveal ?? ReviewKeys.defaults.reveal,
      again ?? ReviewKeys.defaults.again,
      hard ?? ReviewKeys.defaults.hard,
      good ?? ReviewKeys.defaults.good,
    ];
    if (keys.toSet().length != keys.length) {
      return ReviewKeys.defaults;
    }
    return ReviewKeys(
      reveal: keys[0],
      again: keys[1],
      hard: keys[2],
      good: keys[3],
      secondPress: SecondPressAction.byId(prefs.getString(_secondPressKey)),
    );
  }

  static Future<void> save(ReviewKeys keys) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_revealKey, keys.reveal.keyId.toString());
    await prefs.setString(_againKey, keys.again.keyId.toString());
    await prefs.setString(_hardKey, keys.hard.keyId.toString());
    await prefs.setString(_goodKey, keys.good.keyId.toString());
    await prefs.setString(_secondPressKey, keys.secondPress.id);
  }

  static LogicalKeyboardKey? _decode(String? raw) {
    if (raw == null) return null;
    final id = int.tryParse(raw);
    if (id == null) return null;
    return LogicalKeyboardKey.findKeyByKeyId(id);
  }
}
