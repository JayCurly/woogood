import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../core/word_text.dart';

class DictionaryEntry {
  const DictionaryEntry({
    required this.word,
    required this.phonetic,
    required this.translation,
    required this.definition,
    required this.tags,
    required this.collins,
    required this.oxford,
    required this.bnc,
    required this.frq,
    required this.exchange,
  });

  final String word;
  final String phonetic;
  final String translation;
  final String definition;
  final String tags;
  final int collins;
  final int oxford;
  final int bnc;
  final int frq;
  final String exchange;
}

abstract interface class DictionaryLookup {
  Future<DictionaryEntry?> lookup(String word);
}

/// 支持离线查词（精确 + 前缀）的词典接口。
abstract interface class DictionarySearch {
  Future<List<DictionaryEntry>> search(String query, {int limit = 30});
}

/// 按考试标签查询词库（用于批量导入复习队列）。
abstract interface class DictionaryTagSearch {
  Future<int> countByTags(List<String> tags);
  Future<List<DictionaryEntry>> listByTags(
    List<String> tags, {
    int limit = 200,
    int offset = 0,
  });
}

/// 随 App 分发的 ECDICT 精简离线词库。
///
/// 首次启动时把资源文件复制到应用数据目录，之后以只读方式打开。
class AssetDictionaryRepository
    implements DictionaryLookup, DictionarySearch, DictionaryTagSearch {
  AssetDictionaryRepository({
    this.assetPath = 'assets/dictionary/ecdict_core.sqlite',
    this.versionAssetPath = 'assets/dictionary/version.txt',
  });

  static const String _directoryName = 'dictionary';

  final String assetPath;
  final String versionAssetPath;

  Database? _database;

  Future<void> initialize() async {
    final version = (await rootBundle.loadString(versionAssetPath)).trim();
    final supportDirectory = await getApplicationSupportDirectory();
    final directory = Directory(
      path.join(supportDirectory.path, _directoryName),
    );
    await directory.create(recursive: true);

    final target = File(
      path.join(directory.path, 'ecdict_core_$version.sqlite'),
    );
    if (!await target.exists()) {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final temporary = File('${target.path}.tmp');
      await temporary.writeAsBytes(bytes, flush: true);
      await temporary.rename(target.path);
    }

    await _deleteOldVersions(directory, target);
    _database = sqlite3.open(target.path, mode: OpenMode.readOnly);
  }

  Future<void> _deleteOldVersions(Directory directory, File current) async {
    await for (final entity in directory.list()) {
      if (entity is! File) continue;
      final name = path.basename(entity.path);
      if (name.startsWith('ecdict_core_') &&
          name.endsWith('.sqlite') &&
          entity.path != current.path) {
        await entity.delete();
      }
    }
  }

  @override
  Future<DictionaryEntry?> lookup(String word) async {
    final database = _database;
    if (database == null) {
      throw StateError('词库尚未初始化');
    }

    final normalized = normalizeWord(word);
    if (normalized.isEmpty) return null;

    final rows = database.select(
      '''
      SELECT word, phonetic, translation, definition, tags,
             collins, oxford, bnc, frq, exchange
      FROM dictionary_entries
      WHERE normalized_word = ?
      LIMIT 1
      ''',
      [normalized],
    );
    if (rows.isEmpty) return null;
    return _entryFromRow(rows.first);
  }

  @override
  Future<List<DictionaryEntry>> search(String query, {int limit = 30}) async {
    final database = _database;
    if (database == null) {
      throw StateError('词库尚未初始化');
    }
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final safeLimit = limit.clamp(1, 100);
    final hasChinese = RegExp(r'[\u4e00-\u9fff]').hasMatch(trimmed);
    if (hasChinese) {
      final tokens = trimmed
          .split(RegExp(r'\s+'))
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList();
      if (tokens.isEmpty) return const [];
      final where = List.filled(tokens.length, 'translation LIKE ?').join(' AND ');
      final rows = database.select(
        '''
        SELECT word, phonetic, translation, definition, tags,
               collins, oxford, bnc, frq, exchange
        FROM dictionary_entries
        WHERE $where
        ORDER BY (collins * 10 + oxford * 10) DESC,
                 CASE WHEN bnc > 0 THEN bnc ELSE 999999 END ASC,
                 CASE WHEN frq > 0 THEN frq ELSE 999999 END ASC,
                 length(word), word
        LIMIT ?
        ''',
        [
          for (final token in tokens) '%$token%',
          safeLimit,
        ],
      );
      return [for (final row in rows) _entryFromRow(row)];
    }

    final normalized = normalizeWord(trimmed);
    if (normalized.isEmpty) return const [];
    final rows = database.select(
      '''
      SELECT word, phonetic, translation, definition, tags,
             collins, oxford, bnc, frq, exchange
      FROM dictionary_entries
      WHERE normalized_word = ? OR normalized_word LIKE ?
      ORDER BY CASE WHEN normalized_word = ? THEN 0 ELSE 1 END,
               length(word), collins DESC, oxford DESC, bnc ASC, frq ASC
      LIMIT ?
      ''',
      [normalized, '$normalized%', normalized, safeLimit],
    );
    return [for (final row in rows) _entryFromRow(row)];
  }

  List<String> _cleanTags(List<String> tags) {
    return {
      for (final tag in tags)
        if (RegExp(r'^[a-z0-9]+$').hasMatch(tag.trim().toLowerCase()))
          tag.trim().toLowerCase(),
    }.toList();
  }

  String _tagWhere(List<String> tags, List<Object?> params) {
    final where = List.filled(
      tags.length,
      "(' ' || tags || ' ') LIKE ?",
    ).join(' OR ');
    for (final tag in tags) {
      params.add('% $tag %');
    }
    return where;
  }

  @override
  Future<int> countByTags(List<String> tags) async {
    final database = _database;
    if (database == null) throw StateError('词库尚未初始化');
    final clean = _cleanTags(tags);
    if (clean.isEmpty) return 0;
    final params = <Object?>[];
    final where = _tagWhere(clean, params);
    final rows = database.select(
      'SELECT count(*) AS c FROM dictionary_entries WHERE $where',
      params,
    );
    final value = rows.isEmpty ? null : rows.first['c'];
    return value is num ? value.toInt() : 0;
  }

  @override
  Future<List<DictionaryEntry>> listByTags(
    List<String> tags, {
    int limit = 200,
    int offset = 0,
  }) async {
    final database = _database;
    if (database == null) throw StateError('词库尚未初始化');
    final clean = _cleanTags(tags);
    if (clean.isEmpty) return const [];
    final params = <Object?>[];
    final where = _tagWhere(clean, params);
    params
      ..add(limit.clamp(1, 500))
      ..add(offset < 0 ? 0 : offset);
    final rows = database.select(
      '''
      SELECT word, phonetic, translation, definition, tags,
             collins, oxford, bnc, frq, exchange
      FROM dictionary_entries
      WHERE $where
      ORDER BY CASE WHEN frq > 0 THEN frq ELSE 999999 END ASC,
               CASE WHEN bnc > 0 THEN bnc ELSE 999999 END ASC,
               collins DESC, oxford DESC, length(word), word
      LIMIT ? OFFSET ?
      ''',
      params,
    );
    return [for (final row in rows) _entryFromRow(row)];
  }

  DictionaryEntry _entryFromRow(Row row) {
    return DictionaryEntry(
      word: row['word'] as String,
      phonetic: row['phonetic'] as String,
      translation: row['translation'] as String,
      definition: row['definition'] as String,
      tags: row['tags'] as String,
      collins: row['collins'] as int,
      oxford: row['oxford'] as int,
      bnc: row['bnc'] as int,
      frq: row['frq'] as int,
      exchange: row['exchange'] as String,
    );
  }

  Future<void> close() async {
    _database?.close();
    _database = null;
  }
}
