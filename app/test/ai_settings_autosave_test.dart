import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:kaoyan_english_app/services/ai_config.dart';
import 'package:kaoyan_english_app/ui/theme/app_theme.dart';
import 'package:kaoyan_english_app/ui/widgets/ai_settings_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

/// 连接信息必须自动保存；阅读/写作不再需要开关，配好就能生成。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('连接信息自动保存，配好即可生成', (tester) async {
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
            child: AiSettingsCard(controller: controller),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('保存 AI 设置'), findsNothing);
    expect(find.textContaining('还差'), findsOneWidget);

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(3));
    await tester.enterText(fields.at(0), 'https://api.example.com');
    await tester.enterText(fields.at(1), 'sk-test');
    await tester.enterText(fields.at(2), 'test-model');
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(controller.aiConfig?.isConfigured, isTrue);
    expect(controller.aiConfig?.isReadingUsable, isTrue);
    expect(controller.aiConfig?.isWritingUsable, isTrue);

    final reloaded = await AiConfig.load();
    expect(reloaded.baseUrl, 'https://api.example.com');
    expect(reloaded.apiKey, 'sk-test');
    expect(reloaded.model, 'test-model');

    await tester.tap(find.text('收藏生词时自动补全'));
    await tester.pumpAndSettle();
    expect((await AiConfig.load()).enrichEnabled, isTrue);

    await database.close();
  });
}
