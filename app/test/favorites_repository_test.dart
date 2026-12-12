import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/data/app_database.dart';
import 'package:kaoyan_english_app/data/favorites_repository.dart';
import 'package:kaoyan_english_app/data/study_repository.dart';

import 'test_doubles.dart';

void main() {
  late AppDatabase database;
  late FavoritesRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = FavoritesRepository(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  FavoriteDraft draft({String refId = 'w1'}) => FavoriteDraft(
    kind: FavoriteKind.word,
    refId: refId,
    title: 'abandon',
    subtitle: '/əˈbændən/',
    content: '放弃；抛弃',
    extra: const {'note': '常考'},
  );

  test('收藏后立即可读，再点一次变为取消', () async {
    expect(await repository.toggle(draft()), isTrue);
    final items = await repository.list();
    expect(items, hasLength(1));
    expect(items.single.title, 'abandon');
    expect(items.single.extra['note'], '常考');
    // id 由类型和来源编号决定，两台设备收藏同一内容会落到同一条记录。
    expect(items.single.id, 'word:w1');

    expect(await repository.toggle(draft()), isFalse);
    expect(await repository.list(), isEmpty);
  });

  test('取消后再次收藏复用同一条记录，不会产生重复', () async {
    await repository.toggle(draft());
    await repository.toggle(draft());
    await repository.toggle(draft());

    final items = await repository.list();
    expect(items, hasLength(1));

    final rows = await database.select(database.favorites).get();
    expect(rows, hasLength(1));
    expect(rows.single.isDeleted, 0);
  });

  test('不同来源的同一单词互不影响，按类型筛选正常', () async {
    await repository.toggle(draft());
    await repository.toggle(
      const FavoriteDraft(
        kind: FavoriteKind.phrase,
        refId: 'lesson#0',
        title: 'in the long run',
        subtitle: '从长远看',
      ),
    );

    expect(await repository.list(), hasLength(2));
    final phrases = await repository.list(kind: FavoriteKind.phrase);
    expect(phrases, hasLength(1));
    expect(phrases.single.title, 'in the long run');
  });

  test('单词收藏会从单词表补上音标', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final study = StudyRepository(
      database: database,
      dictionary: FakeDictionary(),
      clock: () => DateTime(2026, 12, 12, 20),
    );
    await study.addManualWord('abandon');

    final repository = FavoritesRepository(database: database);
    await repository.add(
      const FavoriteDraft(
        kind: FavoriteKind.word,
        refId: 'any',
        title: 'abandon',
        // 故意不带音标，模拟早期收藏。
      ),
    );

    // 收藏的 refId 指向真实单词时取该词音标。
    final word = (await database.select(database.words).get()).single;
    await repository.add(
      FavoriteDraft(kind: FavoriteKind.word, refId: word.id, title: 'abandon'),
    );

    final items = await repository.list(kind: FavoriteKind.word);
    final match = items.firstWhere((item) => item.refId == word.id);
    expect(match.subtitle, '/test/');

    await database.close();
  });

  test('笔记可修改，删除为软删除以便同步', () async {
    await repository.toggle(draft());
    final item = (await repository.list()).single;

    await repository.updateNote(item.id, '写作里也能用');
    expect((await repository.list()).single.note, '写作里也能用');

    await repository.remove(item.id);
    expect(await repository.list(), isEmpty);

    final row = await database.select(database.favorites).getSingle();
    expect(row.isDeleted, 1);
  });
}
