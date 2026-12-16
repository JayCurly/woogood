import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// 单词主表。
///
/// [id] 使用 UUID，为以后双端离线同步做准备；[cardId] 是 FSRS 需要的整数编号。
class Words extends Table {
  TextColumn get id => text()();
  TextColumn get normalizedWord => text().unique()();
  TextColumn get word => text()();
  IntColumn get cardId => integer().unique()();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get externalWordId => text().nullable()();
  TextColumn get phonetic => text().withDefault(const Constant(''))();
  TextColumn get phoneticUk => text().withDefault(const Constant(''))();
  TextColumn get phoneticUs => text().withDefault(const Constant(''))();
  TextColumn get audioUkUrl => text().withDefault(const Constant(''))();
  TextColumn get audioUsUrl => text().withDefault(const Constant(''))();
  TextColumn get translation => text().withDefault(const Constant(''))();
  TextColumn get definition => text().withDefault(const Constant(''))();
  TextColumn get tags => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// 扇贝每日“不认识”次数的自建累计值。
  IntColumn get shanbayUnknownTotal =>
      integer().withDefault(const Constant(0))();

  /// 扇贝返回的累计次数；累计不足 3 次时接口不返回，因此允许为空。
  IntColumn get shanbayReportedCumulative => integer().nullable()();

  /// 本 App 内的错误次数（选择“忘记”记一次）。
  IntColumn get appWrongCount => integer().withDefault(const Constant(0))();

  /// 本 App 内的有效复习次数。
  IntColumn get appReviewCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastWrongAt => dateTime().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  /// 软删除时间：删除的错词保留在本地和云端，30 天内可以在回收站恢复。
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 单词释义明细，通常来自扇贝词典，一个词按词性拆成多条。
class WordSenses extends Table {
  TextColumn get id => text()();
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get language => text().withDefault(const Constant('cn'))();
  TextColumn get partOfSpeech => text().withDefault(const Constant(''))();
  TextColumn get definition => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {wordId, language, partOfSpeech, definition},
  ];
}

/// 每个单词的 FSRS 调度状态。
class WordReviewStates extends Table {
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  IntColumn get cardId => integer()();
  IntColumn get state => integer().withDefault(const Constant(1))();
  IntColumn get step => integer().nullable()();
  RealColumn get stability => real().nullable()();
  RealColumn get difficulty => real().nullable()();
  DateTimeColumn get dueAt => dateTime()();
  DateTimeColumn get lastReviewAt => dateTime().nullable()();
  IntColumn get reviewCount => integer().withDefault(const Constant(0))();
  IntColumn get lapseCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {wordId};
}

/// 本 App 内每一次真实复习的追加记录。
class ReviewEvents extends Table {
  TextColumn get id => text()();
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  IntColumn get rating => integer()();
  DateTimeColumn get reviewedAt => dateTime()();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get previousState => integer()();
  IntColumn get newState => integer()();
  DateTimeColumn get previousDueAt => dateTime()();
  DateTimeColumn get scheduledDueAt => dateTime()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {id};
}

/// 扇贝每日快照中的“日期 + 单词”记录。
///
/// 唯一键保证同一文件重复导入不会重复累计。
class ShanbayDailyRecords extends Table {
  TextColumn get id => text()();
  TextColumn get sourceDate => text()();
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get externalWordId => text().nullable()();
  IntColumn get unknownCount => integer()();
  IntColumn get reportedCumulative => integer().nullable()();
  TextColumn get bookName => text().withDefault(const Constant(''))();
  DateTimeColumn get capturedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {sourceDate, wordId},
  ];
}

/// 每一次 CSV 导入的摘要。
class ImportBatches extends Table {
  TextColumn get id => text()();
  TextColumn get fileName => text()();
  DateTimeColumn get importedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  IntColumn get rowsRead => integer()();
  IntColumn get wordsCreated => integer()();
  IntColumn get recordsChanged => integer()();
  IntColumn get rowsSkipped => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 学习计划设置。单用户首版固定只有 id = 1 的一行。
class StudySettings extends Table {
  IntColumn get id => integer()();
  TextColumn get planMode => text().withDefault(const Constant('time'))();
  IntColumn get dailyMinutes => integer().withDefault(const Constant(45))();
  IntColumn get wordMinutes => integer().withDefault(const Constant(20))();
  IntColumn get maxReviews => integer().withDefault(const Constant(50))();
  IntColumn get maxNewWords => integer().withDefault(const Constant(10))();
  RealColumn get desiredRetention => real().withDefault(const Constant(0.9))();
  IntColumn get maximumIntervalDays =>
      integer().withDefault(const Constant(365))();
  BoolColumn get reviewEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get readingEnabled =>
      boolean().withDefault(const Constant(true))();

  /// 发音偏好：uk 英音 / us 美音。
  TextColumn get audioAccent => text().withDefault(const Constant('uk'))();

  /// 背词顺序：due_first 先旧后新 / random 随机混合 / ratio 按比例穿插。
  TextColumn get newWordOrder =>
      text().withDefault(const Constant('due_first'))();

  /// 背词计划模式：fixed 每天一次排好并锁定（默认）；fsrs 保留当天短期复习动态取词。
  TextColumn get wordPlanMode =>
      text().withDefault(const Constant('fixed'))();

  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {id};
}

/// 每日英文文章。
class Articles extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();

  /// 题型：reading 阅读理解 / cloze 完形填空 / newtype 新题型（七选五）。
  TextColumn get exerciseType =>
      text().withDefault(const Constant('reading'))();

  /// 生成时选择的学习难度（cet4/cet6/english2/english1）；旧文章为空。
  TextColumn get level => text().withDefault(const Constant(''))();
  TextColumn get instructions => text().withDefault(const Constant(''))();
  TextColumn get sourceName => text().withDefault(const Constant('AI 原创'))();
  TextColumn get sourceUrl => text().withDefault(const Constant(''))();
  IntColumn get wordCount => integer().withDefault(const Constant(0))();
  TextColumn get generatedBy => text().withDefault(const Constant(''))();
  BoolColumn get validated => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {id};
}

/// 文章配套的阅读题。
class ArticleQuestions extends Table {
  TextColumn get id => text()();
  TextColumn get articleId =>
      text().references(Articles, #id, onDelete: KeyAction.cascade)();
  IntColumn get orderIndex => integer()();
  TextColumn get type => text().withDefault(const Constant(''))();
  TextColumn get stem => text()();
  TextColumn get optionA => text()();
  TextColumn get optionB => text()();
  TextColumn get optionC => text()();
  TextColumn get optionD => text()();
  IntColumn get answerIndex => integer()();
  TextColumn get evidence => text().withDefault(const Constant(''))();
  TextColumn get explanation => text().withDefault(const Constant(''))();

  /// 选项超过 4 个时（如七选五的 A–G）存在这里，JSON 数组。
  TextColumn get optionsJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 一次阅读答题记录。
class ReadingAttempts extends Table {
  TextColumn get id => text()();
  TextColumn get articleId =>
      text().references(Articles, #id, onDelete: KeyAction.cascade)();
  TextColumn get answersJson => text().withDefault(const Constant('[]'))();
  IntColumn get correctCount => integer().withDefault(const Constant(0))();
  IntColumn get totalCount => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {id};
}

/// 每日写作素材：主题、范文、好词好句。
class WritingSessions extends Table {
  TextColumn get id => text()();
  TextColumn get topic => text()();
  TextColumn get promptCn => text()();
  TextColumn get essay => text()();
  TextColumn get phrasesJson => text().withDefault(const Constant('[]'))();
  TextColumn get tipsJson => text().withDefault(const Constant('[]'))();
  TextColumn get generatedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {id};
}

/// 阅读与范文上的批注（高亮 / 下划线）。
class Annotations extends Table {
  TextColumn get id => text()();
  TextColumn get refType => text()();
  TextColumn get refId => text()();
  IntColumn get startOffset => integer()();
  IntColumn get endOffset => integer()();
  TextColumn get selectedText => text()();
  TextColumn get style => text()();
  IntColumn get isDeleted => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {id};
}

/// 每日外刊（新闻/故事）：从云端拉取后缓存在本地，离线可读。
///
/// 不属于用户数据，不参与云同步；`readAt` 只记录本机阅读时间。
class DailyPosts extends Table {
  TextColumn get id => text()();
  TextColumn get day => text()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get summary => text().withDefault(const Constant(''))();
  TextColumn get body => text()();
  IntColumn get wordCount => integer().withDefault(const Constant(0))();
  TextColumn get source => text().withDefault(const Constant(''))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  /// 长按/话题标签：NEWS / DID YOU KNOW / ON THIS DAY / FEATURE；旧数据为空。
  TextColumn get tag => text().withDefault(const Constant(''))();

  /// 每段重点词/短语的 JSON 数组；旧文章为空。
  TextColumn get vocab => text().withDefault(const Constant(''))();

  /// 原始素材信息：用于跨文章去重和重新生成时排除重复新闻。
  TextColumn get sourceUrl => text().withDefault(const Constant(''))();
  TextColumn get sourceTitle => text().withDefault(const Constant(''))();
  TextColumn get sourceFingerprint => text().withDefault(const Constant(''))();
  DateTimeColumn get readAt => dateTime().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {id};
}

/// 固定每日计划模式：保存当天一次排好的单词名单，完成当天后不再自动追加。
class DailyWordPlans extends Table {
  /// 本地日期，格式 yyyy-MM-dd。
  TextColumn get day => text()();

  /// 当天计划里的单词 id 列表（JSON 数组，保持顺序）。
  TextColumn get wordIds => text()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {day};
}

/// 收藏夹：单词、好词好句、文章、题目统一存储。
///
/// [refId] 指向来源对象的编号；[content] 存收藏当时的文本快照，
/// 这样原文被删除后收藏仍然可读。
class Favorites extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get refId => text()();
  TextColumn get title => text()();
  TextColumn get subtitle => text().withDefault(const Constant(''))();
  TextColumn get content => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get extraJson => text().nullable()();
  IntColumn get isDeleted => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {kind, refId},
  ];
}

/// 云同步游标：记录每张表最后一次成功同步的时间点。
class SyncState extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// 每日各栏目的使用时长（只存本机，不参与云同步）。
class DailyUsage extends Table {
  /// 本地日期，格式 yyyy-MM-dd。
  TextColumn get day => text()();

  /// 栏目：words / practice / external。
  TextColumn get section => text()();
  IntColumn get seconds => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {day, section};
}

@DriftDatabase(
  tables: [
    Words,
    WordSenses,
    WordReviewStates,
    ReviewEvents,
    ShanbayDailyRecords,
    ImportBatches,
    StudySettings,
    Articles,
    ArticleQuestions,
    ReadingAttempts,
    WritingSessions,
    Favorites,
    Annotations,
    DailyPosts,
    DailyWordPlans,
    SyncState,
    DailyUsage,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// 游客库沿用旧文件名，升级安装不会丢数据；每个账号一个独立文件。
  static const guestName = 'kaoyan_english';

  static String nameFor(String scope) =>
      scope == 'guest' ? guestName : '$guestName-$scope';

  /// 按账号打开一个数据库文件（账号之间数据完全隔离）。
  static AppDatabase open(String scope) {
    return AppDatabase(
      driftDatabase(
        name: nameFor(scope),
        native: DriftNativeOptions(
          databaseDirectory: getApplicationSupportDirectory,
          setup: (database) {
            database.execute('PRAGMA foreign_keys = ON');
          },
        ),
      ),
    );
  }

  @override
  int get schemaVersion => 19;

  /// 注销账号时清空本机所有表（外键约束先关掉，避免删除顺序问题）。
  Future<void> wipeAll() async {
    await customStatement('PRAGMA foreign_keys = OFF');
    for (final table in allTables) {
      await customStatement('delete from ${table.actualTableName}');
    }
    await customStatement('PRAGMA foreign_keys = ON');
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(words, words.phoneticUk);
        await migrator.addColumn(words, words.phoneticUs);
        await migrator.addColumn(words, words.audioUkUrl);
        await migrator.addColumn(words, words.audioUsUrl);
        await migrator.createTable(wordSenses);
      }
      if (from < 3) {
        await migrator.addColumn(studySettings, studySettings.audioAccent);
      }
      if (from < 4) {
        await migrator.createTable(syncState);
      }
      if (from < 5) {
        await migrator.createTable(articles);
        await migrator.createTable(articleQuestions);
        await migrator.createTable(readingAttempts);
      }
      if (from < 6) {
        await migrator.addColumn(articleQuestions, articleQuestions.createdAt);
      }
      if (from < 7) {
        await migrator.createTable(writingSessions);
      }
      if (from < 8) {
        await migrator.addColumn(articles, articles.exerciseType);
        await migrator.addColumn(articles, articles.instructions);
        await migrator.addColumn(
          articleQuestions,
          articleQuestions.optionsJson,
        );
      }
      if (from < 9) {
        await migrator.createTable(favorites);
      }
      if (from < 10) {
        await migrator.createTable(annotations);
      }
      if (from < 11) {
        await migrator.addColumn(articles, articles.updatedAt);
        await customStatement(
          'update articles set updated_at = created_at where updated_at is null',
        );
      }
      if (from < 12) {
        await migrator.createTable(dailyPosts);
      }
      if (from < 13) {
        await migrator.addColumn(words, words.deletedAt);
      }
      if (from < 14) {
        await migrator.createTable(dailyUsage);
      }
      if (from < 15) {
        await migrator.addColumn(studySettings, studySettings.newWordOrder);
      }
      if (from < 16) {
        await migrator.addColumn(articles, articles.level);
      }
      if (from < 17) {
        await migrator.addColumn(dailyPosts, dailyPosts.tag);
      }
      if (from < 18) {
        await migrator.addColumn(dailyPosts, dailyPosts.vocab);
      }
      if (from < 19) {
        await migrator.addColumn(dailyPosts, dailyPosts.sourceUrl);
        await migrator.addColumn(dailyPosts, dailyPosts.sourceTitle);
        await migrator.addColumn(dailyPosts, dailyPosts.sourceFingerprint);
        await migrator.addColumn(studySettings, studySettings.wordPlanMode);
        await migrator.createTable(dailyWordPlans);
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'kaoyan_english',
      native: DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
        setup: (database) {
          database.execute('PRAGMA foreign_keys = ON');
        },
      ),
    );
  }
}
