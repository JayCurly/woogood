// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WordsTable extends Words with TableInfo<$WordsTable, Word> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedWordMeta = const VerificationMeta(
    'normalizedWord',
  );
  @override
  late final GeneratedColumn<String> normalizedWord = GeneratedColumn<String>(
    'normalized_word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _externalWordIdMeta = const VerificationMeta(
    'externalWordId',
  );
  @override
  late final GeneratedColumn<String> externalWordId = GeneratedColumn<String>(
    'external_word_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneticMeta = const VerificationMeta(
    'phonetic',
  );
  @override
  late final GeneratedColumn<String> phonetic = GeneratedColumn<String>(
    'phonetic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _phoneticUkMeta = const VerificationMeta(
    'phoneticUk',
  );
  @override
  late final GeneratedColumn<String> phoneticUk = GeneratedColumn<String>(
    'phonetic_uk',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _phoneticUsMeta = const VerificationMeta(
    'phoneticUs',
  );
  @override
  late final GeneratedColumn<String> phoneticUs = GeneratedColumn<String>(
    'phonetic_us',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audioUkUrlMeta = const VerificationMeta(
    'audioUkUrl',
  );
  @override
  late final GeneratedColumn<String> audioUkUrl = GeneratedColumn<String>(
    'audio_uk_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audioUsUrlMeta = const VerificationMeta(
    'audioUsUrl',
  );
  @override
  late final GeneratedColumn<String> audioUsUrl = GeneratedColumn<String>(
    'audio_us_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _translationMeta = const VerificationMeta(
    'translation',
  );
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _definitionMeta = const VerificationMeta(
    'definition',
  );
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
    'definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _shanbayUnknownTotalMeta =
      const VerificationMeta('shanbayUnknownTotal');
  @override
  late final GeneratedColumn<int> shanbayUnknownTotal = GeneratedColumn<int>(
    'shanbay_unknown_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _shanbayReportedCumulativeMeta =
      const VerificationMeta('shanbayReportedCumulative');
  @override
  late final GeneratedColumn<int> shanbayReportedCumulative =
      GeneratedColumn<int>(
        'shanbay_reported_cumulative',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _appWrongCountMeta = const VerificationMeta(
    'appWrongCount',
  );
  @override
  late final GeneratedColumn<int> appWrongCount = GeneratedColumn<int>(
    'app_wrong_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appReviewCountMeta = const VerificationMeta(
    'appReviewCount',
  );
  @override
  late final GeneratedColumn<int> appReviewCount = GeneratedColumn<int>(
    'app_review_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastWrongAtMeta = const VerificationMeta(
    'lastWrongAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastWrongAt = GeneratedColumn<DateTime>(
    'last_wrong_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    normalizedWord,
    word,
    cardId,
    source,
    externalWordId,
    phonetic,
    phoneticUk,
    phoneticUs,
    audioUkUrl,
    audioUsUrl,
    translation,
    definition,
    tags,
    note,
    shanbayUnknownTotal,
    shanbayReportedCumulative,
    appWrongCount,
    appReviewCount,
    lastWrongAt,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words';
  @override
  VerificationContext validateIntegrity(
    Insertable<Word> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('normalized_word')) {
      context.handle(
        _normalizedWordMeta,
        normalizedWord.isAcceptableOrUnknown(
          data['normalized_word']!,
          _normalizedWordMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedWordMeta);
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('external_word_id')) {
      context.handle(
        _externalWordIdMeta,
        externalWordId.isAcceptableOrUnknown(
          data['external_word_id']!,
          _externalWordIdMeta,
        ),
      );
    }
    if (data.containsKey('phonetic')) {
      context.handle(
        _phoneticMeta,
        phonetic.isAcceptableOrUnknown(data['phonetic']!, _phoneticMeta),
      );
    }
    if (data.containsKey('phonetic_uk')) {
      context.handle(
        _phoneticUkMeta,
        phoneticUk.isAcceptableOrUnknown(data['phonetic_uk']!, _phoneticUkMeta),
      );
    }
    if (data.containsKey('phonetic_us')) {
      context.handle(
        _phoneticUsMeta,
        phoneticUs.isAcceptableOrUnknown(data['phonetic_us']!, _phoneticUsMeta),
      );
    }
    if (data.containsKey('audio_uk_url')) {
      context.handle(
        _audioUkUrlMeta,
        audioUkUrl.isAcceptableOrUnknown(
          data['audio_uk_url']!,
          _audioUkUrlMeta,
        ),
      );
    }
    if (data.containsKey('audio_us_url')) {
      context.handle(
        _audioUsUrlMeta,
        audioUsUrl.isAcceptableOrUnknown(
          data['audio_us_url']!,
          _audioUsUrlMeta,
        ),
      );
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
      );
    }
    if (data.containsKey('definition')) {
      context.handle(
        _definitionMeta,
        definition.isAcceptableOrUnknown(data['definition']!, _definitionMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('shanbay_unknown_total')) {
      context.handle(
        _shanbayUnknownTotalMeta,
        shanbayUnknownTotal.isAcceptableOrUnknown(
          data['shanbay_unknown_total']!,
          _shanbayUnknownTotalMeta,
        ),
      );
    }
    if (data.containsKey('shanbay_reported_cumulative')) {
      context.handle(
        _shanbayReportedCumulativeMeta,
        shanbayReportedCumulative.isAcceptableOrUnknown(
          data['shanbay_reported_cumulative']!,
          _shanbayReportedCumulativeMeta,
        ),
      );
    }
    if (data.containsKey('app_wrong_count')) {
      context.handle(
        _appWrongCountMeta,
        appWrongCount.isAcceptableOrUnknown(
          data['app_wrong_count']!,
          _appWrongCountMeta,
        ),
      );
    }
    if (data.containsKey('app_review_count')) {
      context.handle(
        _appReviewCountMeta,
        appReviewCount.isAcceptableOrUnknown(
          data['app_review_count']!,
          _appReviewCountMeta,
        ),
      );
    }
    if (data.containsKey('last_wrong_at')) {
      context.handle(
        _lastWrongAtMeta,
        lastWrongAt.isAcceptableOrUnknown(
          data['last_wrong_at']!,
          _lastWrongAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Word map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Word(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      normalizedWord: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_word'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      externalWordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_word_id'],
      ),
      phonetic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic'],
      )!,
      phoneticUk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic_uk'],
      )!,
      phoneticUs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic_us'],
      )!,
      audioUkUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_uk_url'],
      )!,
      audioUsUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_us_url'],
      )!,
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      )!,
      definition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition'],
      )!,
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      shanbayUnknownTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shanbay_unknown_total'],
      )!,
      shanbayReportedCumulative: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shanbay_reported_cumulative'],
      ),
      appWrongCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}app_wrong_count'],
      )!,
      appReviewCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}app_review_count'],
      )!,
      lastWrongAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_wrong_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $WordsTable createAlias(String alias) {
    return $WordsTable(attachedDatabase, alias);
  }
}

class Word extends DataClass implements Insertable<Word> {
  final String id;
  final String normalizedWord;
  final String word;
  final int cardId;
  final String source;
  final String? externalWordId;
  final String phonetic;
  final String phoneticUk;
  final String phoneticUs;
  final String audioUkUrl;
  final String audioUsUrl;
  final String translation;
  final String definition;
  final String tags;
  final String note;

  /// 扇贝每日“不认识”次数的自建累计值。
  final int shanbayUnknownTotal;

  /// 扇贝返回的累计次数；累计不足 3 次时接口不返回，因此允许为空。
  final int? shanbayReportedCumulative;

  /// 本 App 内的错误次数（选择“忘记”记一次）。
  final int appWrongCount;

  /// 本 App 内的有效复习次数。
  final int appReviewCount;
  final DateTime? lastWrongAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 软删除时间：删除的错词保留在本地和云端，30 天内可以在回收站恢复。
  final DateTime? deletedAt;
  const Word({
    required this.id,
    required this.normalizedWord,
    required this.word,
    required this.cardId,
    required this.source,
    this.externalWordId,
    required this.phonetic,
    required this.phoneticUk,
    required this.phoneticUs,
    required this.audioUkUrl,
    required this.audioUsUrl,
    required this.translation,
    required this.definition,
    required this.tags,
    required this.note,
    required this.shanbayUnknownTotal,
    this.shanbayReportedCumulative,
    required this.appWrongCount,
    required this.appReviewCount,
    this.lastWrongAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['normalized_word'] = Variable<String>(normalizedWord);
    map['word'] = Variable<String>(word);
    map['card_id'] = Variable<int>(cardId);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || externalWordId != null) {
      map['external_word_id'] = Variable<String>(externalWordId);
    }
    map['phonetic'] = Variable<String>(phonetic);
    map['phonetic_uk'] = Variable<String>(phoneticUk);
    map['phonetic_us'] = Variable<String>(phoneticUs);
    map['audio_uk_url'] = Variable<String>(audioUkUrl);
    map['audio_us_url'] = Variable<String>(audioUsUrl);
    map['translation'] = Variable<String>(translation);
    map['definition'] = Variable<String>(definition);
    map['tags'] = Variable<String>(tags);
    map['note'] = Variable<String>(note);
    map['shanbay_unknown_total'] = Variable<int>(shanbayUnknownTotal);
    if (!nullToAbsent || shanbayReportedCumulative != null) {
      map['shanbay_reported_cumulative'] = Variable<int>(
        shanbayReportedCumulative,
      );
    }
    map['app_wrong_count'] = Variable<int>(appWrongCount);
    map['app_review_count'] = Variable<int>(appReviewCount);
    if (!nullToAbsent || lastWrongAt != null) {
      map['last_wrong_at'] = Variable<DateTime>(lastWrongAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      id: Value(id),
      normalizedWord: Value(normalizedWord),
      word: Value(word),
      cardId: Value(cardId),
      source: Value(source),
      externalWordId: externalWordId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalWordId),
      phonetic: Value(phonetic),
      phoneticUk: Value(phoneticUk),
      phoneticUs: Value(phoneticUs),
      audioUkUrl: Value(audioUkUrl),
      audioUsUrl: Value(audioUsUrl),
      translation: Value(translation),
      definition: Value(definition),
      tags: Value(tags),
      note: Value(note),
      shanbayUnknownTotal: Value(shanbayUnknownTotal),
      shanbayReportedCumulative:
          shanbayReportedCumulative == null && nullToAbsent
          ? const Value.absent()
          : Value(shanbayReportedCumulative),
      appWrongCount: Value(appWrongCount),
      appReviewCount: Value(appReviewCount),
      lastWrongAt: lastWrongAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastWrongAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Word.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Word(
      id: serializer.fromJson<String>(json['id']),
      normalizedWord: serializer.fromJson<String>(json['normalizedWord']),
      word: serializer.fromJson<String>(json['word']),
      cardId: serializer.fromJson<int>(json['cardId']),
      source: serializer.fromJson<String>(json['source']),
      externalWordId: serializer.fromJson<String?>(json['externalWordId']),
      phonetic: serializer.fromJson<String>(json['phonetic']),
      phoneticUk: serializer.fromJson<String>(json['phoneticUk']),
      phoneticUs: serializer.fromJson<String>(json['phoneticUs']),
      audioUkUrl: serializer.fromJson<String>(json['audioUkUrl']),
      audioUsUrl: serializer.fromJson<String>(json['audioUsUrl']),
      translation: serializer.fromJson<String>(json['translation']),
      definition: serializer.fromJson<String>(json['definition']),
      tags: serializer.fromJson<String>(json['tags']),
      note: serializer.fromJson<String>(json['note']),
      shanbayUnknownTotal: serializer.fromJson<int>(
        json['shanbayUnknownTotal'],
      ),
      shanbayReportedCumulative: serializer.fromJson<int?>(
        json['shanbayReportedCumulative'],
      ),
      appWrongCount: serializer.fromJson<int>(json['appWrongCount']),
      appReviewCount: serializer.fromJson<int>(json['appReviewCount']),
      lastWrongAt: serializer.fromJson<DateTime?>(json['lastWrongAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'normalizedWord': serializer.toJson<String>(normalizedWord),
      'word': serializer.toJson<String>(word),
      'cardId': serializer.toJson<int>(cardId),
      'source': serializer.toJson<String>(source),
      'externalWordId': serializer.toJson<String?>(externalWordId),
      'phonetic': serializer.toJson<String>(phonetic),
      'phoneticUk': serializer.toJson<String>(phoneticUk),
      'phoneticUs': serializer.toJson<String>(phoneticUs),
      'audioUkUrl': serializer.toJson<String>(audioUkUrl),
      'audioUsUrl': serializer.toJson<String>(audioUsUrl),
      'translation': serializer.toJson<String>(translation),
      'definition': serializer.toJson<String>(definition),
      'tags': serializer.toJson<String>(tags),
      'note': serializer.toJson<String>(note),
      'shanbayUnknownTotal': serializer.toJson<int>(shanbayUnknownTotal),
      'shanbayReportedCumulative': serializer.toJson<int?>(
        shanbayReportedCumulative,
      ),
      'appWrongCount': serializer.toJson<int>(appWrongCount),
      'appReviewCount': serializer.toJson<int>(appReviewCount),
      'lastWrongAt': serializer.toJson<DateTime?>(lastWrongAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Word copyWith({
    String? id,
    String? normalizedWord,
    String? word,
    int? cardId,
    String? source,
    Value<String?> externalWordId = const Value.absent(),
    String? phonetic,
    String? phoneticUk,
    String? phoneticUs,
    String? audioUkUrl,
    String? audioUsUrl,
    String? translation,
    String? definition,
    String? tags,
    String? note,
    int? shanbayUnknownTotal,
    Value<int?> shanbayReportedCumulative = const Value.absent(),
    int? appWrongCount,
    int? appReviewCount,
    Value<DateTime?> lastWrongAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Word(
    id: id ?? this.id,
    normalizedWord: normalizedWord ?? this.normalizedWord,
    word: word ?? this.word,
    cardId: cardId ?? this.cardId,
    source: source ?? this.source,
    externalWordId: externalWordId.present
        ? externalWordId.value
        : this.externalWordId,
    phonetic: phonetic ?? this.phonetic,
    phoneticUk: phoneticUk ?? this.phoneticUk,
    phoneticUs: phoneticUs ?? this.phoneticUs,
    audioUkUrl: audioUkUrl ?? this.audioUkUrl,
    audioUsUrl: audioUsUrl ?? this.audioUsUrl,
    translation: translation ?? this.translation,
    definition: definition ?? this.definition,
    tags: tags ?? this.tags,
    note: note ?? this.note,
    shanbayUnknownTotal: shanbayUnknownTotal ?? this.shanbayUnknownTotal,
    shanbayReportedCumulative: shanbayReportedCumulative.present
        ? shanbayReportedCumulative.value
        : this.shanbayReportedCumulative,
    appWrongCount: appWrongCount ?? this.appWrongCount,
    appReviewCount: appReviewCount ?? this.appReviewCount,
    lastWrongAt: lastWrongAt.present ? lastWrongAt.value : this.lastWrongAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Word copyWithCompanion(WordsCompanion data) {
    return Word(
      id: data.id.present ? data.id.value : this.id,
      normalizedWord: data.normalizedWord.present
          ? data.normalizedWord.value
          : this.normalizedWord,
      word: data.word.present ? data.word.value : this.word,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      source: data.source.present ? data.source.value : this.source,
      externalWordId: data.externalWordId.present
          ? data.externalWordId.value
          : this.externalWordId,
      phonetic: data.phonetic.present ? data.phonetic.value : this.phonetic,
      phoneticUk: data.phoneticUk.present
          ? data.phoneticUk.value
          : this.phoneticUk,
      phoneticUs: data.phoneticUs.present
          ? data.phoneticUs.value
          : this.phoneticUs,
      audioUkUrl: data.audioUkUrl.present
          ? data.audioUkUrl.value
          : this.audioUkUrl,
      audioUsUrl: data.audioUsUrl.present
          ? data.audioUsUrl.value
          : this.audioUsUrl,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      definition: data.definition.present
          ? data.definition.value
          : this.definition,
      tags: data.tags.present ? data.tags.value : this.tags,
      note: data.note.present ? data.note.value : this.note,
      shanbayUnknownTotal: data.shanbayUnknownTotal.present
          ? data.shanbayUnknownTotal.value
          : this.shanbayUnknownTotal,
      shanbayReportedCumulative: data.shanbayReportedCumulative.present
          ? data.shanbayReportedCumulative.value
          : this.shanbayReportedCumulative,
      appWrongCount: data.appWrongCount.present
          ? data.appWrongCount.value
          : this.appWrongCount,
      appReviewCount: data.appReviewCount.present
          ? data.appReviewCount.value
          : this.appReviewCount,
      lastWrongAt: data.lastWrongAt.present
          ? data.lastWrongAt.value
          : this.lastWrongAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Word(')
          ..write('id: $id, ')
          ..write('normalizedWord: $normalizedWord, ')
          ..write('word: $word, ')
          ..write('cardId: $cardId, ')
          ..write('source: $source, ')
          ..write('externalWordId: $externalWordId, ')
          ..write('phonetic: $phonetic, ')
          ..write('phoneticUk: $phoneticUk, ')
          ..write('phoneticUs: $phoneticUs, ')
          ..write('audioUkUrl: $audioUkUrl, ')
          ..write('audioUsUrl: $audioUsUrl, ')
          ..write('translation: $translation, ')
          ..write('definition: $definition, ')
          ..write('tags: $tags, ')
          ..write('note: $note, ')
          ..write('shanbayUnknownTotal: $shanbayUnknownTotal, ')
          ..write('shanbayReportedCumulative: $shanbayReportedCumulative, ')
          ..write('appWrongCount: $appWrongCount, ')
          ..write('appReviewCount: $appReviewCount, ')
          ..write('lastWrongAt: $lastWrongAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    normalizedWord,
    word,
    cardId,
    source,
    externalWordId,
    phonetic,
    phoneticUk,
    phoneticUs,
    audioUkUrl,
    audioUsUrl,
    translation,
    definition,
    tags,
    note,
    shanbayUnknownTotal,
    shanbayReportedCumulative,
    appWrongCount,
    appReviewCount,
    lastWrongAt,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Word &&
          other.id == this.id &&
          other.normalizedWord == this.normalizedWord &&
          other.word == this.word &&
          other.cardId == this.cardId &&
          other.source == this.source &&
          other.externalWordId == this.externalWordId &&
          other.phonetic == this.phonetic &&
          other.phoneticUk == this.phoneticUk &&
          other.phoneticUs == this.phoneticUs &&
          other.audioUkUrl == this.audioUkUrl &&
          other.audioUsUrl == this.audioUsUrl &&
          other.translation == this.translation &&
          other.definition == this.definition &&
          other.tags == this.tags &&
          other.note == this.note &&
          other.shanbayUnknownTotal == this.shanbayUnknownTotal &&
          other.shanbayReportedCumulative == this.shanbayReportedCumulative &&
          other.appWrongCount == this.appWrongCount &&
          other.appReviewCount == this.appReviewCount &&
          other.lastWrongAt == this.lastWrongAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class WordsCompanion extends UpdateCompanion<Word> {
  final Value<String> id;
  final Value<String> normalizedWord;
  final Value<String> word;
  final Value<int> cardId;
  final Value<String> source;
  final Value<String?> externalWordId;
  final Value<String> phonetic;
  final Value<String> phoneticUk;
  final Value<String> phoneticUs;
  final Value<String> audioUkUrl;
  final Value<String> audioUsUrl;
  final Value<String> translation;
  final Value<String> definition;
  final Value<String> tags;
  final Value<String> note;
  final Value<int> shanbayUnknownTotal;
  final Value<int?> shanbayReportedCumulative;
  final Value<int> appWrongCount;
  final Value<int> appReviewCount;
  final Value<DateTime?> lastWrongAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.normalizedWord = const Value.absent(),
    this.word = const Value.absent(),
    this.cardId = const Value.absent(),
    this.source = const Value.absent(),
    this.externalWordId = const Value.absent(),
    this.phonetic = const Value.absent(),
    this.phoneticUk = const Value.absent(),
    this.phoneticUs = const Value.absent(),
    this.audioUkUrl = const Value.absent(),
    this.audioUsUrl = const Value.absent(),
    this.translation = const Value.absent(),
    this.definition = const Value.absent(),
    this.tags = const Value.absent(),
    this.note = const Value.absent(),
    this.shanbayUnknownTotal = const Value.absent(),
    this.shanbayReportedCumulative = const Value.absent(),
    this.appWrongCount = const Value.absent(),
    this.appReviewCount = const Value.absent(),
    this.lastWrongAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordsCompanion.insert({
    required String id,
    required String normalizedWord,
    required String word,
    required int cardId,
    this.source = const Value.absent(),
    this.externalWordId = const Value.absent(),
    this.phonetic = const Value.absent(),
    this.phoneticUk = const Value.absent(),
    this.phoneticUs = const Value.absent(),
    this.audioUkUrl = const Value.absent(),
    this.audioUsUrl = const Value.absent(),
    this.translation = const Value.absent(),
    this.definition = const Value.absent(),
    this.tags = const Value.absent(),
    this.note = const Value.absent(),
    this.shanbayUnknownTotal = const Value.absent(),
    this.shanbayReportedCumulative = const Value.absent(),
    this.appWrongCount = const Value.absent(),
    this.appReviewCount = const Value.absent(),
    this.lastWrongAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       normalizedWord = Value(normalizedWord),
       word = Value(word),
       cardId = Value(cardId);
  static Insertable<Word> custom({
    Expression<String>? id,
    Expression<String>? normalizedWord,
    Expression<String>? word,
    Expression<int>? cardId,
    Expression<String>? source,
    Expression<String>? externalWordId,
    Expression<String>? phonetic,
    Expression<String>? phoneticUk,
    Expression<String>? phoneticUs,
    Expression<String>? audioUkUrl,
    Expression<String>? audioUsUrl,
    Expression<String>? translation,
    Expression<String>? definition,
    Expression<String>? tags,
    Expression<String>? note,
    Expression<int>? shanbayUnknownTotal,
    Expression<int>? shanbayReportedCumulative,
    Expression<int>? appWrongCount,
    Expression<int>? appReviewCount,
    Expression<DateTime>? lastWrongAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (normalizedWord != null) 'normalized_word': normalizedWord,
      if (word != null) 'word': word,
      if (cardId != null) 'card_id': cardId,
      if (source != null) 'source': source,
      if (externalWordId != null) 'external_word_id': externalWordId,
      if (phonetic != null) 'phonetic': phonetic,
      if (phoneticUk != null) 'phonetic_uk': phoneticUk,
      if (phoneticUs != null) 'phonetic_us': phoneticUs,
      if (audioUkUrl != null) 'audio_uk_url': audioUkUrl,
      if (audioUsUrl != null) 'audio_us_url': audioUsUrl,
      if (translation != null) 'translation': translation,
      if (definition != null) 'definition': definition,
      if (tags != null) 'tags': tags,
      if (note != null) 'note': note,
      if (shanbayUnknownTotal != null)
        'shanbay_unknown_total': shanbayUnknownTotal,
      if (shanbayReportedCumulative != null)
        'shanbay_reported_cumulative': shanbayReportedCumulative,
      if (appWrongCount != null) 'app_wrong_count': appWrongCount,
      if (appReviewCount != null) 'app_review_count': appReviewCount,
      if (lastWrongAt != null) 'last_wrong_at': lastWrongAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordsCompanion copyWith({
    Value<String>? id,
    Value<String>? normalizedWord,
    Value<String>? word,
    Value<int>? cardId,
    Value<String>? source,
    Value<String?>? externalWordId,
    Value<String>? phonetic,
    Value<String>? phoneticUk,
    Value<String>? phoneticUs,
    Value<String>? audioUkUrl,
    Value<String>? audioUsUrl,
    Value<String>? translation,
    Value<String>? definition,
    Value<String>? tags,
    Value<String>? note,
    Value<int>? shanbayUnknownTotal,
    Value<int?>? shanbayReportedCumulative,
    Value<int>? appWrongCount,
    Value<int>? appReviewCount,
    Value<DateTime?>? lastWrongAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return WordsCompanion(
      id: id ?? this.id,
      normalizedWord: normalizedWord ?? this.normalizedWord,
      word: word ?? this.word,
      cardId: cardId ?? this.cardId,
      source: source ?? this.source,
      externalWordId: externalWordId ?? this.externalWordId,
      phonetic: phonetic ?? this.phonetic,
      phoneticUk: phoneticUk ?? this.phoneticUk,
      phoneticUs: phoneticUs ?? this.phoneticUs,
      audioUkUrl: audioUkUrl ?? this.audioUkUrl,
      audioUsUrl: audioUsUrl ?? this.audioUsUrl,
      translation: translation ?? this.translation,
      definition: definition ?? this.definition,
      tags: tags ?? this.tags,
      note: note ?? this.note,
      shanbayUnknownTotal: shanbayUnknownTotal ?? this.shanbayUnknownTotal,
      shanbayReportedCumulative:
          shanbayReportedCumulative ?? this.shanbayReportedCumulative,
      appWrongCount: appWrongCount ?? this.appWrongCount,
      appReviewCount: appReviewCount ?? this.appReviewCount,
      lastWrongAt: lastWrongAt ?? this.lastWrongAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (normalizedWord.present) {
      map['normalized_word'] = Variable<String>(normalizedWord.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (externalWordId.present) {
      map['external_word_id'] = Variable<String>(externalWordId.value);
    }
    if (phonetic.present) {
      map['phonetic'] = Variable<String>(phonetic.value);
    }
    if (phoneticUk.present) {
      map['phonetic_uk'] = Variable<String>(phoneticUk.value);
    }
    if (phoneticUs.present) {
      map['phonetic_us'] = Variable<String>(phoneticUs.value);
    }
    if (audioUkUrl.present) {
      map['audio_uk_url'] = Variable<String>(audioUkUrl.value);
    }
    if (audioUsUrl.present) {
      map['audio_us_url'] = Variable<String>(audioUsUrl.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (shanbayUnknownTotal.present) {
      map['shanbay_unknown_total'] = Variable<int>(shanbayUnknownTotal.value);
    }
    if (shanbayReportedCumulative.present) {
      map['shanbay_reported_cumulative'] = Variable<int>(
        shanbayReportedCumulative.value,
      );
    }
    if (appWrongCount.present) {
      map['app_wrong_count'] = Variable<int>(appWrongCount.value);
    }
    if (appReviewCount.present) {
      map['app_review_count'] = Variable<int>(appReviewCount.value);
    }
    if (lastWrongAt.present) {
      map['last_wrong_at'] = Variable<DateTime>(lastWrongAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('id: $id, ')
          ..write('normalizedWord: $normalizedWord, ')
          ..write('word: $word, ')
          ..write('cardId: $cardId, ')
          ..write('source: $source, ')
          ..write('externalWordId: $externalWordId, ')
          ..write('phonetic: $phonetic, ')
          ..write('phoneticUk: $phoneticUk, ')
          ..write('phoneticUs: $phoneticUs, ')
          ..write('audioUkUrl: $audioUkUrl, ')
          ..write('audioUsUrl: $audioUsUrl, ')
          ..write('translation: $translation, ')
          ..write('definition: $definition, ')
          ..write('tags: $tags, ')
          ..write('note: $note, ')
          ..write('shanbayUnknownTotal: $shanbayUnknownTotal, ')
          ..write('shanbayReportedCumulative: $shanbayReportedCumulative, ')
          ..write('appWrongCount: $appWrongCount, ')
          ..write('appReviewCount: $appReviewCount, ')
          ..write('lastWrongAt: $lastWrongAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordSensesTable extends WordSenses
    with TableInfo<$WordSensesTable, WordSense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordSensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cn'),
  );
  static const VerificationMeta _partOfSpeechMeta = const VerificationMeta(
    'partOfSpeech',
  );
  @override
  late final GeneratedColumn<String> partOfSpeech = GeneratedColumn<String>(
    'part_of_speech',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _definitionMeta = const VerificationMeta(
    'definition',
  );
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
    'definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wordId,
    language,
    partOfSpeech,
    definition,
    sortOrder,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_senses';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordSense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('part_of_speech')) {
      context.handle(
        _partOfSpeechMeta,
        partOfSpeech.isAcceptableOrUnknown(
          data['part_of_speech']!,
          _partOfSpeechMeta,
        ),
      );
    }
    if (data.containsKey('definition')) {
      context.handle(
        _definitionMeta,
        definition.isAcceptableOrUnknown(data['definition']!, _definitionMeta),
      );
    } else if (isInserting) {
      context.missing(_definitionMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {wordId, language, partOfSpeech, definition},
  ];
  @override
  WordSense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordSense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      partOfSpeech: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_of_speech'],
      )!,
      definition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WordSensesTable createAlias(String alias) {
    return $WordSensesTable(attachedDatabase, alias);
  }
}

class WordSense extends DataClass implements Insertable<WordSense> {
  final String id;
  final String wordId;
  final String language;
  final String partOfSpeech;
  final String definition;
  final int sortOrder;
  final DateTime updatedAt;
  const WordSense({
    required this.id,
    required this.wordId,
    required this.language,
    required this.partOfSpeech,
    required this.definition,
    required this.sortOrder,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['word_id'] = Variable<String>(wordId);
    map['language'] = Variable<String>(language);
    map['part_of_speech'] = Variable<String>(partOfSpeech);
    map['definition'] = Variable<String>(definition);
    map['sort_order'] = Variable<int>(sortOrder);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WordSensesCompanion toCompanion(bool nullToAbsent) {
    return WordSensesCompanion(
      id: Value(id),
      wordId: Value(wordId),
      language: Value(language),
      partOfSpeech: Value(partOfSpeech),
      definition: Value(definition),
      sortOrder: Value(sortOrder),
      updatedAt: Value(updatedAt),
    );
  }

  factory WordSense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordSense(
      id: serializer.fromJson<String>(json['id']),
      wordId: serializer.fromJson<String>(json['wordId']),
      language: serializer.fromJson<String>(json['language']),
      partOfSpeech: serializer.fromJson<String>(json['partOfSpeech']),
      definition: serializer.fromJson<String>(json['definition']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wordId': serializer.toJson<String>(wordId),
      'language': serializer.toJson<String>(language),
      'partOfSpeech': serializer.toJson<String>(partOfSpeech),
      'definition': serializer.toJson<String>(definition),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WordSense copyWith({
    String? id,
    String? wordId,
    String? language,
    String? partOfSpeech,
    String? definition,
    int? sortOrder,
    DateTime? updatedAt,
  }) => WordSense(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    language: language ?? this.language,
    partOfSpeech: partOfSpeech ?? this.partOfSpeech,
    definition: definition ?? this.definition,
    sortOrder: sortOrder ?? this.sortOrder,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WordSense copyWithCompanion(WordSensesCompanion data) {
    return WordSense(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      language: data.language.present ? data.language.value : this.language,
      partOfSpeech: data.partOfSpeech.present
          ? data.partOfSpeech.value
          : this.partOfSpeech,
      definition: data.definition.present
          ? data.definition.value
          : this.definition,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordSense(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('language: $language, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('definition: $definition, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    wordId,
    language,
    partOfSpeech,
    definition,
    sortOrder,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordSense &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.language == this.language &&
          other.partOfSpeech == this.partOfSpeech &&
          other.definition == this.definition &&
          other.sortOrder == this.sortOrder &&
          other.updatedAt == this.updatedAt);
}

class WordSensesCompanion extends UpdateCompanion<WordSense> {
  final Value<String> id;
  final Value<String> wordId;
  final Value<String> language;
  final Value<String> partOfSpeech;
  final Value<String> definition;
  final Value<int> sortOrder;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WordSensesCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.language = const Value.absent(),
    this.partOfSpeech = const Value.absent(),
    this.definition = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordSensesCompanion.insert({
    required String id,
    required String wordId,
    this.language = const Value.absent(),
    this.partOfSpeech = const Value.absent(),
    required String definition,
    this.sortOrder = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       wordId = Value(wordId),
       definition = Value(definition);
  static Insertable<WordSense> custom({
    Expression<String>? id,
    Expression<String>? wordId,
    Expression<String>? language,
    Expression<String>? partOfSpeech,
    Expression<String>? definition,
    Expression<int>? sortOrder,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (language != null) 'language': language,
      if (partOfSpeech != null) 'part_of_speech': partOfSpeech,
      if (definition != null) 'definition': definition,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordSensesCompanion copyWith({
    Value<String>? id,
    Value<String>? wordId,
    Value<String>? language,
    Value<String>? partOfSpeech,
    Value<String>? definition,
    Value<int>? sortOrder,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WordSensesCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      language: language ?? this.language,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      definition: definition ?? this.definition,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (partOfSpeech.present) {
      map['part_of_speech'] = Variable<String>(partOfSpeech.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordSensesCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('language: $language, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('definition: $definition, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordReviewStatesTable extends WordReviewStates
    with TableInfo<$WordReviewStatesTable, WordReviewState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordReviewStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<int> state = GeneratedColumn<int>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewAtMeta = const VerificationMeta(
    'lastReviewAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewAt = GeneratedColumn<DateTime>(
    'last_review_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewCountMeta = const VerificationMeta(
    'reviewCount',
  );
  @override
  late final GeneratedColumn<int> reviewCount = GeneratedColumn<int>(
    'review_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapseCountMeta = const VerificationMeta(
    'lapseCount',
  );
  @override
  late final GeneratedColumn<int> lapseCount = GeneratedColumn<int>(
    'lapse_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    wordId,
    cardId,
    state,
    step,
    stability,
    difficulty,
    dueAt,
    lastReviewAt,
    reviewCount,
    lapseCount,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_review_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordReviewState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('last_review_at')) {
      context.handle(
        _lastReviewAtMeta,
        lastReviewAt.isAcceptableOrUnknown(
          data['last_review_at']!,
          _lastReviewAtMeta,
        ),
      );
    }
    if (data.containsKey('review_count')) {
      context.handle(
        _reviewCountMeta,
        reviewCount.isAcceptableOrUnknown(
          data['review_count']!,
          _reviewCountMeta,
        ),
      );
    }
    if (data.containsKey('lapse_count')) {
      context.handle(
        _lapseCountMeta,
        lapseCount.isAcceptableOrUnknown(data['lapse_count']!, _lapseCountMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId};
  @override
  WordReviewState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordReviewState(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}state'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      ),
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      lastReviewAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_review_at'],
      ),
      reviewCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_count'],
      )!,
      lapseCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapse_count'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WordReviewStatesTable createAlias(String alias) {
    return $WordReviewStatesTable(attachedDatabase, alias);
  }
}

class WordReviewState extends DataClass implements Insertable<WordReviewState> {
  final String wordId;
  final int cardId;
  final int state;
  final int? step;
  final double? stability;
  final double? difficulty;
  final DateTime dueAt;
  final DateTime? lastReviewAt;
  final int reviewCount;
  final int lapseCount;
  final DateTime updatedAt;
  const WordReviewState({
    required this.wordId,
    required this.cardId,
    required this.state,
    this.step,
    this.stability,
    this.difficulty,
    required this.dueAt,
    this.lastReviewAt,
    required this.reviewCount,
    required this.lapseCount,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<String>(wordId);
    map['card_id'] = Variable<int>(cardId);
    map['state'] = Variable<int>(state);
    if (!nullToAbsent || step != null) {
      map['step'] = Variable<int>(step);
    }
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    map['due_at'] = Variable<DateTime>(dueAt);
    if (!nullToAbsent || lastReviewAt != null) {
      map['last_review_at'] = Variable<DateTime>(lastReviewAt);
    }
    map['review_count'] = Variable<int>(reviewCount);
    map['lapse_count'] = Variable<int>(lapseCount);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WordReviewStatesCompanion toCompanion(bool nullToAbsent) {
    return WordReviewStatesCompanion(
      wordId: Value(wordId),
      cardId: Value(cardId),
      state: Value(state),
      step: step == null && nullToAbsent ? const Value.absent() : Value(step),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      dueAt: Value(dueAt),
      lastReviewAt: lastReviewAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewAt),
      reviewCount: Value(reviewCount),
      lapseCount: Value(lapseCount),
      updatedAt: Value(updatedAt),
    );
  }

  factory WordReviewState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordReviewState(
      wordId: serializer.fromJson<String>(json['wordId']),
      cardId: serializer.fromJson<int>(json['cardId']),
      state: serializer.fromJson<int>(json['state']),
      step: serializer.fromJson<int?>(json['step']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      lastReviewAt: serializer.fromJson<DateTime?>(json['lastReviewAt']),
      reviewCount: serializer.fromJson<int>(json['reviewCount']),
      lapseCount: serializer.fromJson<int>(json['lapseCount']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<String>(wordId),
      'cardId': serializer.toJson<int>(cardId),
      'state': serializer.toJson<int>(state),
      'step': serializer.toJson<int?>(step),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'lastReviewAt': serializer.toJson<DateTime?>(lastReviewAt),
      'reviewCount': serializer.toJson<int>(reviewCount),
      'lapseCount': serializer.toJson<int>(lapseCount),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WordReviewState copyWith({
    String? wordId,
    int? cardId,
    int? state,
    Value<int?> step = const Value.absent(),
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    DateTime? dueAt,
    Value<DateTime?> lastReviewAt = const Value.absent(),
    int? reviewCount,
    int? lapseCount,
    DateTime? updatedAt,
  }) => WordReviewState(
    wordId: wordId ?? this.wordId,
    cardId: cardId ?? this.cardId,
    state: state ?? this.state,
    step: step.present ? step.value : this.step,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    dueAt: dueAt ?? this.dueAt,
    lastReviewAt: lastReviewAt.present ? lastReviewAt.value : this.lastReviewAt,
    reviewCount: reviewCount ?? this.reviewCount,
    lapseCount: lapseCount ?? this.lapseCount,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WordReviewState copyWithCompanion(WordReviewStatesCompanion data) {
    return WordReviewState(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      state: data.state.present ? data.state.value : this.state,
      step: data.step.present ? data.step.value : this.step,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      lastReviewAt: data.lastReviewAt.present
          ? data.lastReviewAt.value
          : this.lastReviewAt,
      reviewCount: data.reviewCount.present
          ? data.reviewCount.value
          : this.reviewCount,
      lapseCount: data.lapseCount.present
          ? data.lapseCount.value
          : this.lapseCount,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordReviewState(')
          ..write('wordId: $wordId, ')
          ..write('cardId: $cardId, ')
          ..write('state: $state, ')
          ..write('step: $step, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewAt: $lastReviewAt, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('lapseCount: $lapseCount, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    wordId,
    cardId,
    state,
    step,
    stability,
    difficulty,
    dueAt,
    lastReviewAt,
    reviewCount,
    lapseCount,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordReviewState &&
          other.wordId == this.wordId &&
          other.cardId == this.cardId &&
          other.state == this.state &&
          other.step == this.step &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.dueAt == this.dueAt &&
          other.lastReviewAt == this.lastReviewAt &&
          other.reviewCount == this.reviewCount &&
          other.lapseCount == this.lapseCount &&
          other.updatedAt == this.updatedAt);
}

class WordReviewStatesCompanion extends UpdateCompanion<WordReviewState> {
  final Value<String> wordId;
  final Value<int> cardId;
  final Value<int> state;
  final Value<int?> step;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<DateTime> dueAt;
  final Value<DateTime?> lastReviewAt;
  final Value<int> reviewCount;
  final Value<int> lapseCount;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WordReviewStatesCompanion({
    this.wordId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.state = const Value.absent(),
    this.step = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.lastReviewAt = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.lapseCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordReviewStatesCompanion.insert({
    required String wordId,
    required int cardId,
    this.state = const Value.absent(),
    this.step = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    required DateTime dueAt,
    this.lastReviewAt = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.lapseCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : wordId = Value(wordId),
       cardId = Value(cardId),
       dueAt = Value(dueAt);
  static Insertable<WordReviewState> custom({
    Expression<String>? wordId,
    Expression<int>? cardId,
    Expression<int>? state,
    Expression<int>? step,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<DateTime>? dueAt,
    Expression<DateTime>? lastReviewAt,
    Expression<int>? reviewCount,
    Expression<int>? lapseCount,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (cardId != null) 'card_id': cardId,
      if (state != null) 'state': state,
      if (step != null) 'step': step,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (dueAt != null) 'due_at': dueAt,
      if (lastReviewAt != null) 'last_review_at': lastReviewAt,
      if (reviewCount != null) 'review_count': reviewCount,
      if (lapseCount != null) 'lapse_count': lapseCount,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordReviewStatesCompanion copyWith({
    Value<String>? wordId,
    Value<int>? cardId,
    Value<int>? state,
    Value<int?>? step,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<DateTime>? dueAt,
    Value<DateTime?>? lastReviewAt,
    Value<int>? reviewCount,
    Value<int>? lapseCount,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WordReviewStatesCompanion(
      wordId: wordId ?? this.wordId,
      cardId: cardId ?? this.cardId,
      state: state ?? this.state,
      step: step ?? this.step,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      dueAt: dueAt ?? this.dueAt,
      lastReviewAt: lastReviewAt ?? this.lastReviewAt,
      reviewCount: reviewCount ?? this.reviewCount,
      lapseCount: lapseCount ?? this.lapseCount,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (state.present) {
      map['state'] = Variable<int>(state.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (lastReviewAt.present) {
      map['last_review_at'] = Variable<DateTime>(lastReviewAt.value);
    }
    if (reviewCount.present) {
      map['review_count'] = Variable<int>(reviewCount.value);
    }
    if (lapseCount.present) {
      map['lapse_count'] = Variable<int>(lapseCount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordReviewStatesCompanion(')
          ..write('wordId: $wordId, ')
          ..write('cardId: $cardId, ')
          ..write('state: $state, ')
          ..write('step: $step, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewAt: $lastReviewAt, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('lapseCount: $lapseCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewEventsTable extends ReviewEvents
    with TableInfo<$ReviewEventsTable, ReviewEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousStateMeta = const VerificationMeta(
    'previousState',
  );
  @override
  late final GeneratedColumn<int> previousState = GeneratedColumn<int>(
    'previous_state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newStateMeta = const VerificationMeta(
    'newState',
  );
  @override
  late final GeneratedColumn<int> newState = GeneratedColumn<int>(
    'new_state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousDueAtMeta = const VerificationMeta(
    'previousDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> previousDueAt =
      GeneratedColumn<DateTime>(
        'previous_due_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _scheduledDueAtMeta = const VerificationMeta(
    'scheduledDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledDueAt =
      GeneratedColumn<DateTime>(
        'scheduled_due_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wordId,
    rating,
    reviewedAt,
    durationMs,
    previousState,
    newState,
    previousDueAt,
    scheduledDueAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('previous_state')) {
      context.handle(
        _previousStateMeta,
        previousState.isAcceptableOrUnknown(
          data['previous_state']!,
          _previousStateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousStateMeta);
    }
    if (data.containsKey('new_state')) {
      context.handle(
        _newStateMeta,
        newState.isAcceptableOrUnknown(data['new_state']!, _newStateMeta),
      );
    } else if (isInserting) {
      context.missing(_newStateMeta);
    }
    if (data.containsKey('previous_due_at')) {
      context.handle(
        _previousDueAtMeta,
        previousDueAt.isAcceptableOrUnknown(
          data['previous_due_at']!,
          _previousDueAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousDueAtMeta);
    }
    if (data.containsKey('scheduled_due_at')) {
      context.handle(
        _scheduledDueAtMeta,
        scheduledDueAt.isAcceptableOrUnknown(
          data['scheduled_due_at']!,
          _scheduledDueAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledDueAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      previousState: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_state'],
      )!,
      newState: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_state'],
      )!,
      previousDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}previous_due_at'],
      )!,
      scheduledDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_due_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ReviewEventsTable createAlias(String alias) {
    return $ReviewEventsTable(attachedDatabase, alias);
  }
}

class ReviewEvent extends DataClass implements Insertable<ReviewEvent> {
  final String id;
  final String wordId;
  final int rating;
  final DateTime reviewedAt;
  final int? durationMs;
  final int previousState;
  final int newState;
  final DateTime previousDueAt;
  final DateTime scheduledDueAt;
  final DateTime createdAt;
  const ReviewEvent({
    required this.id,
    required this.wordId,
    required this.rating,
    required this.reviewedAt,
    this.durationMs,
    required this.previousState,
    required this.newState,
    required this.previousDueAt,
    required this.scheduledDueAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['word_id'] = Variable<String>(wordId);
    map['rating'] = Variable<int>(rating);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['previous_state'] = Variable<int>(previousState);
    map['new_state'] = Variable<int>(newState);
    map['previous_due_at'] = Variable<DateTime>(previousDueAt);
    map['scheduled_due_at'] = Variable<DateTime>(scheduledDueAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ReviewEventsCompanion toCompanion(bool nullToAbsent) {
    return ReviewEventsCompanion(
      id: Value(id),
      wordId: Value(wordId),
      rating: Value(rating),
      reviewedAt: Value(reviewedAt),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      previousState: Value(previousState),
      newState: Value(newState),
      previousDueAt: Value(previousDueAt),
      scheduledDueAt: Value(scheduledDueAt),
      createdAt: Value(createdAt),
    );
  }

  factory ReviewEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewEvent(
      id: serializer.fromJson<String>(json['id']),
      wordId: serializer.fromJson<String>(json['wordId']),
      rating: serializer.fromJson<int>(json['rating']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      previousState: serializer.fromJson<int>(json['previousState']),
      newState: serializer.fromJson<int>(json['newState']),
      previousDueAt: serializer.fromJson<DateTime>(json['previousDueAt']),
      scheduledDueAt: serializer.fromJson<DateTime>(json['scheduledDueAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wordId': serializer.toJson<String>(wordId),
      'rating': serializer.toJson<int>(rating),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'durationMs': serializer.toJson<int?>(durationMs),
      'previousState': serializer.toJson<int>(previousState),
      'newState': serializer.toJson<int>(newState),
      'previousDueAt': serializer.toJson<DateTime>(previousDueAt),
      'scheduledDueAt': serializer.toJson<DateTime>(scheduledDueAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ReviewEvent copyWith({
    String? id,
    String? wordId,
    int? rating,
    DateTime? reviewedAt,
    Value<int?> durationMs = const Value.absent(),
    int? previousState,
    int? newState,
    DateTime? previousDueAt,
    DateTime? scheduledDueAt,
    DateTime? createdAt,
  }) => ReviewEvent(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    rating: rating ?? this.rating,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    previousState: previousState ?? this.previousState,
    newState: newState ?? this.newState,
    previousDueAt: previousDueAt ?? this.previousDueAt,
    scheduledDueAt: scheduledDueAt ?? this.scheduledDueAt,
    createdAt: createdAt ?? this.createdAt,
  );
  ReviewEvent copyWithCompanion(ReviewEventsCompanion data) {
    return ReviewEvent(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      rating: data.rating.present ? data.rating.value : this.rating,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      previousState: data.previousState.present
          ? data.previousState.value
          : this.previousState,
      newState: data.newState.present ? data.newState.value : this.newState,
      previousDueAt: data.previousDueAt.present
          ? data.previousDueAt.value
          : this.previousDueAt,
      scheduledDueAt: data.scheduledDueAt.present
          ? data.scheduledDueAt.value
          : this.scheduledDueAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewEvent(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('previousState: $previousState, ')
          ..write('newState: $newState, ')
          ..write('previousDueAt: $previousDueAt, ')
          ..write('scheduledDueAt: $scheduledDueAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    wordId,
    rating,
    reviewedAt,
    durationMs,
    previousState,
    newState,
    previousDueAt,
    scheduledDueAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewEvent &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.rating == this.rating &&
          other.reviewedAt == this.reviewedAt &&
          other.durationMs == this.durationMs &&
          other.previousState == this.previousState &&
          other.newState == this.newState &&
          other.previousDueAt == this.previousDueAt &&
          other.scheduledDueAt == this.scheduledDueAt &&
          other.createdAt == this.createdAt);
}

class ReviewEventsCompanion extends UpdateCompanion<ReviewEvent> {
  final Value<String> id;
  final Value<String> wordId;
  final Value<int> rating;
  final Value<DateTime> reviewedAt;
  final Value<int?> durationMs;
  final Value<int> previousState;
  final Value<int> newState;
  final Value<DateTime> previousDueAt;
  final Value<DateTime> scheduledDueAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ReviewEventsCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.rating = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.previousState = const Value.absent(),
    this.newState = const Value.absent(),
    this.previousDueAt = const Value.absent(),
    this.scheduledDueAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewEventsCompanion.insert({
    required String id,
    required String wordId,
    required int rating,
    required DateTime reviewedAt,
    this.durationMs = const Value.absent(),
    required int previousState,
    required int newState,
    required DateTime previousDueAt,
    required DateTime scheduledDueAt,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       wordId = Value(wordId),
       rating = Value(rating),
       reviewedAt = Value(reviewedAt),
       previousState = Value(previousState),
       newState = Value(newState),
       previousDueAt = Value(previousDueAt),
       scheduledDueAt = Value(scheduledDueAt);
  static Insertable<ReviewEvent> custom({
    Expression<String>? id,
    Expression<String>? wordId,
    Expression<int>? rating,
    Expression<DateTime>? reviewedAt,
    Expression<int>? durationMs,
    Expression<int>? previousState,
    Expression<int>? newState,
    Expression<DateTime>? previousDueAt,
    Expression<DateTime>? scheduledDueAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (rating != null) 'rating': rating,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (durationMs != null) 'duration_ms': durationMs,
      if (previousState != null) 'previous_state': previousState,
      if (newState != null) 'new_state': newState,
      if (previousDueAt != null) 'previous_due_at': previousDueAt,
      if (scheduledDueAt != null) 'scheduled_due_at': scheduledDueAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? wordId,
    Value<int>? rating,
    Value<DateTime>? reviewedAt,
    Value<int?>? durationMs,
    Value<int>? previousState,
    Value<int>? newState,
    Value<DateTime>? previousDueAt,
    Value<DateTime>? scheduledDueAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ReviewEventsCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      rating: rating ?? this.rating,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      durationMs: durationMs ?? this.durationMs,
      previousState: previousState ?? this.previousState,
      newState: newState ?? this.newState,
      previousDueAt: previousDueAt ?? this.previousDueAt,
      scheduledDueAt: scheduledDueAt ?? this.scheduledDueAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (previousState.present) {
      map['previous_state'] = Variable<int>(previousState.value);
    }
    if (newState.present) {
      map['new_state'] = Variable<int>(newState.value);
    }
    if (previousDueAt.present) {
      map['previous_due_at'] = Variable<DateTime>(previousDueAt.value);
    }
    if (scheduledDueAt.present) {
      map['scheduled_due_at'] = Variable<DateTime>(scheduledDueAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewEventsCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('previousState: $previousState, ')
          ..write('newState: $newState, ')
          ..write('previousDueAt: $previousDueAt, ')
          ..write('scheduledDueAt: $scheduledDueAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShanbayDailyRecordsTable extends ShanbayDailyRecords
    with TableInfo<$ShanbayDailyRecordsTable, ShanbayDailyRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShanbayDailyRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceDateMeta = const VerificationMeta(
    'sourceDate',
  );
  @override
  late final GeneratedColumn<String> sourceDate = GeneratedColumn<String>(
    'source_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _externalWordIdMeta = const VerificationMeta(
    'externalWordId',
  );
  @override
  late final GeneratedColumn<String> externalWordId = GeneratedColumn<String>(
    'external_word_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unknownCountMeta = const VerificationMeta(
    'unknownCount',
  );
  @override
  late final GeneratedColumn<int> unknownCount = GeneratedColumn<int>(
    'unknown_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportedCumulativeMeta =
      const VerificationMeta('reportedCumulative');
  @override
  late final GeneratedColumn<int> reportedCumulative = GeneratedColumn<int>(
    'reported_cumulative',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookNameMeta = const VerificationMeta(
    'bookName',
  );
  @override
  late final GeneratedColumn<String> bookName = GeneratedColumn<String>(
    'book_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceDate,
    wordId,
    externalWordId,
    unknownCount,
    reportedCumulative,
    bookName,
    capturedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shanbay_daily_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShanbayDailyRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_date')) {
      context.handle(
        _sourceDateMeta,
        sourceDate.isAcceptableOrUnknown(data['source_date']!, _sourceDateMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceDateMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('external_word_id')) {
      context.handle(
        _externalWordIdMeta,
        externalWordId.isAcceptableOrUnknown(
          data['external_word_id']!,
          _externalWordIdMeta,
        ),
      );
    }
    if (data.containsKey('unknown_count')) {
      context.handle(
        _unknownCountMeta,
        unknownCount.isAcceptableOrUnknown(
          data['unknown_count']!,
          _unknownCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unknownCountMeta);
    }
    if (data.containsKey('reported_cumulative')) {
      context.handle(
        _reportedCumulativeMeta,
        reportedCumulative.isAcceptableOrUnknown(
          data['reported_cumulative']!,
          _reportedCumulativeMeta,
        ),
      );
    }
    if (data.containsKey('book_name')) {
      context.handle(
        _bookNameMeta,
        bookName.isAcceptableOrUnknown(data['book_name']!, _bookNameMeta),
      );
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceDate, wordId},
  ];
  @override
  ShanbayDailyRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShanbayDailyRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sourceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_date'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      externalWordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_word_id'],
      ),
      unknownCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unknown_count'],
      )!,
      reportedCumulative: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reported_cumulative'],
      ),
      bookName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_name'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}captured_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ShanbayDailyRecordsTable createAlias(String alias) {
    return $ShanbayDailyRecordsTable(attachedDatabase, alias);
  }
}

class ShanbayDailyRecord extends DataClass
    implements Insertable<ShanbayDailyRecord> {
  final String id;
  final String sourceDate;
  final String wordId;
  final String? externalWordId;
  final int unknownCount;
  final int? reportedCumulative;
  final String bookName;
  final DateTime capturedAt;
  final DateTime updatedAt;
  const ShanbayDailyRecord({
    required this.id,
    required this.sourceDate,
    required this.wordId,
    this.externalWordId,
    required this.unknownCount,
    this.reportedCumulative,
    required this.bookName,
    required this.capturedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_date'] = Variable<String>(sourceDate);
    map['word_id'] = Variable<String>(wordId);
    if (!nullToAbsent || externalWordId != null) {
      map['external_word_id'] = Variable<String>(externalWordId);
    }
    map['unknown_count'] = Variable<int>(unknownCount);
    if (!nullToAbsent || reportedCumulative != null) {
      map['reported_cumulative'] = Variable<int>(reportedCumulative);
    }
    map['book_name'] = Variable<String>(bookName);
    map['captured_at'] = Variable<DateTime>(capturedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ShanbayDailyRecordsCompanion toCompanion(bool nullToAbsent) {
    return ShanbayDailyRecordsCompanion(
      id: Value(id),
      sourceDate: Value(sourceDate),
      wordId: Value(wordId),
      externalWordId: externalWordId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalWordId),
      unknownCount: Value(unknownCount),
      reportedCumulative: reportedCumulative == null && nullToAbsent
          ? const Value.absent()
          : Value(reportedCumulative),
      bookName: Value(bookName),
      capturedAt: Value(capturedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ShanbayDailyRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShanbayDailyRecord(
      id: serializer.fromJson<String>(json['id']),
      sourceDate: serializer.fromJson<String>(json['sourceDate']),
      wordId: serializer.fromJson<String>(json['wordId']),
      externalWordId: serializer.fromJson<String?>(json['externalWordId']),
      unknownCount: serializer.fromJson<int>(json['unknownCount']),
      reportedCumulative: serializer.fromJson<int?>(json['reportedCumulative']),
      bookName: serializer.fromJson<String>(json['bookName']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourceDate': serializer.toJson<String>(sourceDate),
      'wordId': serializer.toJson<String>(wordId),
      'externalWordId': serializer.toJson<String?>(externalWordId),
      'unknownCount': serializer.toJson<int>(unknownCount),
      'reportedCumulative': serializer.toJson<int?>(reportedCumulative),
      'bookName': serializer.toJson<String>(bookName),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ShanbayDailyRecord copyWith({
    String? id,
    String? sourceDate,
    String? wordId,
    Value<String?> externalWordId = const Value.absent(),
    int? unknownCount,
    Value<int?> reportedCumulative = const Value.absent(),
    String? bookName,
    DateTime? capturedAt,
    DateTime? updatedAt,
  }) => ShanbayDailyRecord(
    id: id ?? this.id,
    sourceDate: sourceDate ?? this.sourceDate,
    wordId: wordId ?? this.wordId,
    externalWordId: externalWordId.present
        ? externalWordId.value
        : this.externalWordId,
    unknownCount: unknownCount ?? this.unknownCount,
    reportedCumulative: reportedCumulative.present
        ? reportedCumulative.value
        : this.reportedCumulative,
    bookName: bookName ?? this.bookName,
    capturedAt: capturedAt ?? this.capturedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ShanbayDailyRecord copyWithCompanion(ShanbayDailyRecordsCompanion data) {
    return ShanbayDailyRecord(
      id: data.id.present ? data.id.value : this.id,
      sourceDate: data.sourceDate.present
          ? data.sourceDate.value
          : this.sourceDate,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      externalWordId: data.externalWordId.present
          ? data.externalWordId.value
          : this.externalWordId,
      unknownCount: data.unknownCount.present
          ? data.unknownCount.value
          : this.unknownCount,
      reportedCumulative: data.reportedCumulative.present
          ? data.reportedCumulative.value
          : this.reportedCumulative,
      bookName: data.bookName.present ? data.bookName.value : this.bookName,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShanbayDailyRecord(')
          ..write('id: $id, ')
          ..write('sourceDate: $sourceDate, ')
          ..write('wordId: $wordId, ')
          ..write('externalWordId: $externalWordId, ')
          ..write('unknownCount: $unknownCount, ')
          ..write('reportedCumulative: $reportedCumulative, ')
          ..write('bookName: $bookName, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceDate,
    wordId,
    externalWordId,
    unknownCount,
    reportedCumulative,
    bookName,
    capturedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShanbayDailyRecord &&
          other.id == this.id &&
          other.sourceDate == this.sourceDate &&
          other.wordId == this.wordId &&
          other.externalWordId == this.externalWordId &&
          other.unknownCount == this.unknownCount &&
          other.reportedCumulative == this.reportedCumulative &&
          other.bookName == this.bookName &&
          other.capturedAt == this.capturedAt &&
          other.updatedAt == this.updatedAt);
}

class ShanbayDailyRecordsCompanion extends UpdateCompanion<ShanbayDailyRecord> {
  final Value<String> id;
  final Value<String> sourceDate;
  final Value<String> wordId;
  final Value<String?> externalWordId;
  final Value<int> unknownCount;
  final Value<int?> reportedCumulative;
  final Value<String> bookName;
  final Value<DateTime> capturedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ShanbayDailyRecordsCompanion({
    this.id = const Value.absent(),
    this.sourceDate = const Value.absent(),
    this.wordId = const Value.absent(),
    this.externalWordId = const Value.absent(),
    this.unknownCount = const Value.absent(),
    this.reportedCumulative = const Value.absent(),
    this.bookName = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShanbayDailyRecordsCompanion.insert({
    required String id,
    required String sourceDate,
    required String wordId,
    this.externalWordId = const Value.absent(),
    required int unknownCount,
    this.reportedCumulative = const Value.absent(),
    this.bookName = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sourceDate = Value(sourceDate),
       wordId = Value(wordId),
       unknownCount = Value(unknownCount);
  static Insertable<ShanbayDailyRecord> custom({
    Expression<String>? id,
    Expression<String>? sourceDate,
    Expression<String>? wordId,
    Expression<String>? externalWordId,
    Expression<int>? unknownCount,
    Expression<int>? reportedCumulative,
    Expression<String>? bookName,
    Expression<DateTime>? capturedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceDate != null) 'source_date': sourceDate,
      if (wordId != null) 'word_id': wordId,
      if (externalWordId != null) 'external_word_id': externalWordId,
      if (unknownCount != null) 'unknown_count': unknownCount,
      if (reportedCumulative != null) 'reported_cumulative': reportedCumulative,
      if (bookName != null) 'book_name': bookName,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShanbayDailyRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? sourceDate,
    Value<String>? wordId,
    Value<String?>? externalWordId,
    Value<int>? unknownCount,
    Value<int?>? reportedCumulative,
    Value<String>? bookName,
    Value<DateTime>? capturedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ShanbayDailyRecordsCompanion(
      id: id ?? this.id,
      sourceDate: sourceDate ?? this.sourceDate,
      wordId: wordId ?? this.wordId,
      externalWordId: externalWordId ?? this.externalWordId,
      unknownCount: unknownCount ?? this.unknownCount,
      reportedCumulative: reportedCumulative ?? this.reportedCumulative,
      bookName: bookName ?? this.bookName,
      capturedAt: capturedAt ?? this.capturedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sourceDate.present) {
      map['source_date'] = Variable<String>(sourceDate.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (externalWordId.present) {
      map['external_word_id'] = Variable<String>(externalWordId.value);
    }
    if (unknownCount.present) {
      map['unknown_count'] = Variable<int>(unknownCount.value);
    }
    if (reportedCumulative.present) {
      map['reported_cumulative'] = Variable<int>(reportedCumulative.value);
    }
    if (bookName.present) {
      map['book_name'] = Variable<String>(bookName.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShanbayDailyRecordsCompanion(')
          ..write('id: $id, ')
          ..write('sourceDate: $sourceDate, ')
          ..write('wordId: $wordId, ')
          ..write('externalWordId: $externalWordId, ')
          ..write('unknownCount: $unknownCount, ')
          ..write('reportedCumulative: $reportedCumulative, ')
          ..write('bookName: $bookName, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportBatchesTable extends ImportBatches
    with TableInfo<$ImportBatchesTable, ImportBatche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _rowsReadMeta = const VerificationMeta(
    'rowsRead',
  );
  @override
  late final GeneratedColumn<int> rowsRead = GeneratedColumn<int>(
    'rows_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordsCreatedMeta = const VerificationMeta(
    'wordsCreated',
  );
  @override
  late final GeneratedColumn<int> wordsCreated = GeneratedColumn<int>(
    'words_created',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordsChangedMeta = const VerificationMeta(
    'recordsChanged',
  );
  @override
  late final GeneratedColumn<int> recordsChanged = GeneratedColumn<int>(
    'records_changed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowsSkippedMeta = const VerificationMeta(
    'rowsSkipped',
  );
  @override
  late final GeneratedColumn<int> rowsSkipped = GeneratedColumn<int>(
    'rows_skipped',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fileName,
    importedAt,
    rowsRead,
    wordsCreated,
    recordsChanged,
    rowsSkipped,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportBatche> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    }
    if (data.containsKey('rows_read')) {
      context.handle(
        _rowsReadMeta,
        rowsRead.isAcceptableOrUnknown(data['rows_read']!, _rowsReadMeta),
      );
    } else if (isInserting) {
      context.missing(_rowsReadMeta);
    }
    if (data.containsKey('words_created')) {
      context.handle(
        _wordsCreatedMeta,
        wordsCreated.isAcceptableOrUnknown(
          data['words_created']!,
          _wordsCreatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wordsCreatedMeta);
    }
    if (data.containsKey('records_changed')) {
      context.handle(
        _recordsChangedMeta,
        recordsChanged.isAcceptableOrUnknown(
          data['records_changed']!,
          _recordsChangedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordsChangedMeta);
    }
    if (data.containsKey('rows_skipped')) {
      context.handle(
        _rowsSkippedMeta,
        rowsSkipped.isAcceptableOrUnknown(
          data['rows_skipped']!,
          _rowsSkippedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rowsSkippedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportBatche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportBatche(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      )!,
      rowsRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rows_read'],
      )!,
      wordsCreated: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}words_created'],
      )!,
      recordsChanged: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}records_changed'],
      )!,
      rowsSkipped: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rows_skipped'],
      )!,
    );
  }

  @override
  $ImportBatchesTable createAlias(String alias) {
    return $ImportBatchesTable(attachedDatabase, alias);
  }
}

class ImportBatche extends DataClass implements Insertable<ImportBatche> {
  final String id;
  final String fileName;
  final DateTime importedAt;
  final int rowsRead;
  final int wordsCreated;
  final int recordsChanged;
  final int rowsSkipped;
  const ImportBatche({
    required this.id,
    required this.fileName,
    required this.importedAt,
    required this.rowsRead,
    required this.wordsCreated,
    required this.recordsChanged,
    required this.rowsSkipped,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['file_name'] = Variable<String>(fileName);
    map['imported_at'] = Variable<DateTime>(importedAt);
    map['rows_read'] = Variable<int>(rowsRead);
    map['words_created'] = Variable<int>(wordsCreated);
    map['records_changed'] = Variable<int>(recordsChanged);
    map['rows_skipped'] = Variable<int>(rowsSkipped);
    return map;
  }

  ImportBatchesCompanion toCompanion(bool nullToAbsent) {
    return ImportBatchesCompanion(
      id: Value(id),
      fileName: Value(fileName),
      importedAt: Value(importedAt),
      rowsRead: Value(rowsRead),
      wordsCreated: Value(wordsCreated),
      recordsChanged: Value(recordsChanged),
      rowsSkipped: Value(rowsSkipped),
    );
  }

  factory ImportBatche.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportBatche(
      id: serializer.fromJson<String>(json['id']),
      fileName: serializer.fromJson<String>(json['fileName']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
      rowsRead: serializer.fromJson<int>(json['rowsRead']),
      wordsCreated: serializer.fromJson<int>(json['wordsCreated']),
      recordsChanged: serializer.fromJson<int>(json['recordsChanged']),
      rowsSkipped: serializer.fromJson<int>(json['rowsSkipped']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fileName': serializer.toJson<String>(fileName),
      'importedAt': serializer.toJson<DateTime>(importedAt),
      'rowsRead': serializer.toJson<int>(rowsRead),
      'wordsCreated': serializer.toJson<int>(wordsCreated),
      'recordsChanged': serializer.toJson<int>(recordsChanged),
      'rowsSkipped': serializer.toJson<int>(rowsSkipped),
    };
  }

  ImportBatche copyWith({
    String? id,
    String? fileName,
    DateTime? importedAt,
    int? rowsRead,
    int? wordsCreated,
    int? recordsChanged,
    int? rowsSkipped,
  }) => ImportBatche(
    id: id ?? this.id,
    fileName: fileName ?? this.fileName,
    importedAt: importedAt ?? this.importedAt,
    rowsRead: rowsRead ?? this.rowsRead,
    wordsCreated: wordsCreated ?? this.wordsCreated,
    recordsChanged: recordsChanged ?? this.recordsChanged,
    rowsSkipped: rowsSkipped ?? this.rowsSkipped,
  );
  ImportBatche copyWithCompanion(ImportBatchesCompanion data) {
    return ImportBatche(
      id: data.id.present ? data.id.value : this.id,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
      rowsRead: data.rowsRead.present ? data.rowsRead.value : this.rowsRead,
      wordsCreated: data.wordsCreated.present
          ? data.wordsCreated.value
          : this.wordsCreated,
      recordsChanged: data.recordsChanged.present
          ? data.recordsChanged.value
          : this.recordsChanged,
      rowsSkipped: data.rowsSkipped.present
          ? data.rowsSkipped.value
          : this.rowsSkipped,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatche(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('importedAt: $importedAt, ')
          ..write('rowsRead: $rowsRead, ')
          ..write('wordsCreated: $wordsCreated, ')
          ..write('recordsChanged: $recordsChanged, ')
          ..write('rowsSkipped: $rowsSkipped')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fileName,
    importedAt,
    rowsRead,
    wordsCreated,
    recordsChanged,
    rowsSkipped,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportBatche &&
          other.id == this.id &&
          other.fileName == this.fileName &&
          other.importedAt == this.importedAt &&
          other.rowsRead == this.rowsRead &&
          other.wordsCreated == this.wordsCreated &&
          other.recordsChanged == this.recordsChanged &&
          other.rowsSkipped == this.rowsSkipped);
}

class ImportBatchesCompanion extends UpdateCompanion<ImportBatche> {
  final Value<String> id;
  final Value<String> fileName;
  final Value<DateTime> importedAt;
  final Value<int> rowsRead;
  final Value<int> wordsCreated;
  final Value<int> recordsChanged;
  final Value<int> rowsSkipped;
  final Value<int> rowid;
  const ImportBatchesCompanion({
    this.id = const Value.absent(),
    this.fileName = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.rowsRead = const Value.absent(),
    this.wordsCreated = const Value.absent(),
    this.recordsChanged = const Value.absent(),
    this.rowsSkipped = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportBatchesCompanion.insert({
    required String id,
    required String fileName,
    this.importedAt = const Value.absent(),
    required int rowsRead,
    required int wordsCreated,
    required int recordsChanged,
    required int rowsSkipped,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fileName = Value(fileName),
       rowsRead = Value(rowsRead),
       wordsCreated = Value(wordsCreated),
       recordsChanged = Value(recordsChanged),
       rowsSkipped = Value(rowsSkipped);
  static Insertable<ImportBatche> custom({
    Expression<String>? id,
    Expression<String>? fileName,
    Expression<DateTime>? importedAt,
    Expression<int>? rowsRead,
    Expression<int>? wordsCreated,
    Expression<int>? recordsChanged,
    Expression<int>? rowsSkipped,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fileName != null) 'file_name': fileName,
      if (importedAt != null) 'imported_at': importedAt,
      if (rowsRead != null) 'rows_read': rowsRead,
      if (wordsCreated != null) 'words_created': wordsCreated,
      if (recordsChanged != null) 'records_changed': recordsChanged,
      if (rowsSkipped != null) 'rows_skipped': rowsSkipped,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportBatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? fileName,
    Value<DateTime>? importedAt,
    Value<int>? rowsRead,
    Value<int>? wordsCreated,
    Value<int>? recordsChanged,
    Value<int>? rowsSkipped,
    Value<int>? rowid,
  }) {
    return ImportBatchesCompanion(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      importedAt: importedAt ?? this.importedAt,
      rowsRead: rowsRead ?? this.rowsRead,
      wordsCreated: wordsCreated ?? this.wordsCreated,
      recordsChanged: recordsChanged ?? this.recordsChanged,
      rowsSkipped: rowsSkipped ?? this.rowsSkipped,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (rowsRead.present) {
      map['rows_read'] = Variable<int>(rowsRead.value);
    }
    if (wordsCreated.present) {
      map['words_created'] = Variable<int>(wordsCreated.value);
    }
    if (recordsChanged.present) {
      map['records_changed'] = Variable<int>(recordsChanged.value);
    }
    if (rowsSkipped.present) {
      map['rows_skipped'] = Variable<int>(rowsSkipped.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatchesCompanion(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('importedAt: $importedAt, ')
          ..write('rowsRead: $rowsRead, ')
          ..write('wordsCreated: $wordsCreated, ')
          ..write('recordsChanged: $recordsChanged, ')
          ..write('rowsSkipped: $rowsSkipped, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudySettingsTable extends StudySettings
    with TableInfo<$StudySettingsTable, StudySetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudySettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planModeMeta = const VerificationMeta(
    'planMode',
  );
  @override
  late final GeneratedColumn<String> planMode = GeneratedColumn<String>(
    'plan_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('time'),
  );
  static const VerificationMeta _dailyMinutesMeta = const VerificationMeta(
    'dailyMinutes',
  );
  @override
  late final GeneratedColumn<int> dailyMinutes = GeneratedColumn<int>(
    'daily_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(45),
  );
  static const VerificationMeta _wordMinutesMeta = const VerificationMeta(
    'wordMinutes',
  );
  @override
  late final GeneratedColumn<int> wordMinutes = GeneratedColumn<int>(
    'word_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _maxReviewsMeta = const VerificationMeta(
    'maxReviews',
  );
  @override
  late final GeneratedColumn<int> maxReviews = GeneratedColumn<int>(
    'max_reviews',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(50),
  );
  static const VerificationMeta _maxNewWordsMeta = const VerificationMeta(
    'maxNewWords',
  );
  @override
  late final GeneratedColumn<int> maxNewWords = GeneratedColumn<int>(
    'max_new_words',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _desiredRetentionMeta = const VerificationMeta(
    'desiredRetention',
  );
  @override
  late final GeneratedColumn<double> desiredRetention = GeneratedColumn<double>(
    'desired_retention',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.9),
  );
  static const VerificationMeta _maximumIntervalDaysMeta =
      const VerificationMeta('maximumIntervalDays');
  @override
  late final GeneratedColumn<int> maximumIntervalDays = GeneratedColumn<int>(
    'maximum_interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(365),
  );
  static const VerificationMeta _reviewEnabledMeta = const VerificationMeta(
    'reviewEnabled',
  );
  @override
  late final GeneratedColumn<bool> reviewEnabled = GeneratedColumn<bool>(
    'review_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("review_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _readingEnabledMeta = const VerificationMeta(
    'readingEnabled',
  );
  @override
  late final GeneratedColumn<bool> readingEnabled = GeneratedColumn<bool>(
    'reading_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reading_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _audioAccentMeta = const VerificationMeta(
    'audioAccent',
  );
  @override
  late final GeneratedColumn<String> audioAccent = GeneratedColumn<String>(
    'audio_accent',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('uk'),
  );
  static const VerificationMeta _newWordOrderMeta = const VerificationMeta(
    'newWordOrder',
  );
  @override
  late final GeneratedColumn<String> newWordOrder = GeneratedColumn<String>(
    'new_word_order',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('due_first'),
  );
  static const VerificationMeta _wordPlanModeMeta = const VerificationMeta(
    'wordPlanMode',
  );
  @override
  late final GeneratedColumn<String> wordPlanMode = GeneratedColumn<String>(
    'word_plan_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fixed'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planMode,
    dailyMinutes,
    wordMinutes,
    maxReviews,
    maxNewWords,
    desiredRetention,
    maximumIntervalDays,
    reviewEnabled,
    readingEnabled,
    audioAccent,
    newWordOrder,
    wordPlanMode,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudySetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_mode')) {
      context.handle(
        _planModeMeta,
        planMode.isAcceptableOrUnknown(data['plan_mode']!, _planModeMeta),
      );
    }
    if (data.containsKey('daily_minutes')) {
      context.handle(
        _dailyMinutesMeta,
        dailyMinutes.isAcceptableOrUnknown(
          data['daily_minutes']!,
          _dailyMinutesMeta,
        ),
      );
    }
    if (data.containsKey('word_minutes')) {
      context.handle(
        _wordMinutesMeta,
        wordMinutes.isAcceptableOrUnknown(
          data['word_minutes']!,
          _wordMinutesMeta,
        ),
      );
    }
    if (data.containsKey('max_reviews')) {
      context.handle(
        _maxReviewsMeta,
        maxReviews.isAcceptableOrUnknown(data['max_reviews']!, _maxReviewsMeta),
      );
    }
    if (data.containsKey('max_new_words')) {
      context.handle(
        _maxNewWordsMeta,
        maxNewWords.isAcceptableOrUnknown(
          data['max_new_words']!,
          _maxNewWordsMeta,
        ),
      );
    }
    if (data.containsKey('desired_retention')) {
      context.handle(
        _desiredRetentionMeta,
        desiredRetention.isAcceptableOrUnknown(
          data['desired_retention']!,
          _desiredRetentionMeta,
        ),
      );
    }
    if (data.containsKey('maximum_interval_days')) {
      context.handle(
        _maximumIntervalDaysMeta,
        maximumIntervalDays.isAcceptableOrUnknown(
          data['maximum_interval_days']!,
          _maximumIntervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('review_enabled')) {
      context.handle(
        _reviewEnabledMeta,
        reviewEnabled.isAcceptableOrUnknown(
          data['review_enabled']!,
          _reviewEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reading_enabled')) {
      context.handle(
        _readingEnabledMeta,
        readingEnabled.isAcceptableOrUnknown(
          data['reading_enabled']!,
          _readingEnabledMeta,
        ),
      );
    }
    if (data.containsKey('audio_accent')) {
      context.handle(
        _audioAccentMeta,
        audioAccent.isAcceptableOrUnknown(
          data['audio_accent']!,
          _audioAccentMeta,
        ),
      );
    }
    if (data.containsKey('new_word_order')) {
      context.handle(
        _newWordOrderMeta,
        newWordOrder.isAcceptableOrUnknown(
          data['new_word_order']!,
          _newWordOrderMeta,
        ),
      );
    }
    if (data.containsKey('word_plan_mode')) {
      context.handle(
        _wordPlanModeMeta,
        wordPlanMode.isAcceptableOrUnknown(
          data['word_plan_mode']!,
          _wordPlanModeMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudySetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudySetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_mode'],
      )!,
      dailyMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_minutes'],
      )!,
      wordMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_minutes'],
      )!,
      maxReviews: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_reviews'],
      )!,
      maxNewWords: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_new_words'],
      )!,
      desiredRetention: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}desired_retention'],
      )!,
      maximumIntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}maximum_interval_days'],
      )!,
      reviewEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}review_enabled'],
      )!,
      readingEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reading_enabled'],
      )!,
      audioAccent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_accent'],
      )!,
      newWordOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_word_order'],
      )!,
      wordPlanMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_plan_mode'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StudySettingsTable createAlias(String alias) {
    return $StudySettingsTable(attachedDatabase, alias);
  }
}

class StudySetting extends DataClass implements Insertable<StudySetting> {
  final int id;
  final String planMode;
  final int dailyMinutes;
  final int wordMinutes;
  final int maxReviews;
  final int maxNewWords;
  final double desiredRetention;
  final int maximumIntervalDays;
  final bool reviewEnabled;
  final bool readingEnabled;

  /// 发音偏好：uk 英音 / us 美音。
  final String audioAccent;

  /// 背词顺序：due_first 先旧后新 / random 随机混合 / ratio 按比例穿插。
  final String newWordOrder;

  /// 背词计划模式：fixed 每天一次排好并锁定（默认）；fsrs 保留当天短期复习动态取词。
  final String wordPlanMode;
  final DateTime updatedAt;
  const StudySetting({
    required this.id,
    required this.planMode,
    required this.dailyMinutes,
    required this.wordMinutes,
    required this.maxReviews,
    required this.maxNewWords,
    required this.desiredRetention,
    required this.maximumIntervalDays,
    required this.reviewEnabled,
    required this.readingEnabled,
    required this.audioAccent,
    required this.newWordOrder,
    required this.wordPlanMode,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['plan_mode'] = Variable<String>(planMode);
    map['daily_minutes'] = Variable<int>(dailyMinutes);
    map['word_minutes'] = Variable<int>(wordMinutes);
    map['max_reviews'] = Variable<int>(maxReviews);
    map['max_new_words'] = Variable<int>(maxNewWords);
    map['desired_retention'] = Variable<double>(desiredRetention);
    map['maximum_interval_days'] = Variable<int>(maximumIntervalDays);
    map['review_enabled'] = Variable<bool>(reviewEnabled);
    map['reading_enabled'] = Variable<bool>(readingEnabled);
    map['audio_accent'] = Variable<String>(audioAccent);
    map['new_word_order'] = Variable<String>(newWordOrder);
    map['word_plan_mode'] = Variable<String>(wordPlanMode);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StudySettingsCompanion toCompanion(bool nullToAbsent) {
    return StudySettingsCompanion(
      id: Value(id),
      planMode: Value(planMode),
      dailyMinutes: Value(dailyMinutes),
      wordMinutes: Value(wordMinutes),
      maxReviews: Value(maxReviews),
      maxNewWords: Value(maxNewWords),
      desiredRetention: Value(desiredRetention),
      maximumIntervalDays: Value(maximumIntervalDays),
      reviewEnabled: Value(reviewEnabled),
      readingEnabled: Value(readingEnabled),
      audioAccent: Value(audioAccent),
      newWordOrder: Value(newWordOrder),
      wordPlanMode: Value(wordPlanMode),
      updatedAt: Value(updatedAt),
    );
  }

  factory StudySetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudySetting(
      id: serializer.fromJson<int>(json['id']),
      planMode: serializer.fromJson<String>(json['planMode']),
      dailyMinutes: serializer.fromJson<int>(json['dailyMinutes']),
      wordMinutes: serializer.fromJson<int>(json['wordMinutes']),
      maxReviews: serializer.fromJson<int>(json['maxReviews']),
      maxNewWords: serializer.fromJson<int>(json['maxNewWords']),
      desiredRetention: serializer.fromJson<double>(json['desiredRetention']),
      maximumIntervalDays: serializer.fromJson<int>(
        json['maximumIntervalDays'],
      ),
      reviewEnabled: serializer.fromJson<bool>(json['reviewEnabled']),
      readingEnabled: serializer.fromJson<bool>(json['readingEnabled']),
      audioAccent: serializer.fromJson<String>(json['audioAccent']),
      newWordOrder: serializer.fromJson<String>(json['newWordOrder']),
      wordPlanMode: serializer.fromJson<String>(json['wordPlanMode']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'planMode': serializer.toJson<String>(planMode),
      'dailyMinutes': serializer.toJson<int>(dailyMinutes),
      'wordMinutes': serializer.toJson<int>(wordMinutes),
      'maxReviews': serializer.toJson<int>(maxReviews),
      'maxNewWords': serializer.toJson<int>(maxNewWords),
      'desiredRetention': serializer.toJson<double>(desiredRetention),
      'maximumIntervalDays': serializer.toJson<int>(maximumIntervalDays),
      'reviewEnabled': serializer.toJson<bool>(reviewEnabled),
      'readingEnabled': serializer.toJson<bool>(readingEnabled),
      'audioAccent': serializer.toJson<String>(audioAccent),
      'newWordOrder': serializer.toJson<String>(newWordOrder),
      'wordPlanMode': serializer.toJson<String>(wordPlanMode),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StudySetting copyWith({
    int? id,
    String? planMode,
    int? dailyMinutes,
    int? wordMinutes,
    int? maxReviews,
    int? maxNewWords,
    double? desiredRetention,
    int? maximumIntervalDays,
    bool? reviewEnabled,
    bool? readingEnabled,
    String? audioAccent,
    String? newWordOrder,
    String? wordPlanMode,
    DateTime? updatedAt,
  }) => StudySetting(
    id: id ?? this.id,
    planMode: planMode ?? this.planMode,
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    wordMinutes: wordMinutes ?? this.wordMinutes,
    maxReviews: maxReviews ?? this.maxReviews,
    maxNewWords: maxNewWords ?? this.maxNewWords,
    desiredRetention: desiredRetention ?? this.desiredRetention,
    maximumIntervalDays: maximumIntervalDays ?? this.maximumIntervalDays,
    reviewEnabled: reviewEnabled ?? this.reviewEnabled,
    readingEnabled: readingEnabled ?? this.readingEnabled,
    audioAccent: audioAccent ?? this.audioAccent,
    newWordOrder: newWordOrder ?? this.newWordOrder,
    wordPlanMode: wordPlanMode ?? this.wordPlanMode,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StudySetting copyWithCompanion(StudySettingsCompanion data) {
    return StudySetting(
      id: data.id.present ? data.id.value : this.id,
      planMode: data.planMode.present ? data.planMode.value : this.planMode,
      dailyMinutes: data.dailyMinutes.present
          ? data.dailyMinutes.value
          : this.dailyMinutes,
      wordMinutes: data.wordMinutes.present
          ? data.wordMinutes.value
          : this.wordMinutes,
      maxReviews: data.maxReviews.present
          ? data.maxReviews.value
          : this.maxReviews,
      maxNewWords: data.maxNewWords.present
          ? data.maxNewWords.value
          : this.maxNewWords,
      desiredRetention: data.desiredRetention.present
          ? data.desiredRetention.value
          : this.desiredRetention,
      maximumIntervalDays: data.maximumIntervalDays.present
          ? data.maximumIntervalDays.value
          : this.maximumIntervalDays,
      reviewEnabled: data.reviewEnabled.present
          ? data.reviewEnabled.value
          : this.reviewEnabled,
      readingEnabled: data.readingEnabled.present
          ? data.readingEnabled.value
          : this.readingEnabled,
      audioAccent: data.audioAccent.present
          ? data.audioAccent.value
          : this.audioAccent,
      newWordOrder: data.newWordOrder.present
          ? data.newWordOrder.value
          : this.newWordOrder,
      wordPlanMode: data.wordPlanMode.present
          ? data.wordPlanMode.value
          : this.wordPlanMode,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudySetting(')
          ..write('id: $id, ')
          ..write('planMode: $planMode, ')
          ..write('dailyMinutes: $dailyMinutes, ')
          ..write('wordMinutes: $wordMinutes, ')
          ..write('maxReviews: $maxReviews, ')
          ..write('maxNewWords: $maxNewWords, ')
          ..write('desiredRetention: $desiredRetention, ')
          ..write('maximumIntervalDays: $maximumIntervalDays, ')
          ..write('reviewEnabled: $reviewEnabled, ')
          ..write('readingEnabled: $readingEnabled, ')
          ..write('audioAccent: $audioAccent, ')
          ..write('newWordOrder: $newWordOrder, ')
          ..write('wordPlanMode: $wordPlanMode, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    planMode,
    dailyMinutes,
    wordMinutes,
    maxReviews,
    maxNewWords,
    desiredRetention,
    maximumIntervalDays,
    reviewEnabled,
    readingEnabled,
    audioAccent,
    newWordOrder,
    wordPlanMode,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudySetting &&
          other.id == this.id &&
          other.planMode == this.planMode &&
          other.dailyMinutes == this.dailyMinutes &&
          other.wordMinutes == this.wordMinutes &&
          other.maxReviews == this.maxReviews &&
          other.maxNewWords == this.maxNewWords &&
          other.desiredRetention == this.desiredRetention &&
          other.maximumIntervalDays == this.maximumIntervalDays &&
          other.reviewEnabled == this.reviewEnabled &&
          other.readingEnabled == this.readingEnabled &&
          other.audioAccent == this.audioAccent &&
          other.newWordOrder == this.newWordOrder &&
          other.wordPlanMode == this.wordPlanMode &&
          other.updatedAt == this.updatedAt);
}

class StudySettingsCompanion extends UpdateCompanion<StudySetting> {
  final Value<int> id;
  final Value<String> planMode;
  final Value<int> dailyMinutes;
  final Value<int> wordMinutes;
  final Value<int> maxReviews;
  final Value<int> maxNewWords;
  final Value<double> desiredRetention;
  final Value<int> maximumIntervalDays;
  final Value<bool> reviewEnabled;
  final Value<bool> readingEnabled;
  final Value<String> audioAccent;
  final Value<String> newWordOrder;
  final Value<String> wordPlanMode;
  final Value<DateTime> updatedAt;
  const StudySettingsCompanion({
    this.id = const Value.absent(),
    this.planMode = const Value.absent(),
    this.dailyMinutes = const Value.absent(),
    this.wordMinutes = const Value.absent(),
    this.maxReviews = const Value.absent(),
    this.maxNewWords = const Value.absent(),
    this.desiredRetention = const Value.absent(),
    this.maximumIntervalDays = const Value.absent(),
    this.reviewEnabled = const Value.absent(),
    this.readingEnabled = const Value.absent(),
    this.audioAccent = const Value.absent(),
    this.newWordOrder = const Value.absent(),
    this.wordPlanMode = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  StudySettingsCompanion.insert({
    this.id = const Value.absent(),
    this.planMode = const Value.absent(),
    this.dailyMinutes = const Value.absent(),
    this.wordMinutes = const Value.absent(),
    this.maxReviews = const Value.absent(),
    this.maxNewWords = const Value.absent(),
    this.desiredRetention = const Value.absent(),
    this.maximumIntervalDays = const Value.absent(),
    this.reviewEnabled = const Value.absent(),
    this.readingEnabled = const Value.absent(),
    this.audioAccent = const Value.absent(),
    this.newWordOrder = const Value.absent(),
    this.wordPlanMode = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<StudySetting> custom({
    Expression<int>? id,
    Expression<String>? planMode,
    Expression<int>? dailyMinutes,
    Expression<int>? wordMinutes,
    Expression<int>? maxReviews,
    Expression<int>? maxNewWords,
    Expression<double>? desiredRetention,
    Expression<int>? maximumIntervalDays,
    Expression<bool>? reviewEnabled,
    Expression<bool>? readingEnabled,
    Expression<String>? audioAccent,
    Expression<String>? newWordOrder,
    Expression<String>? wordPlanMode,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planMode != null) 'plan_mode': planMode,
      if (dailyMinutes != null) 'daily_minutes': dailyMinutes,
      if (wordMinutes != null) 'word_minutes': wordMinutes,
      if (maxReviews != null) 'max_reviews': maxReviews,
      if (maxNewWords != null) 'max_new_words': maxNewWords,
      if (desiredRetention != null) 'desired_retention': desiredRetention,
      if (maximumIntervalDays != null)
        'maximum_interval_days': maximumIntervalDays,
      if (reviewEnabled != null) 'review_enabled': reviewEnabled,
      if (readingEnabled != null) 'reading_enabled': readingEnabled,
      if (audioAccent != null) 'audio_accent': audioAccent,
      if (newWordOrder != null) 'new_word_order': newWordOrder,
      if (wordPlanMode != null) 'word_plan_mode': wordPlanMode,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  StudySettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? planMode,
    Value<int>? dailyMinutes,
    Value<int>? wordMinutes,
    Value<int>? maxReviews,
    Value<int>? maxNewWords,
    Value<double>? desiredRetention,
    Value<int>? maximumIntervalDays,
    Value<bool>? reviewEnabled,
    Value<bool>? readingEnabled,
    Value<String>? audioAccent,
    Value<String>? newWordOrder,
    Value<String>? wordPlanMode,
    Value<DateTime>? updatedAt,
  }) {
    return StudySettingsCompanion(
      id: id ?? this.id,
      planMode: planMode ?? this.planMode,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      wordMinutes: wordMinutes ?? this.wordMinutes,
      maxReviews: maxReviews ?? this.maxReviews,
      maxNewWords: maxNewWords ?? this.maxNewWords,
      desiredRetention: desiredRetention ?? this.desiredRetention,
      maximumIntervalDays: maximumIntervalDays ?? this.maximumIntervalDays,
      reviewEnabled: reviewEnabled ?? this.reviewEnabled,
      readingEnabled: readingEnabled ?? this.readingEnabled,
      audioAccent: audioAccent ?? this.audioAccent,
      newWordOrder: newWordOrder ?? this.newWordOrder,
      wordPlanMode: wordPlanMode ?? this.wordPlanMode,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planMode.present) {
      map['plan_mode'] = Variable<String>(planMode.value);
    }
    if (dailyMinutes.present) {
      map['daily_minutes'] = Variable<int>(dailyMinutes.value);
    }
    if (wordMinutes.present) {
      map['word_minutes'] = Variable<int>(wordMinutes.value);
    }
    if (maxReviews.present) {
      map['max_reviews'] = Variable<int>(maxReviews.value);
    }
    if (maxNewWords.present) {
      map['max_new_words'] = Variable<int>(maxNewWords.value);
    }
    if (desiredRetention.present) {
      map['desired_retention'] = Variable<double>(desiredRetention.value);
    }
    if (maximumIntervalDays.present) {
      map['maximum_interval_days'] = Variable<int>(maximumIntervalDays.value);
    }
    if (reviewEnabled.present) {
      map['review_enabled'] = Variable<bool>(reviewEnabled.value);
    }
    if (readingEnabled.present) {
      map['reading_enabled'] = Variable<bool>(readingEnabled.value);
    }
    if (audioAccent.present) {
      map['audio_accent'] = Variable<String>(audioAccent.value);
    }
    if (newWordOrder.present) {
      map['new_word_order'] = Variable<String>(newWordOrder.value);
    }
    if (wordPlanMode.present) {
      map['word_plan_mode'] = Variable<String>(wordPlanMode.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudySettingsCompanion(')
          ..write('id: $id, ')
          ..write('planMode: $planMode, ')
          ..write('dailyMinutes: $dailyMinutes, ')
          ..write('wordMinutes: $wordMinutes, ')
          ..write('maxReviews: $maxReviews, ')
          ..write('maxNewWords: $maxNewWords, ')
          ..write('desiredRetention: $desiredRetention, ')
          ..write('maximumIntervalDays: $maximumIntervalDays, ')
          ..write('reviewEnabled: $reviewEnabled, ')
          ..write('readingEnabled: $readingEnabled, ')
          ..write('audioAccent: $audioAccent, ')
          ..write('newWordOrder: $newWordOrder, ')
          ..write('wordPlanMode: $wordPlanMode, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ArticlesTable extends Articles with TableInfo<$ArticlesTable, Article> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArticlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseTypeMeta = const VerificationMeta(
    'exerciseType',
  );
  @override
  late final GeneratedColumn<String> exerciseType = GeneratedColumn<String>(
    'exercise_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('reading'),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('AI 原创'),
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
    'word_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _generatedByMeta = const VerificationMeta(
    'generatedBy',
  );
  @override
  late final GeneratedColumn<String> generatedBy = GeneratedColumn<String>(
    'generated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _validatedMeta = const VerificationMeta(
    'validated',
  );
  @override
  late final GeneratedColumn<bool> validated = GeneratedColumn<bool>(
    'validated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("validated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    body,
    exerciseType,
    level,
    instructions,
    sourceName,
    sourceUrl,
    wordCount,
    generatedBy,
    validated,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'articles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Article> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('exercise_type')) {
      context.handle(
        _exerciseTypeMeta,
        exerciseType.isAcceptableOrUnknown(
          data['exercise_type']!,
          _exerciseTypeMeta,
        ),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    }
    if (data.containsKey('generated_by')) {
      context.handle(
        _generatedByMeta,
        generatedBy.isAcceptableOrUnknown(
          data['generated_by']!,
          _generatedByMeta,
        ),
      );
    }
    if (data.containsKey('validated')) {
      context.handle(
        _validatedMeta,
        validated.isAcceptableOrUnknown(data['validated']!, _validatedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Article map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Article(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      exerciseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_type'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_count'],
      )!,
      generatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}generated_by'],
      )!,
      validated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}validated'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ArticlesTable createAlias(String alias) {
    return $ArticlesTable(attachedDatabase, alias);
  }
}

class Article extends DataClass implements Insertable<Article> {
  final String id;
  final String title;
  final String body;

  /// 题型：reading 阅读理解 / cloze 完形填空 / newtype 新题型（七选五）。
  final String exerciseType;

  /// 生成时选择的学习难度（cet4/cet6/english2/english1）；旧文章为空。
  final String level;
  final String instructions;
  final String sourceName;
  final String sourceUrl;
  final int wordCount;
  final String generatedBy;
  final bool validated;
  final DateTime? updatedAt;
  final DateTime createdAt;
  const Article({
    required this.id,
    required this.title,
    required this.body,
    required this.exerciseType,
    required this.level,
    required this.instructions,
    required this.sourceName,
    required this.sourceUrl,
    required this.wordCount,
    required this.generatedBy,
    required this.validated,
    this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['exercise_type'] = Variable<String>(exerciseType);
    map['level'] = Variable<String>(level);
    map['instructions'] = Variable<String>(instructions);
    map['source_name'] = Variable<String>(sourceName);
    map['source_url'] = Variable<String>(sourceUrl);
    map['word_count'] = Variable<int>(wordCount);
    map['generated_by'] = Variable<String>(generatedBy);
    map['validated'] = Variable<bool>(validated);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ArticlesCompanion toCompanion(bool nullToAbsent) {
    return ArticlesCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      exerciseType: Value(exerciseType),
      level: Value(level),
      instructions: Value(instructions),
      sourceName: Value(sourceName),
      sourceUrl: Value(sourceUrl),
      wordCount: Value(wordCount),
      generatedBy: Value(generatedBy),
      validated: Value(validated),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory Article.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Article(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      exerciseType: serializer.fromJson<String>(json['exerciseType']),
      level: serializer.fromJson<String>(json['level']),
      instructions: serializer.fromJson<String>(json['instructions']),
      sourceName: serializer.fromJson<String>(json['sourceName']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      generatedBy: serializer.fromJson<String>(json['generatedBy']),
      validated: serializer.fromJson<bool>(json['validated']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'exerciseType': serializer.toJson<String>(exerciseType),
      'level': serializer.toJson<String>(level),
      'instructions': serializer.toJson<String>(instructions),
      'sourceName': serializer.toJson<String>(sourceName),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'wordCount': serializer.toJson<int>(wordCount),
      'generatedBy': serializer.toJson<String>(generatedBy),
      'validated': serializer.toJson<bool>(validated),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Article copyWith({
    String? id,
    String? title,
    String? body,
    String? exerciseType,
    String? level,
    String? instructions,
    String? sourceName,
    String? sourceUrl,
    int? wordCount,
    String? generatedBy,
    bool? validated,
    Value<DateTime?> updatedAt = const Value.absent(),
    DateTime? createdAt,
  }) => Article(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    exerciseType: exerciseType ?? this.exerciseType,
    level: level ?? this.level,
    instructions: instructions ?? this.instructions,
    sourceName: sourceName ?? this.sourceName,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    wordCount: wordCount ?? this.wordCount,
    generatedBy: generatedBy ?? this.generatedBy,
    validated: validated ?? this.validated,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  Article copyWithCompanion(ArticlesCompanion data) {
    return Article(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      exerciseType: data.exerciseType.present
          ? data.exerciseType.value
          : this.exerciseType,
      level: data.level.present ? data.level.value : this.level,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      generatedBy: data.generatedBy.present
          ? data.generatedBy.value
          : this.generatedBy,
      validated: data.validated.present ? data.validated.value : this.validated,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Article(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('level: $level, ')
          ..write('instructions: $instructions, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('wordCount: $wordCount, ')
          ..write('generatedBy: $generatedBy, ')
          ..write('validated: $validated, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    body,
    exerciseType,
    level,
    instructions,
    sourceName,
    sourceUrl,
    wordCount,
    generatedBy,
    validated,
    updatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Article &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.exerciseType == this.exerciseType &&
          other.level == this.level &&
          other.instructions == this.instructions &&
          other.sourceName == this.sourceName &&
          other.sourceUrl == this.sourceUrl &&
          other.wordCount == this.wordCount &&
          other.generatedBy == this.generatedBy &&
          other.validated == this.validated &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class ArticlesCompanion extends UpdateCompanion<Article> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> body;
  final Value<String> exerciseType;
  final Value<String> level;
  final Value<String> instructions;
  final Value<String> sourceName;
  final Value<String> sourceUrl;
  final Value<int> wordCount;
  final Value<String> generatedBy;
  final Value<bool> validated;
  final Value<DateTime?> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ArticlesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.exerciseType = const Value.absent(),
    this.level = const Value.absent(),
    this.instructions = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.generatedBy = const Value.absent(),
    this.validated = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArticlesCompanion.insert({
    required String id,
    required String title,
    required String body,
    this.exerciseType = const Value.absent(),
    this.level = const Value.absent(),
    this.instructions = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.generatedBy = const Value.absent(),
    this.validated = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       body = Value(body);
  static Insertable<Article> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? exerciseType,
    Expression<String>? level,
    Expression<String>? instructions,
    Expression<String>? sourceName,
    Expression<String>? sourceUrl,
    Expression<int>? wordCount,
    Expression<String>? generatedBy,
    Expression<bool>? validated,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (exerciseType != null) 'exercise_type': exerciseType,
      if (level != null) 'level': level,
      if (instructions != null) 'instructions': instructions,
      if (sourceName != null) 'source_name': sourceName,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (wordCount != null) 'word_count': wordCount,
      if (generatedBy != null) 'generated_by': generatedBy,
      if (validated != null) 'validated': validated,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArticlesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? body,
    Value<String>? exerciseType,
    Value<String>? level,
    Value<String>? instructions,
    Value<String>? sourceName,
    Value<String>? sourceUrl,
    Value<int>? wordCount,
    Value<String>? generatedBy,
    Value<bool>? validated,
    Value<DateTime?>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ArticlesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      exerciseType: exerciseType ?? this.exerciseType,
      level: level ?? this.level,
      instructions: instructions ?? this.instructions,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      wordCount: wordCount ?? this.wordCount,
      generatedBy: generatedBy ?? this.generatedBy,
      validated: validated ?? this.validated,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (exerciseType.present) {
      map['exercise_type'] = Variable<String>(exerciseType.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (generatedBy.present) {
      map['generated_by'] = Variable<String>(generatedBy.value);
    }
    if (validated.present) {
      map['validated'] = Variable<bool>(validated.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArticlesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('level: $level, ')
          ..write('instructions: $instructions, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('wordCount: $wordCount, ')
          ..write('generatedBy: $generatedBy, ')
          ..write('validated: $validated, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArticleQuestionsTable extends ArticleQuestions
    with TableInfo<$ArticleQuestionsTable, ArticleQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArticleQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _articleIdMeta = const VerificationMeta(
    'articleId',
  );
  @override
  late final GeneratedColumn<String> articleId = GeneratedColumn<String>(
    'article_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES articles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stemMeta = const VerificationMeta('stem');
  @override
  late final GeneratedColumn<String> stem = GeneratedColumn<String>(
    'stem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionAMeta = const VerificationMeta(
    'optionA',
  );
  @override
  late final GeneratedColumn<String> optionA = GeneratedColumn<String>(
    'option_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionBMeta = const VerificationMeta(
    'optionB',
  );
  @override
  late final GeneratedColumn<String> optionB = GeneratedColumn<String>(
    'option_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionCMeta = const VerificationMeta(
    'optionC',
  );
  @override
  late final GeneratedColumn<String> optionC = GeneratedColumn<String>(
    'option_c',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionDMeta = const VerificationMeta(
    'optionD',
  );
  @override
  late final GeneratedColumn<String> optionD = GeneratedColumn<String>(
    'option_d',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerIndexMeta = const VerificationMeta(
    'answerIndex',
  );
  @override
  late final GeneratedColumn<int> answerIndex = GeneratedColumn<int>(
    'answer_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _evidenceMeta = const VerificationMeta(
    'evidence',
  );
  @override
  late final GeneratedColumn<String> evidence = GeneratedColumn<String>(
    'evidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    articleId,
    orderIndex,
    type,
    stem,
    optionA,
    optionB,
    optionC,
    optionD,
    answerIndex,
    evidence,
    explanation,
    optionsJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'article_questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArticleQuestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('article_id')) {
      context.handle(
        _articleIdMeta,
        articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_articleIdMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('stem')) {
      context.handle(
        _stemMeta,
        stem.isAcceptableOrUnknown(data['stem']!, _stemMeta),
      );
    } else if (isInserting) {
      context.missing(_stemMeta);
    }
    if (data.containsKey('option_a')) {
      context.handle(
        _optionAMeta,
        optionA.isAcceptableOrUnknown(data['option_a']!, _optionAMeta),
      );
    } else if (isInserting) {
      context.missing(_optionAMeta);
    }
    if (data.containsKey('option_b')) {
      context.handle(
        _optionBMeta,
        optionB.isAcceptableOrUnknown(data['option_b']!, _optionBMeta),
      );
    } else if (isInserting) {
      context.missing(_optionBMeta);
    }
    if (data.containsKey('option_c')) {
      context.handle(
        _optionCMeta,
        optionC.isAcceptableOrUnknown(data['option_c']!, _optionCMeta),
      );
    } else if (isInserting) {
      context.missing(_optionCMeta);
    }
    if (data.containsKey('option_d')) {
      context.handle(
        _optionDMeta,
        optionD.isAcceptableOrUnknown(data['option_d']!, _optionDMeta),
      );
    } else if (isInserting) {
      context.missing(_optionDMeta);
    }
    if (data.containsKey('answer_index')) {
      context.handle(
        _answerIndexMeta,
        answerIndex.isAcceptableOrUnknown(
          data['answer_index']!,
          _answerIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_answerIndexMeta);
    }
    if (data.containsKey('evidence')) {
      context.handle(
        _evidenceMeta,
        evidence.isAcceptableOrUnknown(data['evidence']!, _evidenceMeta),
      );
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ArticleQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArticleQuestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      articleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_id'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      stem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stem'],
      )!,
      optionA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_a'],
      )!,
      optionB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_b'],
      )!,
      optionC: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_c'],
      )!,
      optionD: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_d'],
      )!,
      answerIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answer_index'],
      )!,
      evidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}evidence'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
    );
  }

  @override
  $ArticleQuestionsTable createAlias(String alias) {
    return $ArticleQuestionsTable(attachedDatabase, alias);
  }
}

class ArticleQuestion extends DataClass implements Insertable<ArticleQuestion> {
  final String id;
  final String articleId;
  final int orderIndex;
  final String type;
  final String stem;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final int answerIndex;
  final String evidence;
  final String explanation;

  /// 选项超过 4 个时（如七选五的 A–G）存在这里，JSON 数组。
  final String? optionsJson;
  final DateTime? createdAt;
  const ArticleQuestion({
    required this.id,
    required this.articleId,
    required this.orderIndex,
    required this.type,
    required this.stem,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.answerIndex,
    required this.evidence,
    required this.explanation,
    this.optionsJson,
    this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['article_id'] = Variable<String>(articleId);
    map['order_index'] = Variable<int>(orderIndex);
    map['type'] = Variable<String>(type);
    map['stem'] = Variable<String>(stem);
    map['option_a'] = Variable<String>(optionA);
    map['option_b'] = Variable<String>(optionB);
    map['option_c'] = Variable<String>(optionC);
    map['option_d'] = Variable<String>(optionD);
    map['answer_index'] = Variable<int>(answerIndex);
    map['evidence'] = Variable<String>(evidence);
    map['explanation'] = Variable<String>(explanation);
    if (!nullToAbsent || optionsJson != null) {
      map['options_json'] = Variable<String>(optionsJson);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    return map;
  }

  ArticleQuestionsCompanion toCompanion(bool nullToAbsent) {
    return ArticleQuestionsCompanion(
      id: Value(id),
      articleId: Value(articleId),
      orderIndex: Value(orderIndex),
      type: Value(type),
      stem: Value(stem),
      optionA: Value(optionA),
      optionB: Value(optionB),
      optionC: Value(optionC),
      optionD: Value(optionD),
      answerIndex: Value(answerIndex),
      evidence: Value(evidence),
      explanation: Value(explanation),
      optionsJson: optionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(optionsJson),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
    );
  }

  factory ArticleQuestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArticleQuestion(
      id: serializer.fromJson<String>(json['id']),
      articleId: serializer.fromJson<String>(json['articleId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      type: serializer.fromJson<String>(json['type']),
      stem: serializer.fromJson<String>(json['stem']),
      optionA: serializer.fromJson<String>(json['optionA']),
      optionB: serializer.fromJson<String>(json['optionB']),
      optionC: serializer.fromJson<String>(json['optionC']),
      optionD: serializer.fromJson<String>(json['optionD']),
      answerIndex: serializer.fromJson<int>(json['answerIndex']),
      evidence: serializer.fromJson<String>(json['evidence']),
      explanation: serializer.fromJson<String>(json['explanation']),
      optionsJson: serializer.fromJson<String?>(json['optionsJson']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'articleId': serializer.toJson<String>(articleId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'type': serializer.toJson<String>(type),
      'stem': serializer.toJson<String>(stem),
      'optionA': serializer.toJson<String>(optionA),
      'optionB': serializer.toJson<String>(optionB),
      'optionC': serializer.toJson<String>(optionC),
      'optionD': serializer.toJson<String>(optionD),
      'answerIndex': serializer.toJson<int>(answerIndex),
      'evidence': serializer.toJson<String>(evidence),
      'explanation': serializer.toJson<String>(explanation),
      'optionsJson': serializer.toJson<String?>(optionsJson),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
    };
  }

  ArticleQuestion copyWith({
    String? id,
    String? articleId,
    int? orderIndex,
    String? type,
    String? stem,
    String? optionA,
    String? optionB,
    String? optionC,
    String? optionD,
    int? answerIndex,
    String? evidence,
    String? explanation,
    Value<String?> optionsJson = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
  }) => ArticleQuestion(
    id: id ?? this.id,
    articleId: articleId ?? this.articleId,
    orderIndex: orderIndex ?? this.orderIndex,
    type: type ?? this.type,
    stem: stem ?? this.stem,
    optionA: optionA ?? this.optionA,
    optionB: optionB ?? this.optionB,
    optionC: optionC ?? this.optionC,
    optionD: optionD ?? this.optionD,
    answerIndex: answerIndex ?? this.answerIndex,
    evidence: evidence ?? this.evidence,
    explanation: explanation ?? this.explanation,
    optionsJson: optionsJson.present ? optionsJson.value : this.optionsJson,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
  );
  ArticleQuestion copyWithCompanion(ArticleQuestionsCompanion data) {
    return ArticleQuestion(
      id: data.id.present ? data.id.value : this.id,
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      type: data.type.present ? data.type.value : this.type,
      stem: data.stem.present ? data.stem.value : this.stem,
      optionA: data.optionA.present ? data.optionA.value : this.optionA,
      optionB: data.optionB.present ? data.optionB.value : this.optionB,
      optionC: data.optionC.present ? data.optionC.value : this.optionC,
      optionD: data.optionD.present ? data.optionD.value : this.optionD,
      answerIndex: data.answerIndex.present
          ? data.answerIndex.value
          : this.answerIndex,
      evidence: data.evidence.present ? data.evidence.value : this.evidence,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArticleQuestion(')
          ..write('id: $id, ')
          ..write('articleId: $articleId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('type: $type, ')
          ..write('stem: $stem, ')
          ..write('optionA: $optionA, ')
          ..write('optionB: $optionB, ')
          ..write('optionC: $optionC, ')
          ..write('optionD: $optionD, ')
          ..write('answerIndex: $answerIndex, ')
          ..write('evidence: $evidence, ')
          ..write('explanation: $explanation, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    articleId,
    orderIndex,
    type,
    stem,
    optionA,
    optionB,
    optionC,
    optionD,
    answerIndex,
    evidence,
    explanation,
    optionsJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArticleQuestion &&
          other.id == this.id &&
          other.articleId == this.articleId &&
          other.orderIndex == this.orderIndex &&
          other.type == this.type &&
          other.stem == this.stem &&
          other.optionA == this.optionA &&
          other.optionB == this.optionB &&
          other.optionC == this.optionC &&
          other.optionD == this.optionD &&
          other.answerIndex == this.answerIndex &&
          other.evidence == this.evidence &&
          other.explanation == this.explanation &&
          other.optionsJson == this.optionsJson &&
          other.createdAt == this.createdAt);
}

class ArticleQuestionsCompanion extends UpdateCompanion<ArticleQuestion> {
  final Value<String> id;
  final Value<String> articleId;
  final Value<int> orderIndex;
  final Value<String> type;
  final Value<String> stem;
  final Value<String> optionA;
  final Value<String> optionB;
  final Value<String> optionC;
  final Value<String> optionD;
  final Value<int> answerIndex;
  final Value<String> evidence;
  final Value<String> explanation;
  final Value<String?> optionsJson;
  final Value<DateTime?> createdAt;
  final Value<int> rowid;
  const ArticleQuestionsCompanion({
    this.id = const Value.absent(),
    this.articleId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.type = const Value.absent(),
    this.stem = const Value.absent(),
    this.optionA = const Value.absent(),
    this.optionB = const Value.absent(),
    this.optionC = const Value.absent(),
    this.optionD = const Value.absent(),
    this.answerIndex = const Value.absent(),
    this.evidence = const Value.absent(),
    this.explanation = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArticleQuestionsCompanion.insert({
    required String id,
    required String articleId,
    required int orderIndex,
    this.type = const Value.absent(),
    required String stem,
    required String optionA,
    required String optionB,
    required String optionC,
    required String optionD,
    required int answerIndex,
    this.evidence = const Value.absent(),
    this.explanation = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       articleId = Value(articleId),
       orderIndex = Value(orderIndex),
       stem = Value(stem),
       optionA = Value(optionA),
       optionB = Value(optionB),
       optionC = Value(optionC),
       optionD = Value(optionD),
       answerIndex = Value(answerIndex);
  static Insertable<ArticleQuestion> custom({
    Expression<String>? id,
    Expression<String>? articleId,
    Expression<int>? orderIndex,
    Expression<String>? type,
    Expression<String>? stem,
    Expression<String>? optionA,
    Expression<String>? optionB,
    Expression<String>? optionC,
    Expression<String>? optionD,
    Expression<int>? answerIndex,
    Expression<String>? evidence,
    Expression<String>? explanation,
    Expression<String>? optionsJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (articleId != null) 'article_id': articleId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (type != null) 'type': type,
      if (stem != null) 'stem': stem,
      if (optionA != null) 'option_a': optionA,
      if (optionB != null) 'option_b': optionB,
      if (optionC != null) 'option_c': optionC,
      if (optionD != null) 'option_d': optionD,
      if (answerIndex != null) 'answer_index': answerIndex,
      if (evidence != null) 'evidence': evidence,
      if (explanation != null) 'explanation': explanation,
      if (optionsJson != null) 'options_json': optionsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArticleQuestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? articleId,
    Value<int>? orderIndex,
    Value<String>? type,
    Value<String>? stem,
    Value<String>? optionA,
    Value<String>? optionB,
    Value<String>? optionC,
    Value<String>? optionD,
    Value<int>? answerIndex,
    Value<String>? evidence,
    Value<String>? explanation,
    Value<String?>? optionsJson,
    Value<DateTime?>? createdAt,
    Value<int>? rowid,
  }) {
    return ArticleQuestionsCompanion(
      id: id ?? this.id,
      articleId: articleId ?? this.articleId,
      orderIndex: orderIndex ?? this.orderIndex,
      type: type ?? this.type,
      stem: stem ?? this.stem,
      optionA: optionA ?? this.optionA,
      optionB: optionB ?? this.optionB,
      optionC: optionC ?? this.optionC,
      optionD: optionD ?? this.optionD,
      answerIndex: answerIndex ?? this.answerIndex,
      evidence: evidence ?? this.evidence,
      explanation: explanation ?? this.explanation,
      optionsJson: optionsJson ?? this.optionsJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (articleId.present) {
      map['article_id'] = Variable<String>(articleId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (stem.present) {
      map['stem'] = Variable<String>(stem.value);
    }
    if (optionA.present) {
      map['option_a'] = Variable<String>(optionA.value);
    }
    if (optionB.present) {
      map['option_b'] = Variable<String>(optionB.value);
    }
    if (optionC.present) {
      map['option_c'] = Variable<String>(optionC.value);
    }
    if (optionD.present) {
      map['option_d'] = Variable<String>(optionD.value);
    }
    if (answerIndex.present) {
      map['answer_index'] = Variable<int>(answerIndex.value);
    }
    if (evidence.present) {
      map['evidence'] = Variable<String>(evidence.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArticleQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('articleId: $articleId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('type: $type, ')
          ..write('stem: $stem, ')
          ..write('optionA: $optionA, ')
          ..write('optionB: $optionB, ')
          ..write('optionC: $optionC, ')
          ..write('optionD: $optionD, ')
          ..write('answerIndex: $answerIndex, ')
          ..write('evidence: $evidence, ')
          ..write('explanation: $explanation, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingAttemptsTable extends ReadingAttempts
    with TableInfo<$ReadingAttemptsTable, ReadingAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _articleIdMeta = const VerificationMeta(
    'articleId',
  );
  @override
  late final GeneratedColumn<String> articleId = GeneratedColumn<String>(
    'article_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES articles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _answersJsonMeta = const VerificationMeta(
    'answersJson',
  );
  @override
  late final GeneratedColumn<String> answersJson = GeneratedColumn<String>(
    'answers_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalCountMeta = const VerificationMeta(
    'totalCount',
  );
  @override
  late final GeneratedColumn<int> totalCount = GeneratedColumn<int>(
    'total_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    articleId,
    answersJson,
    correctCount,
    totalCount,
    durationMs,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('article_id')) {
      context.handle(
        _articleIdMeta,
        articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_articleIdMeta);
    }
    if (data.containsKey('answers_json')) {
      context.handle(
        _answersJsonMeta,
        answersJson.isAcceptableOrUnknown(
          data['answers_json']!,
          _answersJsonMeta,
        ),
      );
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    }
    if (data.containsKey('total_count')) {
      context.handle(
        _totalCountMeta,
        totalCount.isAcceptableOrUnknown(data['total_count']!, _totalCountMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      articleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_id'],
      )!,
      answersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answers_json'],
      )!,
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      )!,
      totalCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_count'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ReadingAttemptsTable createAlias(String alias) {
    return $ReadingAttemptsTable(attachedDatabase, alias);
  }
}

class ReadingAttempt extends DataClass implements Insertable<ReadingAttempt> {
  final String id;
  final String articleId;
  final String answersJson;
  final int correctCount;
  final int totalCount;
  final int? durationMs;
  final DateTime createdAt;
  const ReadingAttempt({
    required this.id,
    required this.articleId,
    required this.answersJson,
    required this.correctCount,
    required this.totalCount,
    this.durationMs,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['article_id'] = Variable<String>(articleId);
    map['answers_json'] = Variable<String>(answersJson);
    map['correct_count'] = Variable<int>(correctCount);
    map['total_count'] = Variable<int>(totalCount);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ReadingAttemptsCompanion toCompanion(bool nullToAbsent) {
    return ReadingAttemptsCompanion(
      id: Value(id),
      articleId: Value(articleId),
      answersJson: Value(answersJson),
      correctCount: Value(correctCount),
      totalCount: Value(totalCount),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      createdAt: Value(createdAt),
    );
  }

  factory ReadingAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingAttempt(
      id: serializer.fromJson<String>(json['id']),
      articleId: serializer.fromJson<String>(json['articleId']),
      answersJson: serializer.fromJson<String>(json['answersJson']),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      totalCount: serializer.fromJson<int>(json['totalCount']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'articleId': serializer.toJson<String>(articleId),
      'answersJson': serializer.toJson<String>(answersJson),
      'correctCount': serializer.toJson<int>(correctCount),
      'totalCount': serializer.toJson<int>(totalCount),
      'durationMs': serializer.toJson<int?>(durationMs),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ReadingAttempt copyWith({
    String? id,
    String? articleId,
    String? answersJson,
    int? correctCount,
    int? totalCount,
    Value<int?> durationMs = const Value.absent(),
    DateTime? createdAt,
  }) => ReadingAttempt(
    id: id ?? this.id,
    articleId: articleId ?? this.articleId,
    answersJson: answersJson ?? this.answersJson,
    correctCount: correctCount ?? this.correctCount,
    totalCount: totalCount ?? this.totalCount,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    createdAt: createdAt ?? this.createdAt,
  );
  ReadingAttempt copyWithCompanion(ReadingAttemptsCompanion data) {
    return ReadingAttempt(
      id: data.id.present ? data.id.value : this.id,
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
      answersJson: data.answersJson.present
          ? data.answersJson.value
          : this.answersJson,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      totalCount: data.totalCount.present
          ? data.totalCount.value
          : this.totalCount,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingAttempt(')
          ..write('id: $id, ')
          ..write('articleId: $articleId, ')
          ..write('answersJson: $answersJson, ')
          ..write('correctCount: $correctCount, ')
          ..write('totalCount: $totalCount, ')
          ..write('durationMs: $durationMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    articleId,
    answersJson,
    correctCount,
    totalCount,
    durationMs,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingAttempt &&
          other.id == this.id &&
          other.articleId == this.articleId &&
          other.answersJson == this.answersJson &&
          other.correctCount == this.correctCount &&
          other.totalCount == this.totalCount &&
          other.durationMs == this.durationMs &&
          other.createdAt == this.createdAt);
}

class ReadingAttemptsCompanion extends UpdateCompanion<ReadingAttempt> {
  final Value<String> id;
  final Value<String> articleId;
  final Value<String> answersJson;
  final Value<int> correctCount;
  final Value<int> totalCount;
  final Value<int?> durationMs;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ReadingAttemptsCompanion({
    this.id = const Value.absent(),
    this.articleId = const Value.absent(),
    this.answersJson = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.totalCount = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingAttemptsCompanion.insert({
    required String id,
    required String articleId,
    this.answersJson = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.totalCount = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       articleId = Value(articleId);
  static Insertable<ReadingAttempt> custom({
    Expression<String>? id,
    Expression<String>? articleId,
    Expression<String>? answersJson,
    Expression<int>? correctCount,
    Expression<int>? totalCount,
    Expression<int>? durationMs,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (articleId != null) 'article_id': articleId,
      if (answersJson != null) 'answers_json': answersJson,
      if (correctCount != null) 'correct_count': correctCount,
      if (totalCount != null) 'total_count': totalCount,
      if (durationMs != null) 'duration_ms': durationMs,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingAttemptsCompanion copyWith({
    Value<String>? id,
    Value<String>? articleId,
    Value<String>? answersJson,
    Value<int>? correctCount,
    Value<int>? totalCount,
    Value<int?>? durationMs,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ReadingAttemptsCompanion(
      id: id ?? this.id,
      articleId: articleId ?? this.articleId,
      answersJson: answersJson ?? this.answersJson,
      correctCount: correctCount ?? this.correctCount,
      totalCount: totalCount ?? this.totalCount,
      durationMs: durationMs ?? this.durationMs,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (articleId.present) {
      map['article_id'] = Variable<String>(articleId.value);
    }
    if (answersJson.present) {
      map['answers_json'] = Variable<String>(answersJson.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (totalCount.present) {
      map['total_count'] = Variable<int>(totalCount.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('articleId: $articleId, ')
          ..write('answersJson: $answersJson, ')
          ..write('correctCount: $correctCount, ')
          ..write('totalCount: $totalCount, ')
          ..write('durationMs: $durationMs, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WritingSessionsTable extends WritingSessions
    with TableInfo<$WritingSessionsTable, WritingSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WritingSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
    'topic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promptCnMeta = const VerificationMeta(
    'promptCn',
  );
  @override
  late final GeneratedColumn<String> promptCn = GeneratedColumn<String>(
    'prompt_cn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _essayMeta = const VerificationMeta('essay');
  @override
  late final GeneratedColumn<String> essay = GeneratedColumn<String>(
    'essay',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phrasesJsonMeta = const VerificationMeta(
    'phrasesJson',
  );
  @override
  late final GeneratedColumn<String> phrasesJson = GeneratedColumn<String>(
    'phrases_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _tipsJsonMeta = const VerificationMeta(
    'tipsJson',
  );
  @override
  late final GeneratedColumn<String> tipsJson = GeneratedColumn<String>(
    'tips_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _generatedByMeta = const VerificationMeta(
    'generatedBy',
  );
  @override
  late final GeneratedColumn<String> generatedBy = GeneratedColumn<String>(
    'generated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    topic,
    promptCn,
    essay,
    phrasesJson,
    tipsJson,
    generatedBy,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'writing_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WritingSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
        _topicMeta,
        topic.isAcceptableOrUnknown(data['topic']!, _topicMeta),
      );
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('prompt_cn')) {
      context.handle(
        _promptCnMeta,
        promptCn.isAcceptableOrUnknown(data['prompt_cn']!, _promptCnMeta),
      );
    } else if (isInserting) {
      context.missing(_promptCnMeta);
    }
    if (data.containsKey('essay')) {
      context.handle(
        _essayMeta,
        essay.isAcceptableOrUnknown(data['essay']!, _essayMeta),
      );
    } else if (isInserting) {
      context.missing(_essayMeta);
    }
    if (data.containsKey('phrases_json')) {
      context.handle(
        _phrasesJsonMeta,
        phrasesJson.isAcceptableOrUnknown(
          data['phrases_json']!,
          _phrasesJsonMeta,
        ),
      );
    }
    if (data.containsKey('tips_json')) {
      context.handle(
        _tipsJsonMeta,
        tipsJson.isAcceptableOrUnknown(data['tips_json']!, _tipsJsonMeta),
      );
    }
    if (data.containsKey('generated_by')) {
      context.handle(
        _generatedByMeta,
        generatedBy.isAcceptableOrUnknown(
          data['generated_by']!,
          _generatedByMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WritingSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WritingSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      topic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic'],
      )!,
      promptCn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_cn'],
      )!,
      essay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}essay'],
      )!,
      phrasesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phrases_json'],
      )!,
      tipsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tips_json'],
      )!,
      generatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}generated_by'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WritingSessionsTable createAlias(String alias) {
    return $WritingSessionsTable(attachedDatabase, alias);
  }
}

class WritingSession extends DataClass implements Insertable<WritingSession> {
  final String id;
  final String topic;
  final String promptCn;
  final String essay;
  final String phrasesJson;
  final String tipsJson;
  final String generatedBy;
  final DateTime createdAt;
  const WritingSession({
    required this.id,
    required this.topic,
    required this.promptCn,
    required this.essay,
    required this.phrasesJson,
    required this.tipsJson,
    required this.generatedBy,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['topic'] = Variable<String>(topic);
    map['prompt_cn'] = Variable<String>(promptCn);
    map['essay'] = Variable<String>(essay);
    map['phrases_json'] = Variable<String>(phrasesJson);
    map['tips_json'] = Variable<String>(tipsJson);
    map['generated_by'] = Variable<String>(generatedBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WritingSessionsCompanion toCompanion(bool nullToAbsent) {
    return WritingSessionsCompanion(
      id: Value(id),
      topic: Value(topic),
      promptCn: Value(promptCn),
      essay: Value(essay),
      phrasesJson: Value(phrasesJson),
      tipsJson: Value(tipsJson),
      generatedBy: Value(generatedBy),
      createdAt: Value(createdAt),
    );
  }

  factory WritingSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WritingSession(
      id: serializer.fromJson<String>(json['id']),
      topic: serializer.fromJson<String>(json['topic']),
      promptCn: serializer.fromJson<String>(json['promptCn']),
      essay: serializer.fromJson<String>(json['essay']),
      phrasesJson: serializer.fromJson<String>(json['phrasesJson']),
      tipsJson: serializer.fromJson<String>(json['tipsJson']),
      generatedBy: serializer.fromJson<String>(json['generatedBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'topic': serializer.toJson<String>(topic),
      'promptCn': serializer.toJson<String>(promptCn),
      'essay': serializer.toJson<String>(essay),
      'phrasesJson': serializer.toJson<String>(phrasesJson),
      'tipsJson': serializer.toJson<String>(tipsJson),
      'generatedBy': serializer.toJson<String>(generatedBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WritingSession copyWith({
    String? id,
    String? topic,
    String? promptCn,
    String? essay,
    String? phrasesJson,
    String? tipsJson,
    String? generatedBy,
    DateTime? createdAt,
  }) => WritingSession(
    id: id ?? this.id,
    topic: topic ?? this.topic,
    promptCn: promptCn ?? this.promptCn,
    essay: essay ?? this.essay,
    phrasesJson: phrasesJson ?? this.phrasesJson,
    tipsJson: tipsJson ?? this.tipsJson,
    generatedBy: generatedBy ?? this.generatedBy,
    createdAt: createdAt ?? this.createdAt,
  );
  WritingSession copyWithCompanion(WritingSessionsCompanion data) {
    return WritingSession(
      id: data.id.present ? data.id.value : this.id,
      topic: data.topic.present ? data.topic.value : this.topic,
      promptCn: data.promptCn.present ? data.promptCn.value : this.promptCn,
      essay: data.essay.present ? data.essay.value : this.essay,
      phrasesJson: data.phrasesJson.present
          ? data.phrasesJson.value
          : this.phrasesJson,
      tipsJson: data.tipsJson.present ? data.tipsJson.value : this.tipsJson,
      generatedBy: data.generatedBy.present
          ? data.generatedBy.value
          : this.generatedBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WritingSession(')
          ..write('id: $id, ')
          ..write('topic: $topic, ')
          ..write('promptCn: $promptCn, ')
          ..write('essay: $essay, ')
          ..write('phrasesJson: $phrasesJson, ')
          ..write('tipsJson: $tipsJson, ')
          ..write('generatedBy: $generatedBy, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    topic,
    promptCn,
    essay,
    phrasesJson,
    tipsJson,
    generatedBy,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WritingSession &&
          other.id == this.id &&
          other.topic == this.topic &&
          other.promptCn == this.promptCn &&
          other.essay == this.essay &&
          other.phrasesJson == this.phrasesJson &&
          other.tipsJson == this.tipsJson &&
          other.generatedBy == this.generatedBy &&
          other.createdAt == this.createdAt);
}

class WritingSessionsCompanion extends UpdateCompanion<WritingSession> {
  final Value<String> id;
  final Value<String> topic;
  final Value<String> promptCn;
  final Value<String> essay;
  final Value<String> phrasesJson;
  final Value<String> tipsJson;
  final Value<String> generatedBy;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const WritingSessionsCompanion({
    this.id = const Value.absent(),
    this.topic = const Value.absent(),
    this.promptCn = const Value.absent(),
    this.essay = const Value.absent(),
    this.phrasesJson = const Value.absent(),
    this.tipsJson = const Value.absent(),
    this.generatedBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WritingSessionsCompanion.insert({
    required String id,
    required String topic,
    required String promptCn,
    required String essay,
    this.phrasesJson = const Value.absent(),
    this.tipsJson = const Value.absent(),
    this.generatedBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       topic = Value(topic),
       promptCn = Value(promptCn),
       essay = Value(essay);
  static Insertable<WritingSession> custom({
    Expression<String>? id,
    Expression<String>? topic,
    Expression<String>? promptCn,
    Expression<String>? essay,
    Expression<String>? phrasesJson,
    Expression<String>? tipsJson,
    Expression<String>? generatedBy,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (topic != null) 'topic': topic,
      if (promptCn != null) 'prompt_cn': promptCn,
      if (essay != null) 'essay': essay,
      if (phrasesJson != null) 'phrases_json': phrasesJson,
      if (tipsJson != null) 'tips_json': tipsJson,
      if (generatedBy != null) 'generated_by': generatedBy,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WritingSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? topic,
    Value<String>? promptCn,
    Value<String>? essay,
    Value<String>? phrasesJson,
    Value<String>? tipsJson,
    Value<String>? generatedBy,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return WritingSessionsCompanion(
      id: id ?? this.id,
      topic: topic ?? this.topic,
      promptCn: promptCn ?? this.promptCn,
      essay: essay ?? this.essay,
      phrasesJson: phrasesJson ?? this.phrasesJson,
      tipsJson: tipsJson ?? this.tipsJson,
      generatedBy: generatedBy ?? this.generatedBy,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (promptCn.present) {
      map['prompt_cn'] = Variable<String>(promptCn.value);
    }
    if (essay.present) {
      map['essay'] = Variable<String>(essay.value);
    }
    if (phrasesJson.present) {
      map['phrases_json'] = Variable<String>(phrasesJson.value);
    }
    if (tipsJson.present) {
      map['tips_json'] = Variable<String>(tipsJson.value);
    }
    if (generatedBy.present) {
      map['generated_by'] = Variable<String>(generatedBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WritingSessionsCompanion(')
          ..write('id: $id, ')
          ..write('topic: $topic, ')
          ..write('promptCn: $promptCn, ')
          ..write('essay: $essay, ')
          ..write('phrasesJson: $phrasesJson, ')
          ..write('tipsJson: $tipsJson, ')
          ..write('generatedBy: $generatedBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, Favorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refIdMeta = const VerificationMeta('refId');
  @override
  late final GeneratedColumn<String> refId = GeneratedColumn<String>(
    'ref_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _extraJsonMeta = const VerificationMeta(
    'extraJson',
  );
  @override
  late final GeneratedColumn<String> extraJson = GeneratedColumn<String>(
    'extra_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<int> isDeleted = GeneratedColumn<int>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    refId,
    title,
    subtitle,
    content,
    note,
    extraJson,
    isDeleted,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Favorite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('ref_id')) {
      context.handle(
        _refIdMeta,
        refId.isAcceptableOrUnknown(data['ref_id']!, _refIdMeta),
      );
    } else if (isInserting) {
      context.missing(_refIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('extra_json')) {
      context.handle(
        _extraJsonMeta,
        extraJson.isAcceptableOrUnknown(data['extra_json']!, _extraJsonMeta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {kind, refId},
  ];
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      refId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      extraJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra_json'],
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class Favorite extends DataClass implements Insertable<Favorite> {
  final String id;
  final String kind;
  final String refId;
  final String title;
  final String subtitle;
  final String content;
  final String note;
  final String? extraJson;
  final int isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Favorite({
    required this.id,
    required this.kind,
    required this.refId,
    required this.title,
    required this.subtitle,
    required this.content,
    required this.note,
    this.extraJson,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['ref_id'] = Variable<String>(refId);
    map['title'] = Variable<String>(title);
    map['subtitle'] = Variable<String>(subtitle);
    map['content'] = Variable<String>(content);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || extraJson != null) {
      map['extra_json'] = Variable<String>(extraJson);
    }
    map['is_deleted'] = Variable<int>(isDeleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      id: Value(id),
      kind: Value(kind),
      refId: Value(refId),
      title: Value(title),
      subtitle: Value(subtitle),
      content: Value(content),
      note: Value(note),
      extraJson: extraJson == null && nullToAbsent
          ? const Value.absent()
          : Value(extraJson),
      isDeleted: Value(isDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Favorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      refId: serializer.fromJson<String>(json['refId']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String>(json['subtitle']),
      content: serializer.fromJson<String>(json['content']),
      note: serializer.fromJson<String>(json['note']),
      extraJson: serializer.fromJson<String?>(json['extraJson']),
      isDeleted: serializer.fromJson<int>(json['isDeleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'refId': serializer.toJson<String>(refId),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String>(subtitle),
      'content': serializer.toJson<String>(content),
      'note': serializer.toJson<String>(note),
      'extraJson': serializer.toJson<String?>(extraJson),
      'isDeleted': serializer.toJson<int>(isDeleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Favorite copyWith({
    String? id,
    String? kind,
    String? refId,
    String? title,
    String? subtitle,
    String? content,
    String? note,
    Value<String?> extraJson = const Value.absent(),
    int? isDeleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Favorite(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    refId: refId ?? this.refId,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    content: content ?? this.content,
    note: note ?? this.note,
    extraJson: extraJson.present ? extraJson.value : this.extraJson,
    isDeleted: isDeleted ?? this.isDeleted,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      refId: data.refId.present ? data.refId.value : this.refId,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      content: data.content.present ? data.content.value : this.content,
      note: data.note.present ? data.note.value : this.note,
      extraJson: data.extraJson.present ? data.extraJson.value : this.extraJson,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('refId: $refId, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('content: $content, ')
          ..write('note: $note, ')
          ..write('extraJson: $extraJson, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    refId,
    title,
    subtitle,
    content,
    note,
    extraJson,
    isDeleted,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.refId == this.refId &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.content == this.content &&
          other.note == this.note &&
          other.extraJson == this.extraJson &&
          other.isDeleted == this.isDeleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> refId;
  final Value<String> title;
  final Value<String> subtitle;
  final Value<String> content;
  final Value<String> note;
  final Value<String?> extraJson;
  final Value<int> isDeleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const FavoritesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.refId = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.content = const Value.absent(),
    this.note = const Value.absent(),
    this.extraJson = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoritesCompanion.insert({
    required String id,
    required String kind,
    required String refId,
    required String title,
    this.subtitle = const Value.absent(),
    this.content = const Value.absent(),
    this.note = const Value.absent(),
    this.extraJson = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       refId = Value(refId),
       title = Value(title);
  static Insertable<Favorite> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? refId,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? content,
    Expression<String>? note,
    Expression<String>? extraJson,
    Expression<int>? isDeleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (refId != null) 'ref_id': refId,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (content != null) 'content': content,
      if (note != null) 'note': note,
      if (extraJson != null) 'extra_json': extraJson,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoritesCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? refId,
    Value<String>? title,
    Value<String>? subtitle,
    Value<String>? content,
    Value<String>? note,
    Value<String?>? extraJson,
    Value<int>? isDeleted,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return FavoritesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      refId: refId ?? this.refId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      content: content ?? this.content,
      note: note ?? this.note,
      extraJson: extraJson ?? this.extraJson,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (refId.present) {
      map['ref_id'] = Variable<String>(refId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (extraJson.present) {
      map['extra_json'] = Variable<String>(extraJson.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<int>(isDeleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('refId: $refId, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('content: $content, ')
          ..write('note: $note, ')
          ..write('extraJson: $extraJson, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnnotationsTable extends Annotations
    with TableInfo<$AnnotationsTable, Annotation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnotationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refTypeMeta = const VerificationMeta(
    'refType',
  );
  @override
  late final GeneratedColumn<String> refType = GeneratedColumn<String>(
    'ref_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refIdMeta = const VerificationMeta('refId');
  @override
  late final GeneratedColumn<String> refId = GeneratedColumn<String>(
    'ref_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startOffsetMeta = const VerificationMeta(
    'startOffset',
  );
  @override
  late final GeneratedColumn<int> startOffset = GeneratedColumn<int>(
    'start_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endOffsetMeta = const VerificationMeta(
    'endOffset',
  );
  @override
  late final GeneratedColumn<int> endOffset = GeneratedColumn<int>(
    'end_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedTextMeta = const VerificationMeta(
    'selectedText',
  );
  @override
  late final GeneratedColumn<String> selectedText = GeneratedColumn<String>(
    'selected_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _styleMeta = const VerificationMeta('style');
  @override
  late final GeneratedColumn<String> style = GeneratedColumn<String>(
    'style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<int> isDeleted = GeneratedColumn<int>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    refType,
    refId,
    startOffset,
    endOffset,
    selectedText,
    style,
    isDeleted,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'annotations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Annotation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ref_type')) {
      context.handle(
        _refTypeMeta,
        refType.isAcceptableOrUnknown(data['ref_type']!, _refTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_refTypeMeta);
    }
    if (data.containsKey('ref_id')) {
      context.handle(
        _refIdMeta,
        refId.isAcceptableOrUnknown(data['ref_id']!, _refIdMeta),
      );
    } else if (isInserting) {
      context.missing(_refIdMeta);
    }
    if (data.containsKey('start_offset')) {
      context.handle(
        _startOffsetMeta,
        startOffset.isAcceptableOrUnknown(
          data['start_offset']!,
          _startOffsetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startOffsetMeta);
    }
    if (data.containsKey('end_offset')) {
      context.handle(
        _endOffsetMeta,
        endOffset.isAcceptableOrUnknown(data['end_offset']!, _endOffsetMeta),
      );
    } else if (isInserting) {
      context.missing(_endOffsetMeta);
    }
    if (data.containsKey('selected_text')) {
      context.handle(
        _selectedTextMeta,
        selectedText.isAcceptableOrUnknown(
          data['selected_text']!,
          _selectedTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selectedTextMeta);
    }
    if (data.containsKey('style')) {
      context.handle(
        _styleMeta,
        style.isAcceptableOrUnknown(data['style']!, _styleMeta),
      );
    } else if (isInserting) {
      context.missing(_styleMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Annotation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Annotation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      refType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_type'],
      )!,
      refId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_id'],
      )!,
      startOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_offset'],
      )!,
      endOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_offset'],
      )!,
      selectedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_text'],
      )!,
      style: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AnnotationsTable createAlias(String alias) {
    return $AnnotationsTable(attachedDatabase, alias);
  }
}

class Annotation extends DataClass implements Insertable<Annotation> {
  final String id;
  final String refType;
  final String refId;
  final int startOffset;
  final int endOffset;
  final String selectedText;
  final String style;
  final int isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Annotation({
    required this.id,
    required this.refType,
    required this.refId,
    required this.startOffset,
    required this.endOffset,
    required this.selectedText,
    required this.style,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ref_type'] = Variable<String>(refType);
    map['ref_id'] = Variable<String>(refId);
    map['start_offset'] = Variable<int>(startOffset);
    map['end_offset'] = Variable<int>(endOffset);
    map['selected_text'] = Variable<String>(selectedText);
    map['style'] = Variable<String>(style);
    map['is_deleted'] = Variable<int>(isDeleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AnnotationsCompanion toCompanion(bool nullToAbsent) {
    return AnnotationsCompanion(
      id: Value(id),
      refType: Value(refType),
      refId: Value(refId),
      startOffset: Value(startOffset),
      endOffset: Value(endOffset),
      selectedText: Value(selectedText),
      style: Value(style),
      isDeleted: Value(isDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Annotation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Annotation(
      id: serializer.fromJson<String>(json['id']),
      refType: serializer.fromJson<String>(json['refType']),
      refId: serializer.fromJson<String>(json['refId']),
      startOffset: serializer.fromJson<int>(json['startOffset']),
      endOffset: serializer.fromJson<int>(json['endOffset']),
      selectedText: serializer.fromJson<String>(json['selectedText']),
      style: serializer.fromJson<String>(json['style']),
      isDeleted: serializer.fromJson<int>(json['isDeleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'refType': serializer.toJson<String>(refType),
      'refId': serializer.toJson<String>(refId),
      'startOffset': serializer.toJson<int>(startOffset),
      'endOffset': serializer.toJson<int>(endOffset),
      'selectedText': serializer.toJson<String>(selectedText),
      'style': serializer.toJson<String>(style),
      'isDeleted': serializer.toJson<int>(isDeleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Annotation copyWith({
    String? id,
    String? refType,
    String? refId,
    int? startOffset,
    int? endOffset,
    String? selectedText,
    String? style,
    int? isDeleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Annotation(
    id: id ?? this.id,
    refType: refType ?? this.refType,
    refId: refId ?? this.refId,
    startOffset: startOffset ?? this.startOffset,
    endOffset: endOffset ?? this.endOffset,
    selectedText: selectedText ?? this.selectedText,
    style: style ?? this.style,
    isDeleted: isDeleted ?? this.isDeleted,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Annotation copyWithCompanion(AnnotationsCompanion data) {
    return Annotation(
      id: data.id.present ? data.id.value : this.id,
      refType: data.refType.present ? data.refType.value : this.refType,
      refId: data.refId.present ? data.refId.value : this.refId,
      startOffset: data.startOffset.present
          ? data.startOffset.value
          : this.startOffset,
      endOffset: data.endOffset.present ? data.endOffset.value : this.endOffset,
      selectedText: data.selectedText.present
          ? data.selectedText.value
          : this.selectedText,
      style: data.style.present ? data.style.value : this.style,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Annotation(')
          ..write('id: $id, ')
          ..write('refType: $refType, ')
          ..write('refId: $refId, ')
          ..write('startOffset: $startOffset, ')
          ..write('endOffset: $endOffset, ')
          ..write('selectedText: $selectedText, ')
          ..write('style: $style, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    refType,
    refId,
    startOffset,
    endOffset,
    selectedText,
    style,
    isDeleted,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Annotation &&
          other.id == this.id &&
          other.refType == this.refType &&
          other.refId == this.refId &&
          other.startOffset == this.startOffset &&
          other.endOffset == this.endOffset &&
          other.selectedText == this.selectedText &&
          other.style == this.style &&
          other.isDeleted == this.isDeleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AnnotationsCompanion extends UpdateCompanion<Annotation> {
  final Value<String> id;
  final Value<String> refType;
  final Value<String> refId;
  final Value<int> startOffset;
  final Value<int> endOffset;
  final Value<String> selectedText;
  final Value<String> style;
  final Value<int> isDeleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AnnotationsCompanion({
    this.id = const Value.absent(),
    this.refType = const Value.absent(),
    this.refId = const Value.absent(),
    this.startOffset = const Value.absent(),
    this.endOffset = const Value.absent(),
    this.selectedText = const Value.absent(),
    this.style = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnnotationsCompanion.insert({
    required String id,
    required String refType,
    required String refId,
    required int startOffset,
    required int endOffset,
    required String selectedText,
    required String style,
    this.isDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       refType = Value(refType),
       refId = Value(refId),
       startOffset = Value(startOffset),
       endOffset = Value(endOffset),
       selectedText = Value(selectedText),
       style = Value(style);
  static Insertable<Annotation> custom({
    Expression<String>? id,
    Expression<String>? refType,
    Expression<String>? refId,
    Expression<int>? startOffset,
    Expression<int>? endOffset,
    Expression<String>? selectedText,
    Expression<String>? style,
    Expression<int>? isDeleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refType != null) 'ref_type': refType,
      if (refId != null) 'ref_id': refId,
      if (startOffset != null) 'start_offset': startOffset,
      if (endOffset != null) 'end_offset': endOffset,
      if (selectedText != null) 'selected_text': selectedText,
      if (style != null) 'style': style,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnnotationsCompanion copyWith({
    Value<String>? id,
    Value<String>? refType,
    Value<String>? refId,
    Value<int>? startOffset,
    Value<int>? endOffset,
    Value<String>? selectedText,
    Value<String>? style,
    Value<int>? isDeleted,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AnnotationsCompanion(
      id: id ?? this.id,
      refType: refType ?? this.refType,
      refId: refId ?? this.refId,
      startOffset: startOffset ?? this.startOffset,
      endOffset: endOffset ?? this.endOffset,
      selectedText: selectedText ?? this.selectedText,
      style: style ?? this.style,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (refType.present) {
      map['ref_type'] = Variable<String>(refType.value);
    }
    if (refId.present) {
      map['ref_id'] = Variable<String>(refId.value);
    }
    if (startOffset.present) {
      map['start_offset'] = Variable<int>(startOffset.value);
    }
    if (endOffset.present) {
      map['end_offset'] = Variable<int>(endOffset.value);
    }
    if (selectedText.present) {
      map['selected_text'] = Variable<String>(selectedText.value);
    }
    if (style.present) {
      map['style'] = Variable<String>(style.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<int>(isDeleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnnotationsCompanion(')
          ..write('id: $id, ')
          ..write('refType: $refType, ')
          ..write('refId: $refId, ')
          ..write('startOffset: $startOffset, ')
          ..write('endOffset: $endOffset, ')
          ..write('selectedText: $selectedText, ')
          ..write('style: $style, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyPostsTable extends DailyPosts
    with TableInfo<$DailyPostsTable, DailyPost> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyPostsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
    'word_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _vocabMeta = const VerificationMeta('vocab');
  @override
  late final GeneratedColumn<String> vocab = GeneratedColumn<String>(
    'vocab',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceTitleMeta = const VerificationMeta(
    'sourceTitle',
  );
  @override
  late final GeneratedColumn<String> sourceTitle = GeneratedColumn<String>(
    'source_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceFingerprintMeta = const VerificationMeta(
    'sourceFingerprint',
  );
  @override
  late final GeneratedColumn<String> sourceFingerprint =
      GeneratedColumn<String>(
        'source_fingerprint',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    day,
    kind,
    title,
    summary,
    body,
    wordCount,
    source,
    sortOrder,
    tag,
    vocab,
    sourceUrl,
    sourceTitle,
    sourceFingerprint,
    readAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_posts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyPost> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    }
    if (data.containsKey('vocab')) {
      context.handle(
        _vocabMeta,
        vocab.isAcceptableOrUnknown(data['vocab']!, _vocabMeta),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('source_title')) {
      context.handle(
        _sourceTitleMeta,
        sourceTitle.isAcceptableOrUnknown(
          data['source_title']!,
          _sourceTitleMeta,
        ),
      );
    }
    if (data.containsKey('source_fingerprint')) {
      context.handle(
        _sourceFingerprintMeta,
        sourceFingerprint.isAcceptableOrUnknown(
          data['source_fingerprint']!,
          _sourceFingerprintMeta,
        ),
      );
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyPost map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyPost(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_count'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
      vocab: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vocab'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      sourceTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_title'],
      )!,
      sourceFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_fingerprint'],
      )!,
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}read_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DailyPostsTable createAlias(String alias) {
    return $DailyPostsTable(attachedDatabase, alias);
  }
}

class DailyPost extends DataClass implements Insertable<DailyPost> {
  final String id;
  final String day;
  final String kind;
  final String title;
  final String summary;
  final String body;
  final int wordCount;
  final String source;
  final int sortOrder;

  /// 长按/话题标签：NEWS / DID YOU KNOW / ON THIS DAY / FEATURE；旧数据为空。
  final String tag;

  /// 每段重点词/短语的 JSON 数组；旧文章为空。
  final String vocab;

  /// 原始素材信息：用于跨文章去重和重新生成时排除重复新闻。
  final String sourceUrl;
  final String sourceTitle;
  final String sourceFingerprint;
  final DateTime? readAt;
  final DateTime createdAt;
  const DailyPost({
    required this.id,
    required this.day,
    required this.kind,
    required this.title,
    required this.summary,
    required this.body,
    required this.wordCount,
    required this.source,
    required this.sortOrder,
    required this.tag,
    required this.vocab,
    required this.sourceUrl,
    required this.sourceTitle,
    required this.sourceFingerprint,
    this.readAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['day'] = Variable<String>(day);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['body'] = Variable<String>(body);
    map['word_count'] = Variable<int>(wordCount);
    map['source'] = Variable<String>(source);
    map['sort_order'] = Variable<int>(sortOrder);
    map['tag'] = Variable<String>(tag);
    map['vocab'] = Variable<String>(vocab);
    map['source_url'] = Variable<String>(sourceUrl);
    map['source_title'] = Variable<String>(sourceTitle);
    map['source_fingerprint'] = Variable<String>(sourceFingerprint);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<DateTime>(readAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DailyPostsCompanion toCompanion(bool nullToAbsent) {
    return DailyPostsCompanion(
      id: Value(id),
      day: Value(day),
      kind: Value(kind),
      title: Value(title),
      summary: Value(summary),
      body: Value(body),
      wordCount: Value(wordCount),
      source: Value(source),
      sortOrder: Value(sortOrder),
      tag: Value(tag),
      vocab: Value(vocab),
      sourceUrl: Value(sourceUrl),
      sourceTitle: Value(sourceTitle),
      sourceFingerprint: Value(sourceFingerprint),
      readAt: readAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readAt),
      createdAt: Value(createdAt),
    );
  }

  factory DailyPost.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyPost(
      id: serializer.fromJson<String>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      body: serializer.fromJson<String>(json['body']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      source: serializer.fromJson<String>(json['source']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      tag: serializer.fromJson<String>(json['tag']),
      vocab: serializer.fromJson<String>(json['vocab']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      sourceTitle: serializer.fromJson<String>(json['sourceTitle']),
      sourceFingerprint: serializer.fromJson<String>(json['sourceFingerprint']),
      readAt: serializer.fromJson<DateTime?>(json['readAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'day': serializer.toJson<String>(day),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'body': serializer.toJson<String>(body),
      'wordCount': serializer.toJson<int>(wordCount),
      'source': serializer.toJson<String>(source),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'tag': serializer.toJson<String>(tag),
      'vocab': serializer.toJson<String>(vocab),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'sourceTitle': serializer.toJson<String>(sourceTitle),
      'sourceFingerprint': serializer.toJson<String>(sourceFingerprint),
      'readAt': serializer.toJson<DateTime?>(readAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DailyPost copyWith({
    String? id,
    String? day,
    String? kind,
    String? title,
    String? summary,
    String? body,
    int? wordCount,
    String? source,
    int? sortOrder,
    String? tag,
    String? vocab,
    String? sourceUrl,
    String? sourceTitle,
    String? sourceFingerprint,
    Value<DateTime?> readAt = const Value.absent(),
    DateTime? createdAt,
  }) => DailyPost(
    id: id ?? this.id,
    day: day ?? this.day,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    summary: summary ?? this.summary,
    body: body ?? this.body,
    wordCount: wordCount ?? this.wordCount,
    source: source ?? this.source,
    sortOrder: sortOrder ?? this.sortOrder,
    tag: tag ?? this.tag,
    vocab: vocab ?? this.vocab,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    sourceTitle: sourceTitle ?? this.sourceTitle,
    sourceFingerprint: sourceFingerprint ?? this.sourceFingerprint,
    readAt: readAt.present ? readAt.value : this.readAt,
    createdAt: createdAt ?? this.createdAt,
  );
  DailyPost copyWithCompanion(DailyPostsCompanion data) {
    return DailyPost(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      body: data.body.present ? data.body.value : this.body,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      source: data.source.present ? data.source.value : this.source,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      tag: data.tag.present ? data.tag.value : this.tag,
      vocab: data.vocab.present ? data.vocab.value : this.vocab,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      sourceTitle: data.sourceTitle.present
          ? data.sourceTitle.value
          : this.sourceTitle,
      sourceFingerprint: data.sourceFingerprint.present
          ? data.sourceFingerprint.value
          : this.sourceFingerprint,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyPost(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('body: $body, ')
          ..write('wordCount: $wordCount, ')
          ..write('source: $source, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('tag: $tag, ')
          ..write('vocab: $vocab, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceTitle: $sourceTitle, ')
          ..write('sourceFingerprint: $sourceFingerprint, ')
          ..write('readAt: $readAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    day,
    kind,
    title,
    summary,
    body,
    wordCount,
    source,
    sortOrder,
    tag,
    vocab,
    sourceUrl,
    sourceTitle,
    sourceFingerprint,
    readAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyPost &&
          other.id == this.id &&
          other.day == this.day &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.body == this.body &&
          other.wordCount == this.wordCount &&
          other.source == this.source &&
          other.sortOrder == this.sortOrder &&
          other.tag == this.tag &&
          other.vocab == this.vocab &&
          other.sourceUrl == this.sourceUrl &&
          other.sourceTitle == this.sourceTitle &&
          other.sourceFingerprint == this.sourceFingerprint &&
          other.readAt == this.readAt &&
          other.createdAt == this.createdAt);
}

class DailyPostsCompanion extends UpdateCompanion<DailyPost> {
  final Value<String> id;
  final Value<String> day;
  final Value<String> kind;
  final Value<String> title;
  final Value<String> summary;
  final Value<String> body;
  final Value<int> wordCount;
  final Value<String> source;
  final Value<int> sortOrder;
  final Value<String> tag;
  final Value<String> vocab;
  final Value<String> sourceUrl;
  final Value<String> sourceTitle;
  final Value<String> sourceFingerprint;
  final Value<DateTime?> readAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DailyPostsCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.body = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.source = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.tag = const Value.absent(),
    this.vocab = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceTitle = const Value.absent(),
    this.sourceFingerprint = const Value.absent(),
    this.readAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyPostsCompanion.insert({
    required String id,
    required String day,
    required String kind,
    required String title,
    this.summary = const Value.absent(),
    required String body,
    this.wordCount = const Value.absent(),
    this.source = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.tag = const Value.absent(),
    this.vocab = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceTitle = const Value.absent(),
    this.sourceFingerprint = const Value.absent(),
    this.readAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       kind = Value(kind),
       title = Value(title),
       body = Value(body);
  static Insertable<DailyPost> custom({
    Expression<String>? id,
    Expression<String>? day,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? body,
    Expression<int>? wordCount,
    Expression<String>? source,
    Expression<int>? sortOrder,
    Expression<String>? tag,
    Expression<String>? vocab,
    Expression<String>? sourceUrl,
    Expression<String>? sourceTitle,
    Expression<String>? sourceFingerprint,
    Expression<DateTime>? readAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (body != null) 'body': body,
      if (wordCount != null) 'word_count': wordCount,
      if (source != null) 'source': source,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (tag != null) 'tag': tag,
      if (vocab != null) 'vocab': vocab,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (sourceTitle != null) 'source_title': sourceTitle,
      if (sourceFingerprint != null) 'source_fingerprint': sourceFingerprint,
      if (readAt != null) 'read_at': readAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyPostsCompanion copyWith({
    Value<String>? id,
    Value<String>? day,
    Value<String>? kind,
    Value<String>? title,
    Value<String>? summary,
    Value<String>? body,
    Value<int>? wordCount,
    Value<String>? source,
    Value<int>? sortOrder,
    Value<String>? tag,
    Value<String>? vocab,
    Value<String>? sourceUrl,
    Value<String>? sourceTitle,
    Value<String>? sourceFingerprint,
    Value<DateTime?>? readAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DailyPostsCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      body: body ?? this.body,
      wordCount: wordCount ?? this.wordCount,
      source: source ?? this.source,
      sortOrder: sortOrder ?? this.sortOrder,
      tag: tag ?? this.tag,
      vocab: vocab ?? this.vocab,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceTitle: sourceTitle ?? this.sourceTitle,
      sourceFingerprint: sourceFingerprint ?? this.sourceFingerprint,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (vocab.present) {
      map['vocab'] = Variable<String>(vocab.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (sourceTitle.present) {
      map['source_title'] = Variable<String>(sourceTitle.value);
    }
    if (sourceFingerprint.present) {
      map['source_fingerprint'] = Variable<String>(sourceFingerprint.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyPostsCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('body: $body, ')
          ..write('wordCount: $wordCount, ')
          ..write('source: $source, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('tag: $tag, ')
          ..write('vocab: $vocab, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceTitle: $sourceTitle, ')
          ..write('sourceFingerprint: $sourceFingerprint, ')
          ..write('readAt: $readAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyWordPlansTable extends DailyWordPlans
    with TableInfo<$DailyWordPlansTable, DailyWordPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyWordPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdsMeta = const VerificationMeta(
    'wordIds',
  );
  @override
  late final GeneratedColumn<String> wordIds = GeneratedColumn<String>(
    'word_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().toUtc(),
  );
  @override
  List<GeneratedColumn> get $columns => [day, wordIds, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_word_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyWordPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('word_ids')) {
      context.handle(
        _wordIdsMeta,
        wordIds.isAcceptableOrUnknown(data['word_ids']!, _wordIdsMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  DailyWordPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyWordPlan(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      wordIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_ids'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DailyWordPlansTable createAlias(String alias) {
    return $DailyWordPlansTable(attachedDatabase, alias);
  }
}

class DailyWordPlan extends DataClass implements Insertable<DailyWordPlan> {
  /// 本地日期，格式 yyyy-MM-dd。
  final String day;

  /// 当天计划里的单词 id 列表（JSON 数组，保持顺序）。
  final String wordIds;
  final DateTime createdAt;
  const DailyWordPlan({
    required this.day,
    required this.wordIds,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['word_ids'] = Variable<String>(wordIds);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DailyWordPlansCompanion toCompanion(bool nullToAbsent) {
    return DailyWordPlansCompanion(
      day: Value(day),
      wordIds: Value(wordIds),
      createdAt: Value(createdAt),
    );
  }

  factory DailyWordPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyWordPlan(
      day: serializer.fromJson<String>(json['day']),
      wordIds: serializer.fromJson<String>(json['wordIds']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'wordIds': serializer.toJson<String>(wordIds),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DailyWordPlan copyWith({String? day, String? wordIds, DateTime? createdAt}) =>
      DailyWordPlan(
        day: day ?? this.day,
        wordIds: wordIds ?? this.wordIds,
        createdAt: createdAt ?? this.createdAt,
      );
  DailyWordPlan copyWithCompanion(DailyWordPlansCompanion data) {
    return DailyWordPlan(
      day: data.day.present ? data.day.value : this.day,
      wordIds: data.wordIds.present ? data.wordIds.value : this.wordIds,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyWordPlan(')
          ..write('day: $day, ')
          ..write('wordIds: $wordIds, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, wordIds, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyWordPlan &&
          other.day == this.day &&
          other.wordIds == this.wordIds &&
          other.createdAt == this.createdAt);
}

class DailyWordPlansCompanion extends UpdateCompanion<DailyWordPlan> {
  final Value<String> day;
  final Value<String> wordIds;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DailyWordPlansCompanion({
    this.day = const Value.absent(),
    this.wordIds = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyWordPlansCompanion.insert({
    required String day,
    required String wordIds,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       wordIds = Value(wordIds);
  static Insertable<DailyWordPlan> custom({
    Expression<String>? day,
    Expression<String>? wordIds,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (wordIds != null) 'word_ids': wordIds,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyWordPlansCompanion copyWith({
    Value<String>? day,
    Value<String>? wordIds,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DailyWordPlansCompanion(
      day: day ?? this.day,
      wordIds: wordIds ?? this.wordIds,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (wordIds.present) {
      map['word_ids'] = Variable<String>(wordIds.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyWordPlansCompanion(')
          ..write('day: $day, ')
          ..write('wordIds: $wordIds, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateData extends DataClass implements Insertable<SyncStateData> {
  final String key;
  final String value;
  const SyncStateData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(key: Value(key), value: Value(value));
  }

  factory SyncStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SyncStateData copyWith({String? key, String? value}) =>
      SyncStateData(key: key ?? this.key, value: value ?? this.value);
  SyncStateData copyWithCompanion(SyncStateCompanion data) {
    return SyncStateData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateData &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncStateCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SyncStateData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SyncStateCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyUsageTable extends DailyUsage
    with TableInfo<$DailyUsageTable, DailyUsageData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyUsageTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [day, section, seconds];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_usage';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyUsageData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, section};
  @override
  DailyUsageData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyUsageData(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
    );
  }

  @override
  $DailyUsageTable createAlias(String alias) {
    return $DailyUsageTable(attachedDatabase, alias);
  }
}

class DailyUsageData extends DataClass implements Insertable<DailyUsageData> {
  /// 本地日期，格式 yyyy-MM-dd。
  final String day;

  /// 栏目：words / practice / external。
  final String section;
  final int seconds;
  const DailyUsageData({
    required this.day,
    required this.section,
    required this.seconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['section'] = Variable<String>(section);
    map['seconds'] = Variable<int>(seconds);
    return map;
  }

  DailyUsageCompanion toCompanion(bool nullToAbsent) {
    return DailyUsageCompanion(
      day: Value(day),
      section: Value(section),
      seconds: Value(seconds),
    );
  }

  factory DailyUsageData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyUsageData(
      day: serializer.fromJson<String>(json['day']),
      section: serializer.fromJson<String>(json['section']),
      seconds: serializer.fromJson<int>(json['seconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'section': serializer.toJson<String>(section),
      'seconds': serializer.toJson<int>(seconds),
    };
  }

  DailyUsageData copyWith({String? day, String? section, int? seconds}) =>
      DailyUsageData(
        day: day ?? this.day,
        section: section ?? this.section,
        seconds: seconds ?? this.seconds,
      );
  DailyUsageData copyWithCompanion(DailyUsageCompanion data) {
    return DailyUsageData(
      day: data.day.present ? data.day.value : this.day,
      section: data.section.present ? data.section.value : this.section,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyUsageData(')
          ..write('day: $day, ')
          ..write('section: $section, ')
          ..write('seconds: $seconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, section, seconds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyUsageData &&
          other.day == this.day &&
          other.section == this.section &&
          other.seconds == this.seconds);
}

class DailyUsageCompanion extends UpdateCompanion<DailyUsageData> {
  final Value<String> day;
  final Value<String> section;
  final Value<int> seconds;
  final Value<int> rowid;
  const DailyUsageCompanion({
    this.day = const Value.absent(),
    this.section = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyUsageCompanion.insert({
    required String day,
    required String section,
    this.seconds = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       section = Value(section);
  static Insertable<DailyUsageData> custom({
    Expression<String>? day,
    Expression<String>? section,
    Expression<int>? seconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (section != null) 'section': section,
      if (seconds != null) 'seconds': seconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyUsageCompanion copyWith({
    Value<String>? day,
    Value<String>? section,
    Value<int>? seconds,
    Value<int>? rowid,
  }) {
    return DailyUsageCompanion(
      day: day ?? this.day,
      section: section ?? this.section,
      seconds: seconds ?? this.seconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyUsageCompanion(')
          ..write('day: $day, ')
          ..write('section: $section, ')
          ..write('seconds: $seconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WordsTable words = $WordsTable(this);
  late final $WordSensesTable wordSenses = $WordSensesTable(this);
  late final $WordReviewStatesTable wordReviewStates = $WordReviewStatesTable(
    this,
  );
  late final $ReviewEventsTable reviewEvents = $ReviewEventsTable(this);
  late final $ShanbayDailyRecordsTable shanbayDailyRecords =
      $ShanbayDailyRecordsTable(this);
  late final $ImportBatchesTable importBatches = $ImportBatchesTable(this);
  late final $StudySettingsTable studySettings = $StudySettingsTable(this);
  late final $ArticlesTable articles = $ArticlesTable(this);
  late final $ArticleQuestionsTable articleQuestions = $ArticleQuestionsTable(
    this,
  );
  late final $ReadingAttemptsTable readingAttempts = $ReadingAttemptsTable(
    this,
  );
  late final $WritingSessionsTable writingSessions = $WritingSessionsTable(
    this,
  );
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $AnnotationsTable annotations = $AnnotationsTable(this);
  late final $DailyPostsTable dailyPosts = $DailyPostsTable(this);
  late final $DailyWordPlansTable dailyWordPlans = $DailyWordPlansTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $DailyUsageTable dailyUsage = $DailyUsageTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    words,
    wordSenses,
    wordReviewStates,
    reviewEvents,
    shanbayDailyRecords,
    importBatches,
    studySettings,
    articles,
    articleQuestions,
    readingAttempts,
    writingSessions,
    favorites,
    annotations,
    dailyPosts,
    dailyWordPlans,
    syncState,
    dailyUsage,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_senses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_review_states', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('review_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('shanbay_daily_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'articles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('article_questions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'articles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reading_attempts', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$WordsTableCreateCompanionBuilder = WordsCompanion Function({
  required String id,
  required String normalizedWord,
  required String word,
  required int cardId,
  Value<String> source,
  Value<String?> externalWordId,
  Value<String> phonetic,
  Value<String> phoneticUk,
  Value<String> phoneticUs,
  Value<String> audioUkUrl,
  Value<String> audioUsUrl,
  Value<String> translation,
  Value<String> definition,
  Value<String> tags,
  Value<String> note,
  Value<int> shanbayUnknownTotal,
  Value<int?> shanbayReportedCumulative,
  Value<int> appWrongCount,
  Value<int> appReviewCount,
  Value<DateTime?> lastWrongAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$WordsTableUpdateCompanionBuilder = WordsCompanion Function({
  Value<String> id,
  Value<String> normalizedWord,
  Value<String> word,
  Value<int> cardId,
  Value<String> source,
  Value<String?> externalWordId,
  Value<String> phonetic,
  Value<String> phoneticUk,
  Value<String> phoneticUs,
  Value<String> audioUkUrl,
  Value<String> audioUsUrl,
  Value<String> translation,
  Value<String> definition,
  Value<String> tags,
  Value<String> note,
  Value<int> shanbayUnknownTotal,
  Value<int?> shanbayReportedCumulative,
  Value<int> appWrongCount,
  Value<int> appReviewCount,
  Value<DateTime?> lastWrongAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$WordsTableReferences
    extends BaseReferences<_$AppDatabase, $WordsTable, Word> {
  $$WordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WordSensesTable, List<WordSense>>
  _wordSensesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordSenses,
    aliasName: 'words__id__word_senses__word_id',
  );

  $$WordSensesTableProcessedTableManager get wordSensesRefs {
    final manager = $$WordSensesTableTableManager(
      $_db,
      $_db.wordSenses,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordSensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WordReviewStatesTable, List<WordReviewState>>
  _wordReviewStatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordReviewStates,
    aliasName: 'words__id__word_review_states__word_id',
  );

  $$WordReviewStatesTableProcessedTableManager get wordReviewStatesRefs {
    final manager = $$WordReviewStatesTableTableManager(
      $_db,
      $_db.wordReviewStates,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _wordReviewStatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReviewEventsTable, List<ReviewEvent>>
  _reviewEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reviewEvents,
    aliasName: 'words__id__review_events__word_id',
  );

  $$ReviewEventsTableProcessedTableManager get reviewEventsRefs {
    final manager = $$ReviewEventsTableTableManager(
      $_db,
      $_db.reviewEvents,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ShanbayDailyRecordsTable,
    List<ShanbayDailyRecord>
  >
  _shanbayDailyRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shanbayDailyRecords,
        aliasName: 'words__id__shanbay_daily_records__word_id',
      );

  $$ShanbayDailyRecordsTableProcessedTableManager get shanbayDailyRecordsRefs {
    final manager = $$ShanbayDailyRecordsTableTableManager(
      $_db,
      $_db.shanbayDailyRecords,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _shanbayDailyRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WordsTableFilterComposer extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedWord => $composableBuilder(
    column: $table.normalizedWord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalWordId => $composableBuilder(
    column: $table.externalWordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phonetic => $composableBuilder(
    column: $table.phonetic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUkUrl => $composableBuilder(
    column: $table.audioUkUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUsUrl => $composableBuilder(
    column: $table.audioUsUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shanbayUnknownTotal => $composableBuilder(
    column: $table.shanbayUnknownTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shanbayReportedCumulative => $composableBuilder(
    column: $table.shanbayReportedCumulative,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appWrongCount => $composableBuilder(
    column: $table.appWrongCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appReviewCount => $composableBuilder(
    column: $table.appReviewCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastWrongAt => $composableBuilder(
    column: $table.lastWrongAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wordSensesRefs(
    Expression<bool> Function($$WordSensesTableFilterComposer f) f,
  ) {
    final $$WordSensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordSenses,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordSensesTableFilterComposer(
            $db: $db,
            $table: $db.wordSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> wordReviewStatesRefs(
    Expression<bool> Function($$WordReviewStatesTableFilterComposer f) f,
  ) {
    final $$WordReviewStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordReviewStates,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordReviewStatesTableFilterComposer(
            $db: $db,
            $table: $db.wordReviewStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reviewEventsRefs(
    Expression<bool> Function($$ReviewEventsTableFilterComposer f) f,
  ) {
    final $$ReviewEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewEvents,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewEventsTableFilterComposer(
            $db: $db,
            $table: $db.reviewEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> shanbayDailyRecordsRefs(
    Expression<bool> Function($$ShanbayDailyRecordsTableFilterComposer f) f,
  ) {
    final $$ShanbayDailyRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shanbayDailyRecords,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShanbayDailyRecordsTableFilterComposer(
            $db: $db,
            $table: $db.shanbayDailyRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedWord => $composableBuilder(
    column: $table.normalizedWord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalWordId => $composableBuilder(
    column: $table.externalWordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phonetic => $composableBuilder(
    column: $table.phonetic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUkUrl => $composableBuilder(
    column: $table.audioUkUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUsUrl => $composableBuilder(
    column: $table.audioUsUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shanbayUnknownTotal => $composableBuilder(
    column: $table.shanbayUnknownTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shanbayReportedCumulative => $composableBuilder(
    column: $table.shanbayReportedCumulative,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appWrongCount => $composableBuilder(
    column: $table.appWrongCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appReviewCount => $composableBuilder(
    column: $table.appReviewCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastWrongAt => $composableBuilder(
    column: $table.lastWrongAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get normalizedWord => $composableBuilder(
    column: $table.normalizedWord,
    builder: (column) => column,
  );

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<int> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get externalWordId => $composableBuilder(
    column: $table.externalWordId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phonetic =>
      $composableBuilder(column: $table.phonetic, builder: (column) => column);

  GeneratedColumn<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioUkUrl => $composableBuilder(
    column: $table.audioUkUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioUsUrl => $composableBuilder(
    column: $table.audioUsUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get shanbayUnknownTotal => $composableBuilder(
    column: $table.shanbayUnknownTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shanbayReportedCumulative => $composableBuilder(
    column: $table.shanbayReportedCumulative,
    builder: (column) => column,
  );

  GeneratedColumn<int> get appWrongCount => $composableBuilder(
    column: $table.appWrongCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get appReviewCount => $composableBuilder(
    column: $table.appReviewCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastWrongAt => $composableBuilder(
    column: $table.lastWrongAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> wordSensesRefs<T extends Object>(
    Expression<T> Function($$WordSensesTableAnnotationComposer a) f,
  ) {
    final $$WordSensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordSenses,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordSensesTableAnnotationComposer(
            $db: $db,
            $table: $db.wordSenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> wordReviewStatesRefs<T extends Object>(
    Expression<T> Function($$WordReviewStatesTableAnnotationComposer a) f,
  ) {
    final $$WordReviewStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordReviewStates,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordReviewStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.wordReviewStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reviewEventsRefs<T extends Object>(
    Expression<T> Function($$ReviewEventsTableAnnotationComposer a) f,
  ) {
    final $$ReviewEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewEvents,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> shanbayDailyRecordsRefs<T extends Object>(
    Expression<T> Function($$ShanbayDailyRecordsTableAnnotationComposer a) f,
  ) {
    final $$ShanbayDailyRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shanbayDailyRecords,
          getReferencedColumn: (t) => t.wordId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShanbayDailyRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.shanbayDailyRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordsTable,
          Word,
          $$WordsTableFilterComposer,
          $$WordsTableOrderingComposer,
          $$WordsTableAnnotationComposer,
          $$WordsTableCreateCompanionBuilder,
          $$WordsTableUpdateCompanionBuilder,
          (Word, $$WordsTableReferences),
          Word,
          PrefetchHooks Function({
            bool wordSensesRefs,
            bool wordReviewStatesRefs,
            bool reviewEventsRefs,
            bool shanbayDailyRecordsRefs,
          })
        > {
  $$WordsTableTableManager(_$AppDatabase db, $WordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> normalizedWord = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> externalWordId = const Value.absent(),
                Value<String> phonetic = const Value.absent(),
                Value<String> phoneticUk = const Value.absent(),
                Value<String> phoneticUs = const Value.absent(),
                Value<String> audioUkUrl = const Value.absent(),
                Value<String> audioUsUrl = const Value.absent(),
                Value<String> translation = const Value.absent(),
                Value<String> definition = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> shanbayUnknownTotal = const Value.absent(),
                Value<int?> shanbayReportedCumulative = const Value.absent(),
                Value<int> appWrongCount = const Value.absent(),
                Value<int> appReviewCount = const Value.absent(),
                Value<DateTime?> lastWrongAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion(
                id: id,
                normalizedWord: normalizedWord,
                word: word,
                cardId: cardId,
                source: source,
                externalWordId: externalWordId,
                phonetic: phonetic,
                phoneticUk: phoneticUk,
                phoneticUs: phoneticUs,
                audioUkUrl: audioUkUrl,
                audioUsUrl: audioUsUrl,
                translation: translation,
                definition: definition,
                tags: tags,
                note: note,
                shanbayUnknownTotal: shanbayUnknownTotal,
                shanbayReportedCumulative: shanbayReportedCumulative,
                appWrongCount: appWrongCount,
                appReviewCount: appReviewCount,
                lastWrongAt: lastWrongAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String normalizedWord,
                required String word,
                required int cardId,
                Value<String> source = const Value.absent(),
                Value<String?> externalWordId = const Value.absent(),
                Value<String> phonetic = const Value.absent(),
                Value<String> phoneticUk = const Value.absent(),
                Value<String> phoneticUs = const Value.absent(),
                Value<String> audioUkUrl = const Value.absent(),
                Value<String> audioUsUrl = const Value.absent(),
                Value<String> translation = const Value.absent(),
                Value<String> definition = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> shanbayUnknownTotal = const Value.absent(),
                Value<int?> shanbayReportedCumulative = const Value.absent(),
                Value<int> appWrongCount = const Value.absent(),
                Value<int> appReviewCount = const Value.absent(),
                Value<DateTime?> lastWrongAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion.insert(
                id: id,
                normalizedWord: normalizedWord,
                word: word,
                cardId: cardId,
                source: source,
                externalWordId: externalWordId,
                phonetic: phonetic,
                phoneticUk: phoneticUk,
                phoneticUs: phoneticUs,
                audioUkUrl: audioUkUrl,
                audioUsUrl: audioUsUrl,
                translation: translation,
                definition: definition,
                tags: tags,
                note: note,
                shanbayUnknownTotal: shanbayUnknownTotal,
                shanbayReportedCumulative: shanbayReportedCumulative,
                appWrongCount: appWrongCount,
                appReviewCount: appReviewCount,
                lastWrongAt: lastWrongAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordsTable, Word>(table),
                  $$WordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                wordSensesRefs = false,
                wordReviewStatesRefs = false,
                reviewEventsRefs = false,
                shanbayDailyRecordsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (wordSensesRefs) db.wordSenses,
                    if (wordReviewStatesRefs) db.wordReviewStates,
                    if (reviewEventsRefs) db.reviewEvents,
                    if (shanbayDailyRecordsRefs) db.shanbayDailyRecords,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (wordSensesRefs)
                        await $_getPrefetchedDataByColumns<
                          Word,
                          $WordsTable,
                          WordSense,
                          $WordSensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._wordSensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).wordSensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                      if (wordReviewStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          Word,
                          $WordsTable,
                          WordReviewState,
                          $WordReviewStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._wordReviewStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).wordReviewStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                      if (reviewEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Word,
                          $WordsTable,
                          ReviewEvent,
                          $ReviewEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._reviewEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).reviewEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                      if (shanbayDailyRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Word,
                          $WordsTable,
                          ShanbayDailyRecord,
                          $ShanbayDailyRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._shanbayDailyRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).shanbayDailyRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordsTable,
      Word,
      $$WordsTableFilterComposer,
      $$WordsTableOrderingComposer,
      $$WordsTableAnnotationComposer,
      $$WordsTableCreateCompanionBuilder,
      $$WordsTableUpdateCompanionBuilder,
      (Word, $$WordsTableReferences),
      Word,
      PrefetchHooks Function({
        bool wordSensesRefs,
        bool wordReviewStatesRefs,
        bool reviewEventsRefs,
        bool shanbayDailyRecordsRefs,
      })
    >;
typedef $$WordSensesTableCreateCompanionBuilder = WordSensesCompanion Function({
  required String id,
  required String wordId,
  Value<String> language,
  Value<String> partOfSpeech,
  required String definition,
  Value<int> sortOrder,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$WordSensesTableUpdateCompanionBuilder = WordSensesCompanion Function({
  Value<String> id,
  Value<String> wordId,
  Value<String> language,
  Value<String> partOfSpeech,
  Value<String> definition,
  Value<int> sortOrder,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$WordSensesTableReferences
    extends BaseReferences<_$AppDatabase, $WordSensesTable, WordSense> {
  $$WordSensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('word_senses__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WordSensesTableFilterComposer
    extends Composer<_$AppDatabase, $WordSensesTable> {
  $$WordSensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordSensesTableOrderingComposer
    extends Composer<_$AppDatabase, $WordSensesTable> {
  $$WordSensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordSensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordSensesTable> {
  $$WordSensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordSensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordSensesTable,
          WordSense,
          $$WordSensesTableFilterComposer,
          $$WordSensesTableOrderingComposer,
          $$WordSensesTableAnnotationComposer,
          $$WordSensesTableCreateCompanionBuilder,
          $$WordSensesTableUpdateCompanionBuilder,
          (WordSense, $$WordSensesTableReferences),
          WordSense,
          PrefetchHooks Function({bool wordId})
        > {
  $$WordSensesTableTableManager(_$AppDatabase db, $WordSensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordSensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordSensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordSensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> wordId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> partOfSpeech = const Value.absent(),
                Value<String> definition = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordSensesCompanion(
                id: id,
                wordId: wordId,
                language: language,
                partOfSpeech: partOfSpeech,
                definition: definition,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wordId,
                Value<String> language = const Value.absent(),
                Value<String> partOfSpeech = const Value.absent(),
                required String definition,
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordSensesCompanion.insert(
                id: id,
                wordId: wordId,
                language: language,
                partOfSpeech: partOfSpeech,
                definition: definition,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordSensesTable, WordSense>(table),
                  $$WordSensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$WordSensesTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$WordSensesTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WordSensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordSensesTable,
      WordSense,
      $$WordSensesTableFilterComposer,
      $$WordSensesTableOrderingComposer,
      $$WordSensesTableAnnotationComposer,
      $$WordSensesTableCreateCompanionBuilder,
      $$WordSensesTableUpdateCompanionBuilder,
      (WordSense, $$WordSensesTableReferences),
      WordSense,
      PrefetchHooks Function({bool wordId})
    >;
typedef $$WordReviewStatesTableCreateCompanionBuilder =
    WordReviewStatesCompanion Function({
      required String wordId,
      required int cardId,
      Value<int> state,
      Value<int?> step,
      Value<double?> stability,
      Value<double?> difficulty,
      required DateTime dueAt,
      Value<DateTime?> lastReviewAt,
      Value<int> reviewCount,
      Value<int> lapseCount,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$WordReviewStatesTableUpdateCompanionBuilder =
    WordReviewStatesCompanion Function({
      Value<String> wordId,
      Value<int> cardId,
      Value<int> state,
      Value<int?> step,
      Value<double?> stability,
      Value<double?> difficulty,
      Value<DateTime> dueAt,
      Value<DateTime?> lastReviewAt,
      Value<int> reviewCount,
      Value<int> lapseCount,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$WordReviewStatesTableReferences
    extends
        BaseReferences<_$AppDatabase, $WordReviewStatesTable, WordReviewState> {
  $$WordReviewStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('word_review_states__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WordReviewStatesTableFilterComposer
    extends Composer<_$AppDatabase, $WordReviewStatesTable> {
  $$WordReviewStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapseCount => $composableBuilder(
    column: $table.lapseCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordReviewStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $WordReviewStatesTable> {
  $$WordReviewStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapseCount => $composableBuilder(
    column: $table.lapseCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordReviewStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordReviewStatesTable> {
  $$WordReviewStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<int> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lapseCount => $composableBuilder(
    column: $table.lapseCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordReviewStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordReviewStatesTable,
          WordReviewState,
          $$WordReviewStatesTableFilterComposer,
          $$WordReviewStatesTableOrderingComposer,
          $$WordReviewStatesTableAnnotationComposer,
          $$WordReviewStatesTableCreateCompanionBuilder,
          $$WordReviewStatesTableUpdateCompanionBuilder,
          (WordReviewState, $$WordReviewStatesTableReferences),
          WordReviewState,
          PrefetchHooks Function({bool wordId})
        > {
  $$WordReviewStatesTableTableManager(
    _$AppDatabase db,
    $WordReviewStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordReviewStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordReviewStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordReviewStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> wordId = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<int> state = const Value.absent(),
                Value<int?> step = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<DateTime?> lastReviewAt = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<int> lapseCount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordReviewStatesCompanion(
                wordId: wordId,
                cardId: cardId,
                state: state,
                step: step,
                stability: stability,
                difficulty: difficulty,
                dueAt: dueAt,
                lastReviewAt: lastReviewAt,
                reviewCount: reviewCount,
                lapseCount: lapseCount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wordId,
                required int cardId,
                Value<int> state = const Value.absent(),
                Value<int?> step = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                required DateTime dueAt,
                Value<DateTime?> lastReviewAt = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<int> lapseCount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordReviewStatesCompanion.insert(
                wordId: wordId,
                cardId: cardId,
                state: state,
                step: step,
                stability: stability,
                difficulty: difficulty,
                dueAt: dueAt,
                lastReviewAt: lastReviewAt,
                reviewCount: reviewCount,
                lapseCount: lapseCount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordReviewStatesTable, WordReviewState>(table),
                  $$WordReviewStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$WordReviewStatesTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$WordReviewStatesTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WordReviewStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordReviewStatesTable,
      WordReviewState,
      $$WordReviewStatesTableFilterComposer,
      $$WordReviewStatesTableOrderingComposer,
      $$WordReviewStatesTableAnnotationComposer,
      $$WordReviewStatesTableCreateCompanionBuilder,
      $$WordReviewStatesTableUpdateCompanionBuilder,
      (WordReviewState, $$WordReviewStatesTableReferences),
      WordReviewState,
      PrefetchHooks Function({bool wordId})
    >;
typedef $$ReviewEventsTableCreateCompanionBuilder =
    ReviewEventsCompanion Function({
      required String id,
      required String wordId,
      required int rating,
      required DateTime reviewedAt,
      Value<int?> durationMs,
      required int previousState,
      required int newState,
      required DateTime previousDueAt,
      required DateTime scheduledDueAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ReviewEventsTableUpdateCompanionBuilder =
    ReviewEventsCompanion Function({
      Value<String> id,
      Value<String> wordId,
      Value<int> rating,
      Value<DateTime> reviewedAt,
      Value<int?> durationMs,
      Value<int> previousState,
      Value<int> newState,
      Value<DateTime> previousDueAt,
      Value<DateTime> scheduledDueAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ReviewEventsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewEventsTable, ReviewEvent> {
  $$ReviewEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('review_events__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewEventsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewEventsTable> {
  $$ReviewEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousState => $composableBuilder(
    column: $table.previousState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newState => $composableBuilder(
    column: $table.newState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get previousDueAt => $composableBuilder(
    column: $table.previousDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledDueAt => $composableBuilder(
    column: $table.scheduledDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewEventsTable> {
  $$ReviewEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousState => $composableBuilder(
    column: $table.previousState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newState => $composableBuilder(
    column: $table.newState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get previousDueAt => $composableBuilder(
    column: $table.previousDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledDueAt => $composableBuilder(
    column: $table.scheduledDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewEventsTable> {
  $$ReviewEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousState => $composableBuilder(
    column: $table.previousState,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newState =>
      $composableBuilder(column: $table.newState, builder: (column) => column);

  GeneratedColumn<DateTime> get previousDueAt => $composableBuilder(
    column: $table.previousDueAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get scheduledDueAt => $composableBuilder(
    column: $table.scheduledDueAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewEventsTable,
          ReviewEvent,
          $$ReviewEventsTableFilterComposer,
          $$ReviewEventsTableOrderingComposer,
          $$ReviewEventsTableAnnotationComposer,
          $$ReviewEventsTableCreateCompanionBuilder,
          $$ReviewEventsTableUpdateCompanionBuilder,
          (ReviewEvent, $$ReviewEventsTableReferences),
          ReviewEvent,
          PrefetchHooks Function({bool wordId})
        > {
  $$ReviewEventsTableTableManager(_$AppDatabase db, $ReviewEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> wordId = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> previousState = const Value.absent(),
                Value<int> newState = const Value.absent(),
                Value<DateTime> previousDueAt = const Value.absent(),
                Value<DateTime> scheduledDueAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewEventsCompanion(
                id: id,
                wordId: wordId,
                rating: rating,
                reviewedAt: reviewedAt,
                durationMs: durationMs,
                previousState: previousState,
                newState: newState,
                previousDueAt: previousDueAt,
                scheduledDueAt: scheduledDueAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wordId,
                required int rating,
                required DateTime reviewedAt,
                Value<int?> durationMs = const Value.absent(),
                required int previousState,
                required int newState,
                required DateTime previousDueAt,
                required DateTime scheduledDueAt,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewEventsCompanion.insert(
                id: id,
                wordId: wordId,
                rating: rating,
                reviewedAt: reviewedAt,
                durationMs: durationMs,
                previousState: previousState,
                newState: newState,
                previousDueAt: previousDueAt,
                scheduledDueAt: scheduledDueAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewEventsTable, ReviewEvent>(table),
                  $$ReviewEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$ReviewEventsTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$ReviewEventsTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReviewEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewEventsTable,
      ReviewEvent,
      $$ReviewEventsTableFilterComposer,
      $$ReviewEventsTableOrderingComposer,
      $$ReviewEventsTableAnnotationComposer,
      $$ReviewEventsTableCreateCompanionBuilder,
      $$ReviewEventsTableUpdateCompanionBuilder,
      (ReviewEvent, $$ReviewEventsTableReferences),
      ReviewEvent,
      PrefetchHooks Function({bool wordId})
    >;
typedef $$ShanbayDailyRecordsTableCreateCompanionBuilder =
    ShanbayDailyRecordsCompanion Function({
      required String id,
      required String sourceDate,
      required String wordId,
      Value<String?> externalWordId,
      required int unknownCount,
      Value<int?> reportedCumulative,
      Value<String> bookName,
      Value<DateTime> capturedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$ShanbayDailyRecordsTableUpdateCompanionBuilder =
    ShanbayDailyRecordsCompanion Function({
      Value<String> id,
      Value<String> sourceDate,
      Value<String> wordId,
      Value<String?> externalWordId,
      Value<int> unknownCount,
      Value<int?> reportedCumulative,
      Value<String> bookName,
      Value<DateTime> capturedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ShanbayDailyRecordsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ShanbayDailyRecordsTable,
          ShanbayDailyRecord
        > {
  $$ShanbayDailyRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('shanbay_daily_records__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShanbayDailyRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ShanbayDailyRecordsTable> {
  $$ShanbayDailyRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDate => $composableBuilder(
    column: $table.sourceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalWordId => $composableBuilder(
    column: $table.externalWordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unknownCount => $composableBuilder(
    column: $table.unknownCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reportedCumulative => $composableBuilder(
    column: $table.reportedCumulative,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShanbayDailyRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShanbayDailyRecordsTable> {
  $$ShanbayDailyRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDate => $composableBuilder(
    column: $table.sourceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalWordId => $composableBuilder(
    column: $table.externalWordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unknownCount => $composableBuilder(
    column: $table.unknownCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reportedCumulative => $composableBuilder(
    column: $table.reportedCumulative,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShanbayDailyRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShanbayDailyRecordsTable> {
  $$ShanbayDailyRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceDate => $composableBuilder(
    column: $table.sourceDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalWordId => $composableBuilder(
    column: $table.externalWordId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unknownCount => $composableBuilder(
    column: $table.unknownCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reportedCumulative => $composableBuilder(
    column: $table.reportedCumulative,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bookName =>
      $composableBuilder(column: $table.bookName, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShanbayDailyRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShanbayDailyRecordsTable,
          ShanbayDailyRecord,
          $$ShanbayDailyRecordsTableFilterComposer,
          $$ShanbayDailyRecordsTableOrderingComposer,
          $$ShanbayDailyRecordsTableAnnotationComposer,
          $$ShanbayDailyRecordsTableCreateCompanionBuilder,
          $$ShanbayDailyRecordsTableUpdateCompanionBuilder,
          (ShanbayDailyRecord, $$ShanbayDailyRecordsTableReferences),
          ShanbayDailyRecord,
          PrefetchHooks Function({bool wordId})
        > {
  $$ShanbayDailyRecordsTableTableManager(
    _$AppDatabase db,
    $ShanbayDailyRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShanbayDailyRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShanbayDailyRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ShanbayDailyRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sourceDate = const Value.absent(),
                Value<String> wordId = const Value.absent(),
                Value<String?> externalWordId = const Value.absent(),
                Value<int> unknownCount = const Value.absent(),
                Value<int?> reportedCumulative = const Value.absent(),
                Value<String> bookName = const Value.absent(),
                Value<DateTime> capturedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShanbayDailyRecordsCompanion(
                id: id,
                sourceDate: sourceDate,
                wordId: wordId,
                externalWordId: externalWordId,
                unknownCount: unknownCount,
                reportedCumulative: reportedCumulative,
                bookName: bookName,
                capturedAt: capturedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sourceDate,
                required String wordId,
                Value<String?> externalWordId = const Value.absent(),
                required int unknownCount,
                Value<int?> reportedCumulative = const Value.absent(),
                Value<String> bookName = const Value.absent(),
                Value<DateTime> capturedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShanbayDailyRecordsCompanion.insert(
                id: id,
                sourceDate: sourceDate,
                wordId: wordId,
                externalWordId: externalWordId,
                unknownCount: unknownCount,
                reportedCumulative: reportedCumulative,
                bookName: bookName,
                capturedAt: capturedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShanbayDailyRecordsTable, ShanbayDailyRecord>(
                    table,
                  ),
                  $$ShanbayDailyRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$ShanbayDailyRecordsTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$ShanbayDailyRecordsTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ShanbayDailyRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShanbayDailyRecordsTable,
      ShanbayDailyRecord,
      $$ShanbayDailyRecordsTableFilterComposer,
      $$ShanbayDailyRecordsTableOrderingComposer,
      $$ShanbayDailyRecordsTableAnnotationComposer,
      $$ShanbayDailyRecordsTableCreateCompanionBuilder,
      $$ShanbayDailyRecordsTableUpdateCompanionBuilder,
      (ShanbayDailyRecord, $$ShanbayDailyRecordsTableReferences),
      ShanbayDailyRecord,
      PrefetchHooks Function({bool wordId})
    >;
typedef $$ImportBatchesTableCreateCompanionBuilder =
    ImportBatchesCompanion Function({
      required String id,
      required String fileName,
      Value<DateTime> importedAt,
      required int rowsRead,
      required int wordsCreated,
      required int recordsChanged,
      required int rowsSkipped,
      Value<int> rowid,
    });
typedef $$ImportBatchesTableUpdateCompanionBuilder =
    ImportBatchesCompanion Function({
      Value<String> id,
      Value<String> fileName,
      Value<DateTime> importedAt,
      Value<int> rowsRead,
      Value<int> wordsCreated,
      Value<int> recordsChanged,
      Value<int> rowsSkipped,
      Value<int> rowid,
    });

class $$ImportBatchesTableFilterComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowsRead => $composableBuilder(
    column: $table.rowsRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordsCreated => $composableBuilder(
    column: $table.wordsCreated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordsChanged => $composableBuilder(
    column: $table.recordsChanged,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowsSkipped => $composableBuilder(
    column: $table.rowsSkipped,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportBatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowsRead => $composableBuilder(
    column: $table.rowsRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordsCreated => $composableBuilder(
    column: $table.wordsCreated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordsChanged => $composableBuilder(
    column: $table.recordsChanged,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowsSkipped => $composableBuilder(
    column: $table.rowsSkipped,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportBatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rowsRead =>
      $composableBuilder(column: $table.rowsRead, builder: (column) => column);

  GeneratedColumn<int> get wordsCreated => $composableBuilder(
    column: $table.wordsCreated,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordsChanged => $composableBuilder(
    column: $table.recordsChanged,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rowsSkipped => $composableBuilder(
    column: $table.rowsSkipped,
    builder: (column) => column,
  );
}

class $$ImportBatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportBatchesTable,
          ImportBatche,
          $$ImportBatchesTableFilterComposer,
          $$ImportBatchesTableOrderingComposer,
          $$ImportBatchesTableAnnotationComposer,
          $$ImportBatchesTableCreateCompanionBuilder,
          $$ImportBatchesTableUpdateCompanionBuilder,
          (
            ImportBatche,
            BaseReferences<_$AppDatabase, $ImportBatchesTable, ImportBatche>,
          ),
          ImportBatche,
          PrefetchHooks Function()
        > {
  $$ImportBatchesTableTableManager(_$AppDatabase db, $ImportBatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
                Value<int> rowsRead = const Value.absent(),
                Value<int> wordsCreated = const Value.absent(),
                Value<int> recordsChanged = const Value.absent(),
                Value<int> rowsSkipped = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportBatchesCompanion(
                id: id,
                fileName: fileName,
                importedAt: importedAt,
                rowsRead: rowsRead,
                wordsCreated: wordsCreated,
                recordsChanged: recordsChanged,
                rowsSkipped: rowsSkipped,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fileName,
                Value<DateTime> importedAt = const Value.absent(),
                required int rowsRead,
                required int wordsCreated,
                required int recordsChanged,
                required int rowsSkipped,
                Value<int> rowid = const Value.absent(),
              }) => ImportBatchesCompanion.insert(
                id: id,
                fileName: fileName,
                importedAt: importedAt,
                rowsRead: rowsRead,
                wordsCreated: wordsCreated,
                recordsChanged: recordsChanged,
                rowsSkipped: rowsSkipped,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportBatchesTable, ImportBatche>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ImportBatchesTable,
                    ImportBatche
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportBatchesTable,
      ImportBatche,
      $$ImportBatchesTableFilterComposer,
      $$ImportBatchesTableOrderingComposer,
      $$ImportBatchesTableAnnotationComposer,
      $$ImportBatchesTableCreateCompanionBuilder,
      $$ImportBatchesTableUpdateCompanionBuilder,
      (
        ImportBatche,
        BaseReferences<_$AppDatabase, $ImportBatchesTable, ImportBatche>,
      ),
      ImportBatche,
      PrefetchHooks Function()
    >;
typedef $$StudySettingsTableCreateCompanionBuilder =
    StudySettingsCompanion Function({
      Value<int> id,
      Value<String> planMode,
      Value<int> dailyMinutes,
      Value<int> wordMinutes,
      Value<int> maxReviews,
      Value<int> maxNewWords,
      Value<double> desiredRetention,
      Value<int> maximumIntervalDays,
      Value<bool> reviewEnabled,
      Value<bool> readingEnabled,
      Value<String> audioAccent,
      Value<String> newWordOrder,
      Value<String> wordPlanMode,
      Value<DateTime> updatedAt,
    });
typedef $$StudySettingsTableUpdateCompanionBuilder =
    StudySettingsCompanion Function({
      Value<int> id,
      Value<String> planMode,
      Value<int> dailyMinutes,
      Value<int> wordMinutes,
      Value<int> maxReviews,
      Value<int> maxNewWords,
      Value<double> desiredRetention,
      Value<int> maximumIntervalDays,
      Value<bool> reviewEnabled,
      Value<bool> readingEnabled,
      Value<String> audioAccent,
      Value<String> newWordOrder,
      Value<String> wordPlanMode,
      Value<DateTime> updatedAt,
    });

class $$StudySettingsTableFilterComposer
    extends Composer<_$AppDatabase, $StudySettingsTable> {
  $$StudySettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planMode => $composableBuilder(
    column: $table.planMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordMinutes => $composableBuilder(
    column: $table.wordMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxReviews => $composableBuilder(
    column: $table.maxReviews,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxNewWords => $composableBuilder(
    column: $table.maxNewWords,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maximumIntervalDays => $composableBuilder(
    column: $table.maximumIntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reviewEnabled => $composableBuilder(
    column: $table.reviewEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get readingEnabled => $composableBuilder(
    column: $table.readingEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioAccent => $composableBuilder(
    column: $table.audioAccent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newWordOrder => $composableBuilder(
    column: $table.newWordOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordPlanMode => $composableBuilder(
    column: $table.wordPlanMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StudySettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudySettingsTable> {
  $$StudySettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planMode => $composableBuilder(
    column: $table.planMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordMinutes => $composableBuilder(
    column: $table.wordMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxReviews => $composableBuilder(
    column: $table.maxReviews,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxNewWords => $composableBuilder(
    column: $table.maxNewWords,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maximumIntervalDays => $composableBuilder(
    column: $table.maximumIntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reviewEnabled => $composableBuilder(
    column: $table.reviewEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get readingEnabled => $composableBuilder(
    column: $table.readingEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioAccent => $composableBuilder(
    column: $table.audioAccent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newWordOrder => $composableBuilder(
    column: $table.newWordOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordPlanMode => $composableBuilder(
    column: $table.wordPlanMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudySettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudySettingsTable> {
  $$StudySettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get planMode =>
      $composableBuilder(column: $table.planMode, builder: (column) => column);

  GeneratedColumn<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wordMinutes => $composableBuilder(
    column: $table.wordMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxReviews => $composableBuilder(
    column: $table.maxReviews,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxNewWords => $composableBuilder(
    column: $table.maxNewWords,
    builder: (column) => column,
  );

  GeneratedColumn<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maximumIntervalDays => $composableBuilder(
    column: $table.maximumIntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reviewEnabled => $composableBuilder(
    column: $table.reviewEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get readingEnabled => $composableBuilder(
    column: $table.readingEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioAccent => $composableBuilder(
    column: $table.audioAccent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get newWordOrder => $composableBuilder(
    column: $table.newWordOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wordPlanMode => $composableBuilder(
    column: $table.wordPlanMode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StudySettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudySettingsTable,
          StudySetting,
          $$StudySettingsTableFilterComposer,
          $$StudySettingsTableOrderingComposer,
          $$StudySettingsTableAnnotationComposer,
          $$StudySettingsTableCreateCompanionBuilder,
          $$StudySettingsTableUpdateCompanionBuilder,
          (
            StudySetting,
            BaseReferences<_$AppDatabase, $StudySettingsTable, StudySetting>,
          ),
          StudySetting,
          PrefetchHooks Function()
        > {
  $$StudySettingsTableTableManager(_$AppDatabase db, $StudySettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudySettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudySettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudySettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> planMode = const Value.absent(),
                Value<int> dailyMinutes = const Value.absent(),
                Value<int> wordMinutes = const Value.absent(),
                Value<int> maxReviews = const Value.absent(),
                Value<int> maxNewWords = const Value.absent(),
                Value<double> desiredRetention = const Value.absent(),
                Value<int> maximumIntervalDays = const Value.absent(),
                Value<bool> reviewEnabled = const Value.absent(),
                Value<bool> readingEnabled = const Value.absent(),
                Value<String> audioAccent = const Value.absent(),
                Value<String> newWordOrder = const Value.absent(),
                Value<String> wordPlanMode = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StudySettingsCompanion(
                id: id,
                planMode: planMode,
                dailyMinutes: dailyMinutes,
                wordMinutes: wordMinutes,
                maxReviews: maxReviews,
                maxNewWords: maxNewWords,
                desiredRetention: desiredRetention,
                maximumIntervalDays: maximumIntervalDays,
                reviewEnabled: reviewEnabled,
                readingEnabled: readingEnabled,
                audioAccent: audioAccent,
                newWordOrder: newWordOrder,
                wordPlanMode: wordPlanMode,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> planMode = const Value.absent(),
                Value<int> dailyMinutes = const Value.absent(),
                Value<int> wordMinutes = const Value.absent(),
                Value<int> maxReviews = const Value.absent(),
                Value<int> maxNewWords = const Value.absent(),
                Value<double> desiredRetention = const Value.absent(),
                Value<int> maximumIntervalDays = const Value.absent(),
                Value<bool> reviewEnabled = const Value.absent(),
                Value<bool> readingEnabled = const Value.absent(),
                Value<String> audioAccent = const Value.absent(),
                Value<String> newWordOrder = const Value.absent(),
                Value<String> wordPlanMode = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StudySettingsCompanion.insert(
                id: id,
                planMode: planMode,
                dailyMinutes: dailyMinutes,
                wordMinutes: wordMinutes,
                maxReviews: maxReviews,
                maxNewWords: maxNewWords,
                desiredRetention: desiredRetention,
                maximumIntervalDays: maximumIntervalDays,
                reviewEnabled: reviewEnabled,
                readingEnabled: readingEnabled,
                audioAccent: audioAccent,
                newWordOrder: newWordOrder,
                wordPlanMode: wordPlanMode,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudySettingsTable, StudySetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StudySettingsTable,
                    StudySetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StudySettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudySettingsTable,
      StudySetting,
      $$StudySettingsTableFilterComposer,
      $$StudySettingsTableOrderingComposer,
      $$StudySettingsTableAnnotationComposer,
      $$StudySettingsTableCreateCompanionBuilder,
      $$StudySettingsTableUpdateCompanionBuilder,
      (
        StudySetting,
        BaseReferences<_$AppDatabase, $StudySettingsTable, StudySetting>,
      ),
      StudySetting,
      PrefetchHooks Function()
    >;
typedef $$ArticlesTableCreateCompanionBuilder = ArticlesCompanion Function({
  required String id,
  required String title,
  required String body,
  Value<String> exerciseType,
  Value<String> level,
  Value<String> instructions,
  Value<String> sourceName,
  Value<String> sourceUrl,
  Value<int> wordCount,
  Value<String> generatedBy,
  Value<bool> validated,
  Value<DateTime?> updatedAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$ArticlesTableUpdateCompanionBuilder = ArticlesCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> body,
  Value<String> exerciseType,
  Value<String> level,
  Value<String> instructions,
  Value<String> sourceName,
  Value<String> sourceUrl,
  Value<int> wordCount,
  Value<String> generatedBy,
  Value<bool> validated,
  Value<DateTime?> updatedAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$ArticlesTableReferences
    extends BaseReferences<_$AppDatabase, $ArticlesTable, Article> {
  $$ArticlesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ArticleQuestionsTable, List<ArticleQuestion>>
  _articleQuestionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.articleQuestions,
    aliasName: 'articles__id__article_questions__article_id',
  );

  $$ArticleQuestionsTableProcessedTableManager get articleQuestionsRefs {
    final manager = $$ArticleQuestionsTableTableManager(
      $_db,
      $_db.articleQuestions,
    ).filter((f) => f.articleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _articleQuestionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReadingAttemptsTable, List<ReadingAttempt>>
  _readingAttemptsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.readingAttempts,
    aliasName: 'articles__id__reading_attempts__article_id',
  );

  $$ReadingAttemptsTableProcessedTableManager get readingAttemptsRefs {
    final manager = $$ReadingAttemptsTableTableManager(
      $_db,
      $_db.readingAttempts,
    ).filter((f) => f.articleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _readingAttemptsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ArticlesTableFilterComposer
    extends Composer<_$AppDatabase, $ArticlesTable> {
  $$ArticlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get generatedBy => $composableBuilder(
    column: $table.generatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get validated => $composableBuilder(
    column: $table.validated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> articleQuestionsRefs(
    Expression<bool> Function($$ArticleQuestionsTableFilterComposer f) f,
  ) {
    final $$ArticleQuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.articleQuestions,
      getReferencedColumn: (t) => t.articleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticleQuestionsTableFilterComposer(
            $db: $db,
            $table: $db.articleQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingAttemptsRefs(
    Expression<bool> Function($$ReadingAttemptsTableFilterComposer f) f,
  ) {
    final $$ReadingAttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingAttempts,
      getReferencedColumn: (t) => t.articleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingAttemptsTableFilterComposer(
            $db: $db,
            $table: $db.readingAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArticlesTableOrderingComposer
    extends Composer<_$AppDatabase, $ArticlesTable> {
  $$ArticlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get generatedBy => $composableBuilder(
    column: $table.generatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get validated => $composableBuilder(
    column: $table.validated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArticlesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArticlesTable> {
  $$ArticlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get generatedBy => $composableBuilder(
    column: $table.generatedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get validated =>
      $composableBuilder(column: $table.validated, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> articleQuestionsRefs<T extends Object>(
    Expression<T> Function($$ArticleQuestionsTableAnnotationComposer a) f,
  ) {
    final $$ArticleQuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.articleQuestions,
      getReferencedColumn: (t) => t.articleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticleQuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.articleQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingAttemptsRefs<T extends Object>(
    Expression<T> Function($$ReadingAttemptsTableAnnotationComposer a) f,
  ) {
    final $$ReadingAttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingAttempts,
      getReferencedColumn: (t) => t.articleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingAttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.readingAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArticlesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArticlesTable,
          Article,
          $$ArticlesTableFilterComposer,
          $$ArticlesTableOrderingComposer,
          $$ArticlesTableAnnotationComposer,
          $$ArticlesTableCreateCompanionBuilder,
          $$ArticlesTableUpdateCompanionBuilder,
          (Article, $$ArticlesTableReferences),
          Article,
          PrefetchHooks Function({
            bool articleQuestionsRefs,
            bool readingAttemptsRefs,
          })
        > {
  $$ArticlesTableTableManager(_$AppDatabase db, $ArticlesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArticlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArticlesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArticlesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> exerciseType = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<String> generatedBy = const Value.absent(),
                Value<bool> validated = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticlesCompanion(
                id: id,
                title: title,
                body: body,
                exerciseType: exerciseType,
                level: level,
                instructions: instructions,
                sourceName: sourceName,
                sourceUrl: sourceUrl,
                wordCount: wordCount,
                generatedBy: generatedBy,
                validated: validated,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String body,
                Value<String> exerciseType = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<String> generatedBy = const Value.absent(),
                Value<bool> validated = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticlesCompanion.insert(
                id: id,
                title: title,
                body: body,
                exerciseType: exerciseType,
                level: level,
                instructions: instructions,
                sourceName: sourceName,
                sourceUrl: sourceUrl,
                wordCount: wordCount,
                generatedBy: generatedBy,
                validated: validated,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArticlesTable, Article>(table),
                  $$ArticlesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({articleQuestionsRefs = false, readingAttemptsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (articleQuestionsRefs) db.articleQuestions,
                    if (readingAttemptsRefs) db.readingAttempts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (articleQuestionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Article,
                          $ArticlesTable,
                          ArticleQuestion,
                          $ArticleQuestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArticlesTableReferences
                              ._articleQuestionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArticlesTableReferences(
                                db,
                                table,
                                p0,
                              ).articleQuestionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'article_id',
                          typedResults: items,
                        ),
                      if (readingAttemptsRefs)
                        await $_getPrefetchedDataByColumns<
                          Article,
                          $ArticlesTable,
                          ReadingAttempt,
                          $ReadingAttemptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArticlesTableReferences
                              ._readingAttemptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArticlesTableReferences(
                                db,
                                table,
                                p0,
                              ).readingAttemptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'article_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ArticlesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArticlesTable,
      Article,
      $$ArticlesTableFilterComposer,
      $$ArticlesTableOrderingComposer,
      $$ArticlesTableAnnotationComposer,
      $$ArticlesTableCreateCompanionBuilder,
      $$ArticlesTableUpdateCompanionBuilder,
      (Article, $$ArticlesTableReferences),
      Article,
      PrefetchHooks Function({
        bool articleQuestionsRefs,
        bool readingAttemptsRefs,
      })
    >;
typedef $$ArticleQuestionsTableCreateCompanionBuilder =
    ArticleQuestionsCompanion Function({
      required String id,
      required String articleId,
      required int orderIndex,
      Value<String> type,
      required String stem,
      required String optionA,
      required String optionB,
      required String optionC,
      required String optionD,
      required int answerIndex,
      Value<String> evidence,
      Value<String> explanation,
      Value<String?> optionsJson,
      Value<DateTime?> createdAt,
      Value<int> rowid,
    });
typedef $$ArticleQuestionsTableUpdateCompanionBuilder =
    ArticleQuestionsCompanion Function({
      Value<String> id,
      Value<String> articleId,
      Value<int> orderIndex,
      Value<String> type,
      Value<String> stem,
      Value<String> optionA,
      Value<String> optionB,
      Value<String> optionC,
      Value<String> optionD,
      Value<int> answerIndex,
      Value<String> evidence,
      Value<String> explanation,
      Value<String?> optionsJson,
      Value<DateTime?> createdAt,
      Value<int> rowid,
    });

final class $$ArticleQuestionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ArticleQuestionsTable, ArticleQuestion> {
  $$ArticleQuestionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ArticlesTable _articleIdTable(_$AppDatabase db) =>
      db.articles.createAlias('article_questions__article_id__articles__id');

  $$ArticlesTableProcessedTableManager get articleId {
    final $_column = $_itemColumn<String>('article_id')!;

    final manager = $$ArticlesTableTableManager(
      $_db,
      $_db.articles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_articleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ArticleQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $ArticleQuestionsTable> {
  $$ArticleQuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionA => $composableBuilder(
    column: $table.optionA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionB => $composableBuilder(
    column: $table.optionB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionC => $composableBuilder(
    column: $table.optionC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionD => $composableBuilder(
    column: $table.optionD,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answerIndex => $composableBuilder(
    column: $table.answerIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get evidence => $composableBuilder(
    column: $table.evidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ArticlesTableFilterComposer get articleId {
    final $$ArticlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableFilterComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArticleQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ArticleQuestionsTable> {
  $$ArticleQuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionA => $composableBuilder(
    column: $table.optionA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionB => $composableBuilder(
    column: $table.optionB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionC => $composableBuilder(
    column: $table.optionC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionD => $composableBuilder(
    column: $table.optionD,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answerIndex => $composableBuilder(
    column: $table.answerIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get evidence => $composableBuilder(
    column: $table.evidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ArticlesTableOrderingComposer get articleId {
    final $$ArticlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableOrderingComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArticleQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArticleQuestionsTable> {
  $$ArticleQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get stem =>
      $composableBuilder(column: $table.stem, builder: (column) => column);

  GeneratedColumn<String> get optionA =>
      $composableBuilder(column: $table.optionA, builder: (column) => column);

  GeneratedColumn<String> get optionB =>
      $composableBuilder(column: $table.optionB, builder: (column) => column);

  GeneratedColumn<String> get optionC =>
      $composableBuilder(column: $table.optionC, builder: (column) => column);

  GeneratedColumn<String> get optionD =>
      $composableBuilder(column: $table.optionD, builder: (column) => column);

  GeneratedColumn<int> get answerIndex => $composableBuilder(
    column: $table.answerIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get evidence =>
      $composableBuilder(column: $table.evidence, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ArticlesTableAnnotationComposer get articleId {
    final $$ArticlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableAnnotationComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArticleQuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArticleQuestionsTable,
          ArticleQuestion,
          $$ArticleQuestionsTableFilterComposer,
          $$ArticleQuestionsTableOrderingComposer,
          $$ArticleQuestionsTableAnnotationComposer,
          $$ArticleQuestionsTableCreateCompanionBuilder,
          $$ArticleQuestionsTableUpdateCompanionBuilder,
          (ArticleQuestion, $$ArticleQuestionsTableReferences),
          ArticleQuestion,
          PrefetchHooks Function({bool articleId})
        > {
  $$ArticleQuestionsTableTableManager(
    _$AppDatabase db,
    $ArticleQuestionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArticleQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArticleQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArticleQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> articleId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> stem = const Value.absent(),
                Value<String> optionA = const Value.absent(),
                Value<String> optionB = const Value.absent(),
                Value<String> optionC = const Value.absent(),
                Value<String> optionD = const Value.absent(),
                Value<int> answerIndex = const Value.absent(),
                Value<String> evidence = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticleQuestionsCompanion(
                id: id,
                articleId: articleId,
                orderIndex: orderIndex,
                type: type,
                stem: stem,
                optionA: optionA,
                optionB: optionB,
                optionC: optionC,
                optionD: optionD,
                answerIndex: answerIndex,
                evidence: evidence,
                explanation: explanation,
                optionsJson: optionsJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String articleId,
                required int orderIndex,
                Value<String> type = const Value.absent(),
                required String stem,
                required String optionA,
                required String optionB,
                required String optionC,
                required String optionD,
                required int answerIndex,
                Value<String> evidence = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticleQuestionsCompanion.insert(
                id: id,
                articleId: articleId,
                orderIndex: orderIndex,
                type: type,
                stem: stem,
                optionA: optionA,
                optionB: optionB,
                optionC: optionC,
                optionD: optionD,
                answerIndex: answerIndex,
                evidence: evidence,
                explanation: explanation,
                optionsJson: optionsJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArticleQuestionsTable, ArticleQuestion>(table),
                  $$ArticleQuestionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({articleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (articleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.articleId,
                        referencedTable: $$ArticleQuestionsTableReferences
                            ._articleIdTable(db),
                        referencedColumn: $$ArticleQuestionsTableReferences
                            ._articleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ArticleQuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArticleQuestionsTable,
      ArticleQuestion,
      $$ArticleQuestionsTableFilterComposer,
      $$ArticleQuestionsTableOrderingComposer,
      $$ArticleQuestionsTableAnnotationComposer,
      $$ArticleQuestionsTableCreateCompanionBuilder,
      $$ArticleQuestionsTableUpdateCompanionBuilder,
      (ArticleQuestion, $$ArticleQuestionsTableReferences),
      ArticleQuestion,
      PrefetchHooks Function({bool articleId})
    >;
typedef $$ReadingAttemptsTableCreateCompanionBuilder =
    ReadingAttemptsCompanion Function({
      required String id,
      required String articleId,
      Value<String> answersJson,
      Value<int> correctCount,
      Value<int> totalCount,
      Value<int?> durationMs,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ReadingAttemptsTableUpdateCompanionBuilder =
    ReadingAttemptsCompanion Function({
      Value<String> id,
      Value<String> articleId,
      Value<String> answersJson,
      Value<int> correctCount,
      Value<int> totalCount,
      Value<int?> durationMs,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ReadingAttemptsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ReadingAttemptsTable, ReadingAttempt> {
  $$ReadingAttemptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ArticlesTable _articleIdTable(_$AppDatabase db) =>
      db.articles.createAlias('reading_attempts__article_id__articles__id');

  $$ArticlesTableProcessedTableManager get articleId {
    final $_column = $_itemColumn<String>('article_id')!;

    final manager = $$ArticlesTableTableManager(
      $_db,
      $_db.articles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_articleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingAttemptsTable> {
  $$ReadingAttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCount => $composableBuilder(
    column: $table.totalCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ArticlesTableFilterComposer get articleId {
    final $$ArticlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableFilterComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingAttemptsTable> {
  $$ReadingAttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCount => $composableBuilder(
    column: $table.totalCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ArticlesTableOrderingComposer get articleId {
    final $$ArticlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableOrderingComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingAttemptsTable> {
  $$ReadingAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCount => $composableBuilder(
    column: $table.totalCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ArticlesTableAnnotationComposer get articleId {
    final $$ArticlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.articleId,
      referencedTable: $db.articles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArticlesTableAnnotationComposer(
            $db: $db,
            $table: $db.articles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingAttemptsTable,
          ReadingAttempt,
          $$ReadingAttemptsTableFilterComposer,
          $$ReadingAttemptsTableOrderingComposer,
          $$ReadingAttemptsTableAnnotationComposer,
          $$ReadingAttemptsTableCreateCompanionBuilder,
          $$ReadingAttemptsTableUpdateCompanionBuilder,
          (ReadingAttempt, $$ReadingAttemptsTableReferences),
          ReadingAttempt,
          PrefetchHooks Function({bool articleId})
        > {
  $$ReadingAttemptsTableTableManager(
    _$AppDatabase db,
    $ReadingAttemptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> articleId = const Value.absent(),
                Value<String> answersJson = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> totalCount = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingAttemptsCompanion(
                id: id,
                articleId: articleId,
                answersJson: answersJson,
                correctCount: correctCount,
                totalCount: totalCount,
                durationMs: durationMs,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String articleId,
                Value<String> answersJson = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> totalCount = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingAttemptsCompanion.insert(
                id: id,
                articleId: articleId,
                answersJson: answersJson,
                correctCount: correctCount,
                totalCount: totalCount,
                durationMs: durationMs,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingAttemptsTable, ReadingAttempt>(table),
                  $$ReadingAttemptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({articleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (articleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.articleId,
                        referencedTable: $$ReadingAttemptsTableReferences
                            ._articleIdTable(db),
                        referencedColumn: $$ReadingAttemptsTableReferences
                            ._articleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReadingAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingAttemptsTable,
      ReadingAttempt,
      $$ReadingAttemptsTableFilterComposer,
      $$ReadingAttemptsTableOrderingComposer,
      $$ReadingAttemptsTableAnnotationComposer,
      $$ReadingAttemptsTableCreateCompanionBuilder,
      $$ReadingAttemptsTableUpdateCompanionBuilder,
      (ReadingAttempt, $$ReadingAttemptsTableReferences),
      ReadingAttempt,
      PrefetchHooks Function({bool articleId})
    >;
typedef $$WritingSessionsTableCreateCompanionBuilder =
    WritingSessionsCompanion Function({
      required String id,
      required String topic,
      required String promptCn,
      required String essay,
      Value<String> phrasesJson,
      Value<String> tipsJson,
      Value<String> generatedBy,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$WritingSessionsTableUpdateCompanionBuilder =
    WritingSessionsCompanion Function({
      Value<String> id,
      Value<String> topic,
      Value<String> promptCn,
      Value<String> essay,
      Value<String> phrasesJson,
      Value<String> tipsJson,
      Value<String> generatedBy,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$WritingSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $WritingSessionsTable> {
  $$WritingSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptCn => $composableBuilder(
    column: $table.promptCn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get essay => $composableBuilder(
    column: $table.essay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phrasesJson => $composableBuilder(
    column: $table.phrasesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipsJson => $composableBuilder(
    column: $table.tipsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get generatedBy => $composableBuilder(
    column: $table.generatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WritingSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WritingSessionsTable> {
  $$WritingSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptCn => $composableBuilder(
    column: $table.promptCn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get essay => $composableBuilder(
    column: $table.essay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phrasesJson => $composableBuilder(
    column: $table.phrasesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipsJson => $composableBuilder(
    column: $table.tipsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get generatedBy => $composableBuilder(
    column: $table.generatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WritingSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WritingSessionsTable> {
  $$WritingSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<String> get promptCn =>
      $composableBuilder(column: $table.promptCn, builder: (column) => column);

  GeneratedColumn<String> get essay =>
      $composableBuilder(column: $table.essay, builder: (column) => column);

  GeneratedColumn<String> get phrasesJson => $composableBuilder(
    column: $table.phrasesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipsJson =>
      $composableBuilder(column: $table.tipsJson, builder: (column) => column);

  GeneratedColumn<String> get generatedBy => $composableBuilder(
    column: $table.generatedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WritingSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WritingSessionsTable,
          WritingSession,
          $$WritingSessionsTableFilterComposer,
          $$WritingSessionsTableOrderingComposer,
          $$WritingSessionsTableAnnotationComposer,
          $$WritingSessionsTableCreateCompanionBuilder,
          $$WritingSessionsTableUpdateCompanionBuilder,
          (
            WritingSession,
            BaseReferences<
              _$AppDatabase,
              $WritingSessionsTable,
              WritingSession
            >,
          ),
          WritingSession,
          PrefetchHooks Function()
        > {
  $$WritingSessionsTableTableManager(
    _$AppDatabase db,
    $WritingSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WritingSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WritingSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WritingSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> topic = const Value.absent(),
                Value<String> promptCn = const Value.absent(),
                Value<String> essay = const Value.absent(),
                Value<String> phrasesJson = const Value.absent(),
                Value<String> tipsJson = const Value.absent(),
                Value<String> generatedBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WritingSessionsCompanion(
                id: id,
                topic: topic,
                promptCn: promptCn,
                essay: essay,
                phrasesJson: phrasesJson,
                tipsJson: tipsJson,
                generatedBy: generatedBy,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String topic,
                required String promptCn,
                required String essay,
                Value<String> phrasesJson = const Value.absent(),
                Value<String> tipsJson = const Value.absent(),
                Value<String> generatedBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WritingSessionsCompanion.insert(
                id: id,
                topic: topic,
                promptCn: promptCn,
                essay: essay,
                phrasesJson: phrasesJson,
                tipsJson: tipsJson,
                generatedBy: generatedBy,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WritingSessionsTable, WritingSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WritingSessionsTable,
                    WritingSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WritingSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WritingSessionsTable,
      WritingSession,
      $$WritingSessionsTableFilterComposer,
      $$WritingSessionsTableOrderingComposer,
      $$WritingSessionsTableAnnotationComposer,
      $$WritingSessionsTableCreateCompanionBuilder,
      $$WritingSessionsTableUpdateCompanionBuilder,
      (
        WritingSession,
        BaseReferences<_$AppDatabase, $WritingSessionsTable, WritingSession>,
      ),
      WritingSession,
      PrefetchHooks Function()
    >;
typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  required String id,
  required String kind,
  required String refId,
  required String title,
  Value<String> subtitle,
  Value<String> content,
  Value<String> note,
  Value<String?> extraJson,
  Value<int> isDeleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String> refId,
  Value<String> title,
  Value<String> subtitle,
  Value<String> content,
  Value<String> note,
  Value<String?> extraJson,
  Value<int> isDeleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$FavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extraJson => $composableBuilder(
    column: $table.extraJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extraJson => $composableBuilder(
    column: $table.extraJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get refId =>
      $composableBuilder(column: $table.refId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get extraJson =>
      $composableBuilder(column: $table.extraJson, builder: (column) => column);

  GeneratedColumn<int> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoritesTable,
          Favorite,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (Favorite, BaseReferences<_$AppDatabase, $FavoritesTable, Favorite>),
          Favorite,
          PrefetchHooks Function()
        > {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> refId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> subtitle = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> extraJson = const Value.absent(),
                Value<int> isDeleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion(
                id: id,
                kind: kind,
                refId: refId,
                title: title,
                subtitle: subtitle,
                content: content,
                note: note,
                extraJson: extraJson,
                isDeleted: isDeleted,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String refId,
                required String title,
                Value<String> subtitle = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> extraJson = const Value.absent(),
                Value<int> isDeleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion.insert(
                id: id,
                kind: kind,
                refId: refId,
                title: title,
                subtitle: subtitle,
                content: content,
                note: note,
                extraJson: extraJson,
                isDeleted: isDeleted,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoritesTable, Favorite>(table),
                  BaseReferences<_$AppDatabase, $FavoritesTable, Favorite>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoritesTable,
      Favorite,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (Favorite, BaseReferences<_$AppDatabase, $FavoritesTable, Favorite>),
      Favorite,
      PrefetchHooks Function()
    >;
typedef $$AnnotationsTableCreateCompanionBuilder =
    AnnotationsCompanion Function({
      required String id,
      required String refType,
      required String refId,
      required int startOffset,
      required int endOffset,
      required String selectedText,
      required String style,
      Value<int> isDeleted,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$AnnotationsTableUpdateCompanionBuilder =
    AnnotationsCompanion Function({
      Value<String> id,
      Value<String> refType,
      Value<String> refId,
      Value<int> startOffset,
      Value<int> endOffset,
      Value<String> selectedText,
      Value<String> style,
      Value<int> isDeleted,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AnnotationsTableFilterComposer
    extends Composer<_$AppDatabase, $AnnotationsTable> {
  $$AnnotationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refType => $composableBuilder(
    column: $table.refType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startOffset => $composableBuilder(
    column: $table.startOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endOffset => $composableBuilder(
    column: $table.endOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedText => $composableBuilder(
    column: $table.selectedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnnotationsTableOrderingComposer
    extends Composer<_$AppDatabase, $AnnotationsTable> {
  $$AnnotationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refType => $composableBuilder(
    column: $table.refType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startOffset => $composableBuilder(
    column: $table.startOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endOffset => $composableBuilder(
    column: $table.endOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedText => $composableBuilder(
    column: $table.selectedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnnotationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnnotationsTable> {
  $$AnnotationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get refType =>
      $composableBuilder(column: $table.refType, builder: (column) => column);

  GeneratedColumn<String> get refId =>
      $composableBuilder(column: $table.refId, builder: (column) => column);

  GeneratedColumn<int> get startOffset => $composableBuilder(
    column: $table.startOffset,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endOffset =>
      $composableBuilder(column: $table.endOffset, builder: (column) => column);

  GeneratedColumn<String> get selectedText => $composableBuilder(
    column: $table.selectedText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get style =>
      $composableBuilder(column: $table.style, builder: (column) => column);

  GeneratedColumn<int> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AnnotationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnnotationsTable,
          Annotation,
          $$AnnotationsTableFilterComposer,
          $$AnnotationsTableOrderingComposer,
          $$AnnotationsTableAnnotationComposer,
          $$AnnotationsTableCreateCompanionBuilder,
          $$AnnotationsTableUpdateCompanionBuilder,
          (
            Annotation,
            BaseReferences<_$AppDatabase, $AnnotationsTable, Annotation>,
          ),
          Annotation,
          PrefetchHooks Function()
        > {
  $$AnnotationsTableTableManager(_$AppDatabase db, $AnnotationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnnotationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnnotationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnnotationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> refType = const Value.absent(),
                Value<String> refId = const Value.absent(),
                Value<int> startOffset = const Value.absent(),
                Value<int> endOffset = const Value.absent(),
                Value<String> selectedText = const Value.absent(),
                Value<String> style = const Value.absent(),
                Value<int> isDeleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnnotationsCompanion(
                id: id,
                refType: refType,
                refId: refId,
                startOffset: startOffset,
                endOffset: endOffset,
                selectedText: selectedText,
                style: style,
                isDeleted: isDeleted,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String refType,
                required String refId,
                required int startOffset,
                required int endOffset,
                required String selectedText,
                required String style,
                Value<int> isDeleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnnotationsCompanion.insert(
                id: id,
                refType: refType,
                refId: refId,
                startOffset: startOffset,
                endOffset: endOffset,
                selectedText: selectedText,
                style: style,
                isDeleted: isDeleted,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnnotationsTable, Annotation>(table),
                  BaseReferences<_$AppDatabase, $AnnotationsTable, Annotation>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnnotationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnnotationsTable,
      Annotation,
      $$AnnotationsTableFilterComposer,
      $$AnnotationsTableOrderingComposer,
      $$AnnotationsTableAnnotationComposer,
      $$AnnotationsTableCreateCompanionBuilder,
      $$AnnotationsTableUpdateCompanionBuilder,
      (
        Annotation,
        BaseReferences<_$AppDatabase, $AnnotationsTable, Annotation>,
      ),
      Annotation,
      PrefetchHooks Function()
    >;
typedef $$DailyPostsTableCreateCompanionBuilder = DailyPostsCompanion Function({
  required String id,
  required String day,
  required String kind,
  required String title,
  Value<String> summary,
  required String body,
  Value<int> wordCount,
  Value<String> source,
  Value<int> sortOrder,
  Value<String> tag,
  Value<String> vocab,
  Value<String> sourceUrl,
  Value<String> sourceTitle,
  Value<String> sourceFingerprint,
  Value<DateTime?> readAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$DailyPostsTableUpdateCompanionBuilder = DailyPostsCompanion Function({
  Value<String> id,
  Value<String> day,
  Value<String> kind,
  Value<String> title,
  Value<String> summary,
  Value<String> body,
  Value<int> wordCount,
  Value<String> source,
  Value<int> sortOrder,
  Value<String> tag,
  Value<String> vocab,
  Value<String> sourceUrl,
  Value<String> sourceTitle,
  Value<String> sourceFingerprint,
  Value<DateTime?> readAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$DailyPostsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyPostsTable> {
  $$DailyPostsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vocab => $composableBuilder(
    column: $table.vocab,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceTitle => $composableBuilder(
    column: $table.sourceTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceFingerprint => $composableBuilder(
    column: $table.sourceFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyPostsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyPostsTable> {
  $$DailyPostsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vocab => $composableBuilder(
    column: $table.vocab,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceTitle => $composableBuilder(
    column: $table.sourceTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceFingerprint => $composableBuilder(
    column: $table.sourceFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyPostsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyPostsTable> {
  $$DailyPostsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<String> get vocab =>
      $composableBuilder(column: $table.vocab, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceTitle => $composableBuilder(
    column: $table.sourceTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceFingerprint => $composableBuilder(
    column: $table.sourceFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DailyPostsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyPostsTable,
          DailyPost,
          $$DailyPostsTableFilterComposer,
          $$DailyPostsTableOrderingComposer,
          $$DailyPostsTableAnnotationComposer,
          $$DailyPostsTableCreateCompanionBuilder,
          $$DailyPostsTableUpdateCompanionBuilder,
          (
            DailyPost,
            BaseReferences<_$AppDatabase, $DailyPostsTable, DailyPost>,
          ),
          DailyPost,
          PrefetchHooks Function()
        > {
  $$DailyPostsTableTableManager(_$AppDatabase db, $DailyPostsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyPostsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyPostsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyPostsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<String> vocab = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<String> sourceTitle = const Value.absent(),
                Value<String> sourceFingerprint = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyPostsCompanion(
                id: id,
                day: day,
                kind: kind,
                title: title,
                summary: summary,
                body: body,
                wordCount: wordCount,
                source: source,
                sortOrder: sortOrder,
                tag: tag,
                vocab: vocab,
                sourceUrl: sourceUrl,
                sourceTitle: sourceTitle,
                sourceFingerprint: sourceFingerprint,
                readAt: readAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String day,
                required String kind,
                required String title,
                Value<String> summary = const Value.absent(),
                required String body,
                Value<int> wordCount = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<String> vocab = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<String> sourceTitle = const Value.absent(),
                Value<String> sourceFingerprint = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyPostsCompanion.insert(
                id: id,
                day: day,
                kind: kind,
                title: title,
                summary: summary,
                body: body,
                wordCount: wordCount,
                source: source,
                sortOrder: sortOrder,
                tag: tag,
                vocab: vocab,
                sourceUrl: sourceUrl,
                sourceTitle: sourceTitle,
                sourceFingerprint: sourceFingerprint,
                readAt: readAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyPostsTable, DailyPost>(table),
                  BaseReferences<_$AppDatabase, $DailyPostsTable, DailyPost>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyPostsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyPostsTable,
      DailyPost,
      $$DailyPostsTableFilterComposer,
      $$DailyPostsTableOrderingComposer,
      $$DailyPostsTableAnnotationComposer,
      $$DailyPostsTableCreateCompanionBuilder,
      $$DailyPostsTableUpdateCompanionBuilder,
      (DailyPost, BaseReferences<_$AppDatabase, $DailyPostsTable, DailyPost>),
      DailyPost,
      PrefetchHooks Function()
    >;
typedef $$DailyWordPlansTableCreateCompanionBuilder =
    DailyWordPlansCompanion Function({
      required String day,
      required String wordIds,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$DailyWordPlansTableUpdateCompanionBuilder =
    DailyWordPlansCompanion Function({
      Value<String> day,
      Value<String> wordIds,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$DailyWordPlansTableFilterComposer
    extends Composer<_$AppDatabase, $DailyWordPlansTable> {
  $$DailyWordPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordIds => $composableBuilder(
    column: $table.wordIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyWordPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyWordPlansTable> {
  $$DailyWordPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordIds => $composableBuilder(
    column: $table.wordIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyWordPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyWordPlansTable> {
  $$DailyWordPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get wordIds =>
      $composableBuilder(column: $table.wordIds, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DailyWordPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyWordPlansTable,
          DailyWordPlan,
          $$DailyWordPlansTableFilterComposer,
          $$DailyWordPlansTableOrderingComposer,
          $$DailyWordPlansTableAnnotationComposer,
          $$DailyWordPlansTableCreateCompanionBuilder,
          $$DailyWordPlansTableUpdateCompanionBuilder,
          (
            DailyWordPlan,
            BaseReferences<_$AppDatabase, $DailyWordPlansTable, DailyWordPlan>,
          ),
          DailyWordPlan,
          PrefetchHooks Function()
        > {
  $$DailyWordPlansTableTableManager(
    _$AppDatabase db,
    $DailyWordPlansTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyWordPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyWordPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyWordPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> wordIds = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyWordPlansCompanion(
                day: day,
                wordIds: wordIds,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String wordIds,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyWordPlansCompanion.insert(
                day: day,
                wordIds: wordIds,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyWordPlansTable, DailyWordPlan>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyWordPlansTable,
                    DailyWordPlan
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyWordPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyWordPlansTable,
      DailyWordPlan,
      $$DailyWordPlansTableFilterComposer,
      $$DailyWordPlansTableOrderingComposer,
      $$DailyWordPlansTableAnnotationComposer,
      $$DailyWordPlansTableCreateCompanionBuilder,
      $$DailyWordPlansTableUpdateCompanionBuilder,
      (
        DailyWordPlan,
        BaseReferences<_$AppDatabase, $DailyWordPlansTable, DailyWordPlan>,
      ),
      DailyWordPlan,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTable,
          SyncStateData,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (
            SyncStateData,
            BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateData>,
          ),
          SyncStateData,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncStateCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SyncStateCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStateTable, SyncStateData>(table),
                  BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTable,
      SyncStateData,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (
        SyncStateData,
        BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateData>,
      ),
      SyncStateData,
      PrefetchHooks Function()
    >;
typedef $$DailyUsageTableCreateCompanionBuilder = DailyUsageCompanion Function({
  required String day,
  required String section,
  Value<int> seconds,
  Value<int> rowid,
});
typedef $$DailyUsageTableUpdateCompanionBuilder = DailyUsageCompanion Function({
  Value<String> day,
  Value<String> section,
  Value<int> seconds,
  Value<int> rowid,
});

class $$DailyUsageTableFilterComposer
    extends Composer<_$AppDatabase, $DailyUsageTable> {
  $$DailyUsageTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyUsageTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyUsageTable> {
  $$DailyUsageTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyUsageTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyUsageTable> {
  $$DailyUsageTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);
}

class $$DailyUsageTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyUsageTable,
          DailyUsageData,
          $$DailyUsageTableFilterComposer,
          $$DailyUsageTableOrderingComposer,
          $$DailyUsageTableAnnotationComposer,
          $$DailyUsageTableCreateCompanionBuilder,
          $$DailyUsageTableUpdateCompanionBuilder,
          (
            DailyUsageData,
            BaseReferences<_$AppDatabase, $DailyUsageTable, DailyUsageData>,
          ),
          DailyUsageData,
          PrefetchHooks Function()
        > {
  $$DailyUsageTableTableManager(_$AppDatabase db, $DailyUsageTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyUsageTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyUsageTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyUsageTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> section = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyUsageCompanion(
                day: day,
                section: section,
                seconds: seconds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String section,
                Value<int> seconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyUsageCompanion.insert(
                day: day,
                section: section,
                seconds: seconds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyUsageTable, DailyUsageData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyUsageTable,
                    DailyUsageData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyUsageTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyUsageTable,
      DailyUsageData,
      $$DailyUsageTableFilterComposer,
      $$DailyUsageTableOrderingComposer,
      $$DailyUsageTableAnnotationComposer,
      $$DailyUsageTableCreateCompanionBuilder,
      $$DailyUsageTableUpdateCompanionBuilder,
      (
        DailyUsageData,
        BaseReferences<_$AppDatabase, $DailyUsageTable, DailyUsageData>,
      ),
      DailyUsageData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$WordSensesTableTableManager get wordSenses =>
      $$WordSensesTableTableManager(_db, _db.wordSenses);
  $$WordReviewStatesTableTableManager get wordReviewStates =>
      $$WordReviewStatesTableTableManager(_db, _db.wordReviewStates);
  $$ReviewEventsTableTableManager get reviewEvents =>
      $$ReviewEventsTableTableManager(_db, _db.reviewEvents);
  $$ShanbayDailyRecordsTableTableManager get shanbayDailyRecords =>
      $$ShanbayDailyRecordsTableTableManager(_db, _db.shanbayDailyRecords);
  $$ImportBatchesTableTableManager get importBatches =>
      $$ImportBatchesTableTableManager(_db, _db.importBatches);
  $$StudySettingsTableTableManager get studySettings =>
      $$StudySettingsTableTableManager(_db, _db.studySettings);
  $$ArticlesTableTableManager get articles =>
      $$ArticlesTableTableManager(_db, _db.articles);
  $$ArticleQuestionsTableTableManager get articleQuestions =>
      $$ArticleQuestionsTableTableManager(_db, _db.articleQuestions);
  $$ReadingAttemptsTableTableManager get readingAttempts =>
      $$ReadingAttemptsTableTableManager(_db, _db.readingAttempts);
  $$WritingSessionsTableTableManager get writingSessions =>
      $$WritingSessionsTableTableManager(_db, _db.writingSessions);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$AnnotationsTableTableManager get annotations =>
      $$AnnotationsTableTableManager(_db, _db.annotations);
  $$DailyPostsTableTableManager get dailyPosts =>
      $$DailyPostsTableTableManager(_db, _db.dailyPosts);
  $$DailyWordPlansTableTableManager get dailyWordPlans =>
      $$DailyWordPlansTableTableManager(_db, _db.dailyWordPlans);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
  $$DailyUsageTableTableManager get dailyUsage =>
      $$DailyUsageTableTableManager(_db, _db.dailyUsage);
}
