import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/app_controller.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/reading_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';
import 'package:kaoyan_english_app/data/writing_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_doubles.dart';

/// 从阅读/范文收藏的生词要真正进入复习队列，句子只进收藏。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('收藏生词会建卡片，短语也能进复习；句子只进收藏', () async {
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

    final word = await controller.collectWord('abandon', meaning: '放弃');
    expect(word, isNotNull);
    expect(word!.translation, '放弃');

    final phrase = await controller.collectWord(
      'in the long run',
      meaning: '从长远看',
    );
    expect(phrase, isNotNull);
    expect(phrase!.word, 'in the long run');

    await controller.collectSentence(
      text: 'Self-discipline is a skill that can be trained.',
      sourceTitle: '线上学习',
      refType: 'essay',
      refId: 'w1',
      start: 0,
      end: 40,
    );

    final favorites = controller.favorites;
    expect(favorites, hasLength(3));
    expect(
      favorites.where((item) => item.kind == FavoriteKind.word),
      hasLength(2),
    );
    final wordFavorite = favorites.firstWhere(
      (item) => item.kind == FavoriteKind.word && item.title == 'abandon',
    );
    expect(wordFavorite.subtitle, '/test/');
    expect(wordFavorite.extra.containsKey('sourceTitle'), isFalse);
    final sentence = favorites.firstWhere(
      (item) => item.kind == FavoriteKind.sentence,
    );
    expect(sentence.title, contains('Self-discipline'));

    await database.close();
  });
}
