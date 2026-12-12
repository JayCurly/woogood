import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'app_database.dart';

enum AnnotationStyle {
  highlight('highlight', '高亮'),
  underline('underline', '下划线');

  const AnnotationStyle(this.id, this.label);

  final String id;
  final String label;

  static AnnotationStyle byId(String id) {
    return values.firstWhere(
      (style) => style.id == id,
      orElse: () => AnnotationStyle.highlight,
    );
  }
}

class AnnotationItem {
  const AnnotationItem({
    required this.id,
    required this.refType,
    required this.refId,
    required this.start,
    required this.end,
    required this.text,
    required this.style,
  });

  final String id;
  final String refType;
  final String refId;
  final int start;
  final int end;
  final String text;
  final AnnotationStyle style;
}

/// 阅读原文与范文上的批注。采用软删除，删除动作随云同步传到另一台设备。
class AnnotationsRepository {
  AnnotationsRepository({required AppDatabase database, Uuid? uuid})
    : _db = database,
      _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<List<AnnotationItem>> list(String refType, String refId) async {
    final rows =
        await (_db.select(_db.annotations)..where(
              (table) =>
                  table.refType.equals(refType) &
                  table.refId.equals(refId) &
                  table.isDeleted.equals(0),
            ))
            .get();
    rows.sort((left, right) => left.startOffset.compareTo(right.startOffset));
    return [
      for (final row in rows)
        AnnotationItem(
          id: row.id,
          refType: row.refType,
          refId: row.refId,
          start: row.startOffset,
          end: row.endOffset,
          text: row.selectedText,
          style: AnnotationStyle.byId(row.style),
        ),
    ];
  }

  Future<void> add({
    required String refType,
    required String refId,
    required int start,
    required int end,
    required String text,
    required AnnotationStyle style,
  }) async {
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.annotations)
        .insert(
          AnnotationsCompanion.insert(
            id: _uuid.v4(),
            refType: refType,
            refId: refId,
            startOffset: start,
            endOffset: end,
            selectedText: text,
            style: style.id,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<void> remove(String id) async {
    await (_db.update(_db.annotations)..where((t) => t.id.equals(id))).write(
      AnnotationsCompanion(
        isDeleted: const Value(1),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  /// 删除与给定范围有重叠的批注。
  Future<void> removeOverlapping(
    String refType,
    String refId,
    int start,
    int end,
  ) async {
    await (_db.update(_db.annotations)..where(
          (t) =>
              t.refType.equals(refType) &
              t.refId.equals(refId) &
              t.isDeleted.equals(0) &
              t.startOffset.isSmallerThanValue(end) &
              t.endOffset.isBiggerThanValue(start),
        ))
        .write(
          AnnotationsCompanion(
            isDeleted: const Value(1),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
  }
}
