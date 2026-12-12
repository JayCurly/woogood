import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:kaoyan_english_app/services/review_key_preferences.dart';
import 'package:kaoyan_english_app/ui/theme/app_theme.dart';
import 'package:kaoyan_english_app/ui/widgets/review_keys_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('快捷键默认是 1/2/3，改键后能保存和读取', () async {
    final defaults = await ReviewKeyPreferences.load();
    expect(defaults.again, LogicalKeyboardKey.digit1);
    expect(defaults.hard, LogicalKeyboardKey.digit2);
    expect(defaults.good, LogicalKeyboardKey.digit3);

    final custom = ReviewKeys(
      reveal: LogicalKeyboardKey.keyR,
      again: LogicalKeyboardKey.keyJ,
      hard: LogicalKeyboardKey.keyK,
      good: LogicalKeyboardKey.keyL,
      secondPress: SecondPressAction.hard,
    );
    await ReviewKeyPreferences.save(custom);

    final reloaded = await ReviewKeyPreferences.load();
    expect(reloaded.reveal, LogicalKeyboardKey.keyR);
    expect(reloaded.again, LogicalKeyboardKey.keyJ);
    expect(reloaded.hard, LogicalKeyboardKey.keyK);
    expect(reloaded.good, LogicalKeyboardKey.keyL);
    expect(reloaded.secondPress, SecondPressAction.hard);
  });

  test('存档里出现重复按键时回退默认值', () async {
    SharedPreferences.setMockInitialValues({
      'flutter.review_key_again': LogicalKeyboardKey.digit1.keyId.toString(),
      'flutter.review_key_hard': LogicalKeyboardKey.digit1.keyId.toString(),
      'flutter.review_key_good': LogicalKeyboardKey.digit3.keyId.toString(),
    });

    final keys = await ReviewKeyPreferences.load();
    expect(keys.again, LogicalKeyboardKey.digit1);
    expect(keys.hard, LogicalKeyboardKey.digit2);
    expect(keys.good, LogicalKeyboardKey.digit3);
  });

  testWidgets('在设置里按下按键即可改键', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final controller = AppController(
      repository: StudyRepository(
        database: database,
        dictionary: FakeDictionary(),
        clock: () => DateTime(2026, 12, 12, 20),
      ),
      database: database,
      reading: ReadingRepository(database: database),
      writing: WritingRepository(database: database),
      favorites: FavoritesRepository(database: database),
    );
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(AppPalette.wengu),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReviewKeysCard(controller: controller),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('设置「不认识」'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.pumpAndSettle();

    expect(controller.reviewKeys.again, LogicalKeyboardKey.keyJ);
    expect(find.textContaining('设置「不认识」'), findsNothing);

    await database.close();
  });
}
