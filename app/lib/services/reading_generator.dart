import 'dart:convert';

// 构造函数使用公开参数名，依赖保存到私有字段。
// ignore_for_file: prefer_initializing_formals

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/reading_repository.dart';
import 'exam_level.dart';
import 'ai_config.dart';

class GenerationException implements Exception {
  GenerationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// 调用 OpenAI 兼容接口，生成文章与题目并落库。
///
/// 支持三种客观题：阅读理解、完形填空、七选五。三者的提示词和校验规则不同，
/// 但落库结构一致，便于统一展示与同步。
class ReadingGenerator {
  ReadingGenerator({
    required AppDatabase database,
    required ReadingRepository repository,
    required AiConfig config,
    required ExerciseType type,
    ExamLevel level = ExamLevel.english1,
    Uuid? uuid,
  }) : _db = database,
       _repository = repository,
       _config = config,
       _type = type,
       _level = level,
       _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final ReadingRepository _repository;
  final AiConfig _config;
  final ExerciseType _type;
  final ExamLevel _level;
  final Uuid _uuid;

  static const _commonRules = '''
通用要求：
1. 全部为原创英文，不得抄袭现成文章，不得出现中文正文。
2. 语言难度对标考研英语一：允许长句、从句嵌套、抽象名词，但不使用冷僻词。
3. 只输出 JSON，不要 markdown 代码块，不要任何解释性文字。
''';

  static const _readingPrompt = '''
你是一位考研英语一命题专家。请写一篇英文文章并出 5 道四选一题。

文章要求：
1. 380-460 词，议论文或说明文，主题限定在社会、科技、教育、心理、经济、环境、文化。
2. 平均句长 20-28 词，至少 6 处包含从句、插入语或分词结构。
3. 超纲词不超过 3 个，且必须能从上下文推断。
4. 必须包含让步与转折，便于出态度题与推理题。观点要有明确倾向，不能中立。

出题要求：
1. 恰好 5 题。题型从下面一套配比里选一套，不要混用多套：
   A. 3 道细节 + 1 道推断 + 1 道主旨（最常见）
   B. 2 道细节 + 2 道推断 + 1 道词义句意
   C. 2 道细节 + 1 道推断 + 1 道态度 + 1 道主旨
   D. 3 道细节 + 1 道词义句意 + 1 道推断
2. 题目顺序必须与文章行文顺序一致：第 1 题的依据在前半部分，最后一题的依据在后半部分；主旨题放最后。
3. 细节题必须能定位到原文唯一一句；推断题必须基于两处以上信息；词义题考熟词僻义或指代。
4. 干扰项要从以下四类里选：偷换概念、扩大范围、因果倒置、过度推断。不要出现明显荒谬的选项。
5. evidence 必须是正文里逐字复制的原句。
6. explanation 用中文，说明正确答案依据，并指出其他选项各属于哪类误读。

JSON 格式：
{"title":"英文标题","body":"正文","questions":[{"type":"细节","stem":"题干","options":["A内容","B内容","C内容","D内容"],"answer":0,"evidence":"原文原句","explanation":"中文解析"}]}
''';

  static const _clozePrompt = '''
你是一位考研英语一完形填空命题专家。请写一篇短文并设置 20 个空。

文章要求：
1. 220-280 词，说明文或议论文，主题限定在社会、科技、教育、心理、环境。
2. 逻辑连贯，有明确的因果、转折、递进关系，方便设置逻辑衔接空。
3. 文中用 (1) 到 (20) 标出 20 个空，空的位置用 (n) 表示，不要写答案。

出题要求：
1. 恰好 20 题，对应第 1 到第 20 空。
2. 每题 4 个选项，只有 1 个正确；干扰项要在词性、搭配、语义上具有迷惑性。
3. 考点分布：动词与搭配约 6 题，名词约 4 题，形容词副词约 4 题，逻辑衔接词约 3 题，介词与固定搭配约 3 题。
4. evidence 填该空所在的完整句子（含 (n) 标记）。
5. explanation 用中文说明为什么选它，并点出干扰项的问题，一句话即可。

JSON 格式：
{"title":"英文标题","body":"含 (1)...(20) 标记的正文","questions":[{"stem":"第 1 空","options":["A","B","C","D"],"answer":0,"evidence":"原句","explanation":"中文解析"}]}
''';

  static const _newTypePrompt = '''
你是一位考研英语一新题型（七选五）命题专家。

文章要求：
1. 300-380 词，说明文，结构清晰，有明显的小标题或并列层次。
2. 文中设置 5 个空，用 [41] 到 [45] 标记。每个空对应一个完整句子。

出题要求：
1. 给出 7 个备选句子，编号 A 到 G，其中 5 个正确、2 个干扰。
2. 干扰句必须与上下文主题相关但逻辑不符（如指代错误、因果相反、层次错位），不能明显无关。
3. 5 个空共用同一组 7 个选项，answer 是该空正确选项在 A-G 中的序号（0 表示 A）。
4. evidence 填该空前后的原文句子，用来说明上下文衔接。
5. explanation 用中文说明衔接依据（代词指代、逻辑连接、重复关键词等）。

JSON 格式：
{"title":"英文标题","body":"含 [41]...[45] 标记的正文","instructions":"从 A-G 中为 41-45 选择最合适的句子","questions":[{"stem":"第 41 空","options":["A句","B句","C句","D句","E句","F句","G句"],"answer":0,"evidence":"上下文句子","explanation":"中文解析"}]}
''';

  Future<ReadingArticle> generate() async {
    if (!_config.isReadingUsable) {
      throw GenerationException('阅读类练习未启用，或接口配置不完整。请到设置页检查。');
    }
    if (!await AiConfig.hasQuotaToday(_config.dailyLimit)) {
      throw GenerationException('今天的生成额度已用完（上限 ${_config.dailyLimit} 篇）。');
    }

    final content = await _request(_systemPrompt);
    await AiConfig.recordUsage();
    final payload = _parse(content);
    return _persist(payload);
  }

  String get _systemPrompt {
    final base = switch (_type) {
      ExerciseType.reading => _readingPrompt.replaceFirst(
        '380-460',
        _level.readingWords,
      ),
      ExerciseType.cloze => _clozePrompt,
      ExerciseType.newType => _newTypePrompt,
    };
    final tuned = '$base\n$_commonRules'.replaceAll('考研英语一', _level.examName);
    return '难度对标：${_level.examName}。\n$tuned';
  }

  Future<String> _request(String systemPrompt) async {
    final client = http.Client();
    try {
      final response = await client
          .post(
            Uri.parse(_config.chatCompletionsUrl),
            headers: _config.buildHeaders(),
            body: jsonEncode({
              'model': _config.model,
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                {'role': 'user', 'content': '请生成一组新的练习。主题不要与常见考研真题重复。'},
              ],
              'temperature': 0.8,
            }),
          )
          .timeout(const Duration(seconds: 240));

      if (response.statusCode != 200) {
        final body = utf8.decode(response.bodyBytes);
        throw GenerationException(
          '接口返回 HTTP ${response.statusCode}：${_short(body)}',
        );
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final content =
          body['choices']?[0]?['message']?['content']?.toString() ?? '';
      if (content.trim().isEmpty) {
        throw GenerationException('模型返回了空内容。');
      }
      return content;
    } on GenerationException {
      rethrow;
    } catch (error) {
      throw GenerationException('请求失败：$error');
    } finally {
      client.close();
    }
  }

  Map<String, dynamic> _parse(String raw) {
    var text = raw.trim();
    if (text.startsWith('```')) {
      text = text.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '');
      final fence = text.lastIndexOf('```');
      if (fence >= 0) text = text.substring(0, fence);
    }
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw GenerationException('模型没有返回 JSON 格式的内容。');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(text.substring(start, end + 1));
    } on FormatException {
      throw GenerationException('模型返回的 JSON 无法解析。');
    }
    if (decoded is! Map<String, dynamic>) {
      throw GenerationException('模型返回的 JSON 结构不正确。');
    }
    return decoded;
  }

  int get _expectedQuestionCount {
    switch (_type) {
      case ExerciseType.reading:
        return 5;
      case ExerciseType.cloze:
        return 20;
      case ExerciseType.newType:
        return 5;
    }
  }

  int get _expectedOptionCount {
    switch (_type) {
      case ExerciseType.reading:
      case ExerciseType.cloze:
        return 4;
      case ExerciseType.newType:
        return 7;
    }
  }

  Future<ReadingArticle> _persist(Map<String, dynamic> payload) async {
    final title = (payload['title'] as String? ?? '').trim();
    final body = (payload['body'] as String? ?? '').trim();
    final instructions = (payload['instructions'] as String? ?? '').trim();
    final rawQuestions = payload['questions'];

    if (title.isEmpty || body.isEmpty) {
      throw GenerationException('生成的内容缺少标题或正文。');
    }

    final wordCount = RegExp(r"[A-Za-z][A-Za-z'-]*").allMatches(body).length;
    if (wordCount < 100 || wordCount > 800) {
      throw GenerationException('正文长度异常（$wordCount 词），已丢弃。');
    }

    if (rawQuestions is! List ||
        rawQuestions.length != _expectedQuestionCount) {
      throw GenerationException(
        '题目数量应为 $_expectedQuestionCount 道，实际为 '
        '${rawQuestions is List ? rawQuestions.length : 0} 道，已丢弃。',
      );
    }

    final questions = <Map<String, dynamic>>[];
    final usedAnswers = <int>{};
    for (var index = 0; index < rawQuestions.length; index++) {
      final item = rawQuestions[index];
      if (item is! Map<String, dynamic>) {
        throw GenerationException('第 ${index + 1} 题格式错误。');
      }
      final stem = (item['stem'] as String? ?? '').trim();
      final options = (item['options'] as List?)
          ?.map((option) => option.toString().trim())
          .toList();
      final answer = item['answer'];
      final evidence = (item['evidence'] as String? ?? '').trim();
      final explanation = (item['explanation'] as String? ?? '').trim();

      if (stem.isEmpty ||
          options == null ||
          options.length != _expectedOptionCount ||
          options.any((option) => option.isEmpty)) {
        throw GenerationException('第 ${index + 1} 题缺少题干或选项不完整。');
      }
      if (answer is! int || answer < 0 || answer >= options.length) {
        throw GenerationException('第 ${index + 1} 题答案编号无效。');
      }
      if (explanation.isEmpty) {
        throw GenerationException('第 ${index + 1} 题缺少解析。');
      }
      if (_type == ExerciseType.newType && !usedAnswers.add(answer)) {
        throw GenerationException('七选五出现重复答案，已丢弃。');
      }

      questions.add({
        'stem': stem,
        'options': options,
        'answer': answer,
        'evidence': evidence,
        'explanation': explanation,
        'type': (item['type'] as String? ?? '').trim(),
      });
    }

    final articleId = _uuid.v4();
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await _db
          .into(_db.articles)
          .insert(
            ArticlesCompanion.insert(
              id: articleId,
              title: title,
              body: body,
              wordCount: Value(wordCount),
              exerciseType: Value(_type.id),
              instructions: Value(instructions),
              sourceName: const Value('AI 原创 · 外刊风格'),
              generatedBy: Value(_config.model),
              validated: const Value(true),
              createdAt: Value(now),
            ),
          );
      for (var index = 0; index < questions.length; index++) {
        final question = questions[index];
        final options = (question['options'] as List).cast<String>();
        await _db
            .into(_db.articleQuestions)
            .insert(
              ArticleQuestionsCompanion.insert(
                id: _uuid.v4(),
                articleId: articleId,
                orderIndex: index,
                stem: question['stem'] as String,
                optionA: options.isNotEmpty ? options[0] : '',
                optionB: options.length > 1 ? options[1] : '',
                optionC: options.length > 2 ? options[2] : '',
                optionD: options.length > 3 ? options[3] : '',
                answerIndex: question['answer'] as int,
                evidence: Value(question['evidence'] as String),
                explanation: Value(question['explanation'] as String),
                type: Value(question['type'] as String),
                optionsJson: Value(jsonEncode(options)),
                createdAt: Value(now),
              ),
            );
      }
    });

    return _repository.articleById(articleId);
  }

  static String _short(String value) =>
      value.length <= 300 ? value : '${value.substring(0, 300)}…';
}
