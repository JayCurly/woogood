import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/data/annotations_repository.dart';
import 'package:kaoyan_english_app/data/app_database.dart';

void main() {
  late AppDatabase database;
  late AnnotationsRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = AnnotationsRepository(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  test('批注可新增、读取和按范围清除', () async {
    await repository.add(
      refType: 'article',
      refId: 'a1',
      start: 10,
      end: 20,
      text: 'highlight me',
      style: AnnotationStyle.highlight,
    );
    await repository.add(
      refType: 'article',
      refId: 'a1',
      start: 30,
      end: 40,
      text: 'underline me',
      style: AnnotationStyle.underline,
    );

    final items = await repository.list('article', 'a1');
    expect(items, hasLength(2));
    expect(items.first.style, AnnotationStyle.highlight);
    expect(items.last.style, AnnotationStyle.underline);

    await repository.removeOverlapping('article', 'a1', 0, 25);
    final left = await repository.list('article', 'a1');
    expect(left, hasLength(1));
    expect(left.single.start, 30);

    await repository.removeOverlapping('article', 'a1', 25, 45);
    expect(await repository.list('article', 'a1'), isEmpty);
  });
}
