import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:kaoyan_english_app/services/nav_preferences.dart';
import 'package:kaoyan_english_app/ui/navigation/nav_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('导航顺序可调整、会持久化，并自动补齐缺失项', () async {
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

    expect(controller.navOrder, NavSection.defaultOrder);

    await controller.setNavOrder([
      NavSection.favorites,
      NavSection.today,
      // 故意重复且缺少其它项，normalize 应补齐为六项。
      NavSection.favorites,
    ]);

    expect(controller.navOrder, hasLength(NavSection.values.length));
    expect(controller.navOrder.first, NavSection.favorites);
    expect(controller.navOrder.toSet(), NavSection.values.toSet());

    final reloaded = await NavPreferences.load();
    expect(reloaded.first, NavSection.favorites);

    await controller.setNavOrder(NavSection.defaultOrder);
    expect(controller.navOrder, NavSection.defaultOrder);

    await database.close();
  });
}
