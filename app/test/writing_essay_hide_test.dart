import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:kaoyan_english_app/ui/pages/writing_page.dart';
import 'package:kaoyan_english_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

/// 范文默认被毛玻璃遮住，点眼睛或「显示范文」后才展开。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('范文默认隐藏，点击显示后移除遮罩', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final writing = WritingRepository(database: database);
    await writing.save(
      topic: '线上学习',
      promptCn: '说明线上学习对自律的影响。',
      essay:
          'Online learning has changed university life. '
          'Students need a clear plan to keep up with lectures.',
      phrases: const [
        WritingPhrase(english: 'keep up with', chinese: '跟上', note: '适用于第一段'),
        WritingPhrase(
          english: 'in the long run',
          chinese: '从长远看',
          note: '适用于结尾',
        ),
        WritingPhrase(
          english: 'play a role in',
          chinese: '起作用',
          note: '适用于原因段',
        ),
      ],
      tips: const ['注意结构'],
      generatedBy: 'test',
    );

    final controller = AppController(
      repository: StudyRepository(
        database: database,
        dictionary: FakeDictionary(),
        clock: () => DateTime(2026, 12, 12, 20),
      ),
      database: database,
      reading: ReadingRepository(database: database),
      writing: writing,
      favorites: FavoritesRepository(database: database),
    );
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(AppPalette.wengu),
        home: Scaffold(body: WritingPage(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('显示范文'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    await tester.tap(find.byTooltip('显示范文'));
    await tester.pumpAndSettle();

    expect(find.text('显示范文'), findsNothing);
    expect(find.byTooltip('隐藏范文'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await database.close();
  });
}
