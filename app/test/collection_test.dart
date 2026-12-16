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

Future<AppController> _controller(AppDatabase database) async {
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
    dictionary: FakeDictionary(),
  );
  await controller.initialize();
  return controller;
}

/// 收藏单词默认只进单词收藏夹；开启自动加入或手动批量操作才进复习队列。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('默认只收藏不进复习；开启自动加入后才建卡片', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final controller = await _controller(database);

    final first = await controller.collectWord('abandon', meaning: '放弃');
    expect(first, isNull);
    expect(await controller.isWordInLibrary('abandon'), isFalse);
    expect(controller.isWordFavorited('abandon'), isTrue);

    await controller.setAutoAddFavoriteWordToReview(true);
    final phrase = await controller.collectWord(
      'in the long run',
      meaning: '从长远看',
    );
    expect(phrase, isNotNull);
    expect(phrase!.word, 'in the long run');
    expect(await controller.isWordInLibrary('in the long run'), isTrue);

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

  test('收藏的单词可以手动批量加入复习队列', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final controller = await _controller(database);

    await controller.collectWord('abandon', meaning: '放弃');
    await controller.collectWord('benefit', meaning: '好处');
    expect(await controller.isWordInLibrary('abandon'), isFalse);
    expect(await controller.isWordInLibrary('benefit'), isFalse);

    final words = controller.favorites
        .where((item) => item.kind == FavoriteKind.word)
        .toList();
    final first = await controller.addFavoriteWordsToReview([words.first]);
    expect(first.added, 1);
    expect(first.already, 0);
    expect(await controller.isWordInLibrary(words.first.title), isTrue);

    final batch = await controller.addFavoriteWordsToReview(words);
    expect(batch.added, 1);
    expect(batch.already, 1);

    await database.close();
  });

  test('按词典标签导入单词到复习队列，已存在的跳过', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final controller = await _controller(database);

    final first = await controller.importWordsByTags(['ky'], limit: 10);
    expect(first.added, 1);
    expect(first.skipped, 0);
    expect(await controller.isWordInLibrary('abandon'), isTrue);

    final second = await controller.importWordsByTags(['ky'], limit: 10);
    expect(second.added, 0);
    expect(second.skipped, 1);

    await database.close();
  });

  test('查词收藏只进收藏夹，加入复习才进词库', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final controller = await _controller(database);
    final entry = await controller.lookupOffline('abandon');

    expect(entry, isNotNull);
    final favorited = await controller.toggleDictionaryWordFavorite(entry!);
    expect(favorited, isTrue);
    expect(controller.isWordFavorited('abandon'), isTrue);
    expect(await controller.isWordInLibrary('abandon'), isFalse);

    await controller.addDictionaryWordToReview(entry);
    expect(await controller.isWordInLibrary('abandon'), isTrue);

    final unfavorited = await controller.toggleDictionaryWordFavorite(entry);
    expect(unfavorited, isFalse);
    expect(controller.isWordFavorited('abandon'), isFalse);

    await database.close();
  });
}
