import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:kaoyan_english_app/ui/pages/writing_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

/// 只打开写作、不打开阅读时，写作页必须给出生成入口。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'flutter.ai_base_url': 'https://api.deepseek.com',
      'flutter.ai_api_key': 'sk-test',
      'flutter.ai_model': 'deepseek-chat',
      'flutter.ai_enabled': false,
      'flutter.ai_writing_enabled': true,
      'flutter.ai_daily_limit': 1,
    });
  });

  testWidgets('仅启用写作时，写作页可以生成', (tester) async {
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

    expect(controller.aiConfig?.isReadingUsable, isFalse);
    expect(controller.aiConfig?.isWritingUsable, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: WritingPage(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('生成今日写作素材'), findsOneWidget);
    expect(find.text('写作功能未启用'), findsNothing);

    await database.close();
  });
}
