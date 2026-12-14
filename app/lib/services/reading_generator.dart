import 'dart:convert';

// 构造函数使用公开参数名，依赖保存到私有字段。
// ignore_for_file: prefer_initializing_formals

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/reading_repository.dart';
import 'ai_config.dart';
import 'exam_level.dart';
import 'reading_types.dart';

class GenerationException implements Exception {
  GenerationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// 调用 OpenAI 兼容接口，生成文章与题目并落库。
///
/// 题型按考试区分（见 `reading_types.dart`）：
/// 四六级走仔细阅读 / 选词填空 / 长篇阅读；考研走阅读 / 完形 / 新题型。
/// 每种题型有独立的篇幅、题量、选项数和干扰项规则，落库结构一致。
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

  // -------------------------------------------------------------------------
  // 篇幅：跟考试大纲对齐
  // -------------------------------------------------------------------------

  String get _readingWords => switch (_level) {
    ExamLevel.cet4 => '280-330',
    ExamLevel.cet6 => '350-420',
    ExamLevel.english1 => '380-450',
    ExamLevel.english2 => '350-420',
  };

  String get _bankWords => _level == ExamLevel.cet4 ? '200-250' : '250-300';

  String get _longWords => _level == ExamLevel.cet4 ? '700-900' : '800-1000';

  static const _clozeWords = '240-280';
  static const _newTypeWords = '450-550';

  static const _commonRules = '''
通用要求：
1. 全部为原创英文，不得抄袭现成文章；正文、题干、选项不得出现中文。
2. 只输出 JSON，不要 markdown 代码块，不要任何解释性文字。
3. explanation、instructions 用中文，其余字段用英文。
4. 不使用冷僻词、专有名词堆砌或已经烂大街的真题题材。
5. JSON 顶层必须额外给出 translations：与正文段落一一对应的中文翻译数组，
   段数必须和正文段落数相同；正文里的 (1)、[41] 等空位在翻译里写成 ____。
   示例："translations":["第一段中文","第二段中文","第三段中文"]。
''';

  // -------------------------------------------------------------------------
  // 提示词
  // -------------------------------------------------------------------------

  String get _readingPrompt =>
      '''
你是一位${_level.examName}阅读命题专家，请按该考试大纲出一篇阅读并配 5 道四选一题。

文章要求：
1. $_readingWords 词，议论文或说明文，主题限定在社会、科技、教育、心理、经济、环境、文化。
2. 难度对标${_level.examName}：词汇不超出该考试常见范围，超纲词不超过 3 个且能从上下文推断。
3. 段落 4-6 段，每段一个要点；平均句长 20-28 词，至少 5 处从句、插入语或分词结构。
4. 必须有让步与转折，作者观点有明确倾向，不能通篇中立。

出题要求：
1. 恰好 5 题，每题 4 个选项（A-D）。
2. 题型配比从下面选一套，不要混用：
   A. 3 细节 + 1 推断 + 1 主旨（最常见）
   B. 2 细节 + 2 推断 + 1 词义句意
   C. 2 细节 + 1 推断 + 1 态度 + 1 主旨
   D. 3 细节 + 1 词义句意 + 1 推断
3. 题目顺序必须与行文顺序一致；主旨题放最后。
4. 细节题的依据必须是原文唯一一句；推断题至少依据两处信息；词义题考熟词僻义或指代。
5. 干扰项只用这四类：偷换概念、扩大范围、因果倒置、过度推断；不能出现明显荒谬或"以上都对/都不对"。
6. 四个选项长度、语法结构尽量平行；正确答案不能总是最长或最短。

JSON 格式：
{"title":"英文标题","body":"正文","questions":[{"type":"细节","stem":"题干（问句或补全句）","options":["选项A","选项B","选项C","选项D"],"answer":0,"evidence":"原文原句","explanation":"中文解析：正确依据 + 每个干扰项错在哪"}]}
''';

  String get _clozePrompt =>
      '''
你是一位${_level.examName}完形填空命题专家，请写一篇短文并设置 20 个空。

文章要求：
1. $_clozeWords 词，说明文或议论文，主题限定在社会、科技、教育、心理、环境。
2. 逻辑连贯，有明确的因果、转折、递进关系，方便设置逻辑衔接空。
3. 用 (1) 到 (20) 标出 20 个空，只标空，不要写答案。

出题要求：
1. 恰好 20 题，对应第 1 到第 20 空。
2. 每题 4 个选项，只有 1 个正确；四个选项词性一致、形式一致，干扰项在搭配或语义上要有迷惑性。
3. 考点分布：动词与搭配约 6 题，名词约 4 题，形容词副词约 4 题，逻辑衔接词约 3 题，介词与固定搭配约 3 题。
4. 同一空的四个选项不能出现两个都讲得通的情况；不能考拼写。
5. evidence 填该空所在的完整句子（含 (n) 标记）；explanation 用中文说明为什么不选另外三个。

JSON 格式：
{"title":"英文标题","body":"含 (1)...(20) 标记的正文","questions":[{"stem":"第 1 空","options":["A","B","C","D"],"answer":0,"evidence":"原句","explanation":"中文解析"}]}
''';

  String get _bankedPrompt =>
      '''
你是一位${_level.examName}选词填空（词汇理解）命题专家。

文章要求：
1. $_bankWords 词，说明文，主题限定在社会、科技、教育、心理、环境、文化。
2. 文章中删去 10 个词，用 (1) 到 (10) 标记，只标空，不要写答案。
3. 被删的词以实词为主：动词、名词、形容词、副词；至少 3 个空需要靠搭配或词性判断。

词库要求：
1. 给出 15 个词，编号 A 到 O；其中 10 个分别对应 10 个空，另外 5 个是干扰词。
2. 干扰词与正确词词性相同、难度接近，不能一眼看出。
3. wordBank 输出 15 条 {"letter":"A","word":"affect"}，顺序打乱，不要按词性分组。

出题要求：
1. 恰好 10 题，对应 (1)-(10)。
2. 每题的 options 固定是 15 个字母 ["A","B",...,"O"]，不要写单词。
3. answer 是正确词在词库中的序号（0 = A），10 个答案互不重复。
4. 一个词只能填一个空。
5. evidence 填该空所在整句；explanation 用中文说明词义、词性和搭配依据。

JSON 格式：
{"title":"英文标题","body":"含 (1)...(10) 标记的正文","wordBank":[{"letter":"A","word":"..."},...15 条],
 "questions":[{"stem":"第 1 空","options":["A","B","C","D","E","F","G","H","I","J","K","L","M","N","O"],"answer":0,"evidence":"原句","explanation":"中文解析"}]}
''';

  String get _matchingPrompt =>
      '''
你是一位${_level.examName}长篇阅读（段落信息匹配）命题专家。

文章要求：
1. $_longWords 词，分 6-8 个段落，段首用 "A. " "B. " "C. " 这样的字母连续标注。
2. 每个段落只讲一个侧面，段落之间不能靠同一句话出两题。
3. 主题限定在社会、科技、教育、心理、经济、环境、文化。

出题要求：
1. 恰好 10 个陈述句，编号 1-10；每题题干要写成英文陈述句，不是问句。
2. 题干必须对原文做同义改写，不能整句照抄。
3. 每题 options 是该文章的段落字母数组（例如 ["A","B","C","D","E","F","G"]），answer 是字母序号。
4. 每个段落至少被匹配一次，同一段落最多对应 2 题。
5. evidence 填对应段落里的原句；explanation 用中文指出题干关键词与原文的对应关系。

JSON 格式：
{"title":"英文标题","body":"A. ...\\n\\nB. ...\\n\\nC. ...","instructions":"将 1-10 与段落 A-G 匹配",
 "questions":[{"stem":"1. ...","options":["A","B","C","D","E","F","G"],"answer":2,"evidence":"原句","explanation":"中文解析"}]}
''';

  String get _sevenPrompt =>
      '''
你是一位${_level.examName}新题型（七选五）命题专家。

文章要求：
1. $_newTypeWords 词，说明文或议论文，结构清晰，有明显的小标题或并列层次。
2. 文中设置 5 个空，用 [41] 到 [45] 标记，每个空对应一个完整句子。
3. 空的位置要间隔开，不能连续两个空。

出题要求：
1. 给出 7 个备选句子，编号 A 到 G，其中 5 个正确、2 个干扰。
2. 干扰句必须与上下文主题相关但逻辑不符（指代错误、因果相反、层次错位），不能明显无关。
3. 5 个空共用同一组 7 个选项；answer 是该空正确选项在 A-G 中的序号（0 = A）。
4. 5 个空答案互不重复。
5. evidence 填该空前后的原文句子；explanation 用中文说明衔接依据（代词指代、逻辑连接、重复关键词）。

JSON 格式：
{"title":"英文标题","body":"含 [41]...[45] 标记的正文","instructions":"从 A-G 中为 41-45 选择最合适的句子",
 "questions":[{"stem":"第 41 空","options":["A句","B句","C句","D句","E句","F句","G句"],"answer":0,"evidence":"上下文句子","explanation":"中文解析"}]}
''';

  String get _matchingNewTypePrompt =>
      '''
你是一位${_level.examName}新题型（多项对应）命题专家。

文章要求：
1. $_newTypeWords 词，介绍 5 个人物、机构或观点，行文中明确标出 1-5 号对象。
2. 结构清晰，每个人物/观点占 1-2 段，信息不重复。

出题要求：
1. 给出 7 个概括项，编号 A 到 G，其中 5 个正确、2 个干扰；干扰项与主题相关但偷换细节。
2. 恰好 5 题，每题对应一个人物/观点；题干用英文陈述，例如 "1. ..."。
3. 每题的 options 都是这 7 个概括项；answer 是该题正确选项在 A-G 中的序号（0 = A）。
4. 5 个答案互不重复。
5. evidence 填原文里对应人物/观点的句子；explanation 用中文说明匹配依据。

JSON 格式：
{"title":"英文标题","body":"正文","instructions":"为 1-5 匹配 A-G 中最合适的概括",
 "questions":[{"stem":"1. ...","options":["A项","B项","C项","D项","E项","F项","G项"],"answer":0,"evidence":"原句","explanation":"中文解析"}]}
''';

  String get _systemPrompt {
    final label = readingTypeLabel(_level, _type);
    final prompt = switch (_type) {
      ExerciseType.reading => _readingPrompt,
      ExerciseType.cloze => _clozePrompt,
      ExerciseType.bankedCloze => _bankedPrompt,
      ExerciseType.matching => _matchingPrompt,
      ExerciseType.newType =>
        _level == ExamLevel.english2 ? _matchingNewTypePrompt : _sevenPrompt,
    };
    return '考试：${_level.examName}；题型：$label。\n$prompt\n$_commonRules';
  }

  /// 免费生成用：把提示词交给 Edge Function，由服务端用发布者的 Key 生成。
  String buildSystemPrompt() => _systemPrompt;

  String buildUserPrompt() =>
      '请生成一组新的${readingTypeLabel(_level, _type)}练习，主题不要与常见真题重复。';

  /// 第一步：只生成文章和逐段翻译。
  String buildArticleSystemPrompt() =>
      '$_systemPrompt\n'
      '重要：这次只生成文章部分。JSON 只包含 title、body、instructions（如有）、'
      'wordBank（如有）、translations；绝对不要输出 questions。';

  String buildArticleUserPrompt() => buildUserPrompt();

  /// 第二步：基于已经生成的文章出题。
  String buildQuestionsSystemPrompt({
    int start = 0,
    int count = 0,
    Set<int> usedAnswers = const {},
  }) {
    final label = readingTypeLabel(_level, _type);
    final total = _expectedQuestionCount;
    final size = count <= 0 ? total : count;
    final end = start + size;
    final specifics = switch (_type) {
      ExerciseType.reading =>
        '每题 4 个选项（A-D）；题型从细节、推断、主旨、态度、词义里搭配；主旨题放最后；'
            '干扰项用偷换概念、扩大范围、因果倒置、过度推断；不要出现“以上都对/都不对”。',
      ExerciseType.cloze =>
        '每题 4 个选项，词性一致；对应正文的 (${start + 1})-($end)；'
            'evidence 填该空所在整句；explanation 说明为什么不选另外三个。',
      ExerciseType.bankedCloze =>
        '每题选项固定为 15 个字母 ["A"..."O"]，不要写单词；'
            'evidence 填该空所在整句；explanation 说明词义、词性和搭配。'
            '${usedAnswers.isEmpty ? '' : '前面已经用过的答案字母：${usedAnswers.map((i) => String.fromCharCode(65 + i)).join('、')}；这次不要再用这些字母。'}',
      ExerciseType.matching =>
        '选项使用正文段落的字母编号（A、B、C…），数量与段落数一致；'
            'evidence 填对应段落的首句。'
            '${usedAnswers.isEmpty ? '' : '前面已经用过的段落字母：${usedAnswers.map((i) => String.fromCharCode(65 + i)).join('、')}；这次不要再用。'}',
      ExerciseType.newType =>
        '每题 7 个选项（A-G）；对应正文的 [${41 + start}]-[${41 + end - 1}]；'
            'evidence 填对应空白前后的原句。',
    };
    final range = size == total
        ? ''
        : '这次只出第 ${start + 1} 到 $end 题（全套共 $total 题），不要输出其他题。\n';
    return '''
你是${_level.examName}命题专家。根据用户给出的$label文章，出 $size 道题。

$range要求：
1. 只依据这篇文章，不要改写文章，不要添加文章没有的信息。
2. $specifics
3. explanation 用中文，说明正确依据和干扰项问题。
4. 只输出 JSON，不要 markdown，不要解释性文字。

JSON：
{"questions":[{"stem":"题干","options":["选项A","选项B"],"answer":0,"evidence":"原文依据","explanation":"中文解析"}]}
''';
  }

  String buildQuestionsUserPrompt(
    Map<String, dynamic> article, {
    int start = 0,
    int count = 0,
  }) {
    final body = (article['body'] ?? '').toString().trim();
    final instructions = (article['instructions'] ?? '').toString().trim();
    final total = _expectedQuestionCount;
    final size = count <= 0 ? total : count;
    final buffer = StringBuffer('文章正文：\n$body\n');
    if (instructions.isNotEmpty) {
      buffer.write('\n题目说明：$instructions\n');
    }
    if (size != total) {
      buffer.write('\n只出第 ${start + 1} 到 ${start + size} 题。');
    }
    buffer.write('\n请根据这篇文章出题。');
    return buffer.toString();
  }

  /// 解析第一步的文章部分，要求逐段翻译齐全。
  Map<String, dynamic> parseArticle(String raw) {
    final payload = _parse(raw);
    final title = (payload['title'] as String? ?? '').trim();
    final body = (payload['body'] as String? ?? '').trim();
    if (title.isEmpty || body.isEmpty) {
      throw GenerationException('这次生成的内容缺少标题或正文，已丢弃。');
    }
    if (_readTranslations(payload, body).isEmpty) {
      throw GenerationException('这次没有拿到逐段中文翻译，已丢弃。');
    }
    return payload;
  }

  List<dynamic> parseQuestions(String raw, {int? expectedCount}) {
    final payload = _parse(raw);
    final questions = payload['questions'];
    final expected = expectedCount ?? _expectedQuestionCount;
    if (questions is! List || questions.length != expected) {
      throw GenerationException(
        '题目数量应为 $expected 道，实际为 '
        '${questions is List ? questions.length : 0} 道，已丢弃。',
      );
    }
    return questions;
  }

  int get expectedQuestionCount => _expectedQuestionCount;

  /// 两部分都拿到后一次性入库，避免留下“有文章没题目”的半成品。
  Future<ReadingArticle> persistSplit(
    Map<String, dynamic> article,
    List<dynamic> questions,
  ) {
    return _persist({...article, 'questions': questions});
  }

  /// 免费生成拿到模型原始输出后，复用同一套校验与落库逻辑。
  Future<ReadingArticle> persistContent(String raw) async {
    final payload = _parse(raw);
    return _persist(payload);
  }

  // -------------------------------------------------------------------------
  // 生成流程
  // -------------------------------------------------------------------------

  Future<ReadingArticle> generate() async {
    if (!_config.isReadingUsable) {
      throw GenerationException('阅读类练习未启用，或接口配置不完整。请到设置页检查。');
    }
    var content = await _request(_systemPrompt);
    Map<String, dynamic> payload;
    try {
      payload = _parse(content);
    } on GenerationException {
      content = await _request(
        '$_systemPrompt\n上一次输出不是合法 JSON。请只输出 JSON，不要解释。',
      );
      payload = _parse(content);
    }
    await AiConfig.recordUsage();
    return _persist(payload);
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
                {
                  'role': 'user',
                  'content':
                      '请生成一组新的${readingTypeLabel(_level, _type)}练习，主题不要与常见真题重复。',
                },
              ],
              'temperature': 0.8,
              'max_tokens': 8000,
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
      throw GenerationException('这次生成的内容格式不对，再试一次？');
    }
    if (decoded is! Map<String, dynamic>) {
      throw GenerationException('模型返回的 JSON 结构不正确。');
    }
    return decoded;
  }

  // -------------------------------------------------------------------------
  // 校验规则（按题型）
  // -------------------------------------------------------------------------

  int get _expectedQuestionCount => switch (_type) {
    ExerciseType.reading => 5,
    ExerciseType.cloze => 20,
    ExerciseType.bankedCloze => 10,
    ExerciseType.matching => 10,
    ExerciseType.newType => 5,
  };

  int? get _expectedOptionCount => switch (_type) {
    ExerciseType.reading || ExerciseType.cloze => 4,
    ExerciseType.bankedCloze => 15,
    ExerciseType.newType => 7,
    // 长篇阅读的选项数等于段落数，6-8 段之间浮动。
    ExerciseType.matching => null,
  };

  /// 正文词数允许的范围；模型偶尔偏一点，不做精确卡死，但不能离谱。
  (int, int) get _wordRange => switch (_type) {
    ExerciseType.reading => switch (_level) {
      ExamLevel.cet4 => (220, 420),
      ExamLevel.cet6 => (280, 520),
      ExamLevel.english1 => (300, 560),
      ExamLevel.english2 => (280, 520),
    },
    ExerciseType.cloze => (160, 400),
    ExerciseType.bankedCloze => (140, 360),
    ExerciseType.matching => (420, 1200),
    ExerciseType.newType => (260, 760),
  };

  Future<ReadingArticle> _persist(Map<String, dynamic> payload) async {
    final title = (payload['title'] as String? ?? '').trim();
    final body = (payload['body'] as String? ?? '').trim();
    final instructions = (payload['instructions'] as String? ?? '').trim();
    final rawQuestions = payload['questions'];

    if (title.isEmpty || body.isEmpty) {
      throw GenerationException('生成的内容缺少标题或正文。');
    }

    final bank = _readBank(payload);

    final wordCount = RegExp(r"[A-Za-z][A-Za-z'-]*").allMatches(body).length;
    final (minWords, maxWords) = _wordRange;
    if (wordCount < minWords || wordCount > maxWords) {
      throw GenerationException(
        '正文长度异常（$wordCount 词，应在 $minWords-$maxWords 之间），已丢弃。',
      );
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

      if (stem.isEmpty || options == null || options.any((o) => o.isEmpty)) {
        throw GenerationException('第 ${index + 1} 题缺少题干或选项不完整。');
      }
      final expectedOptions = _expectedOptionCount;
      if (expectedOptions != null && options.length != expectedOptions) {
        throw GenerationException(
          '第 ${index + 1} 题应有 $expectedOptions 个选项，实际 ${options.length} 个。',
        );
      }
      if (expectedOptions == null &&
          (options.length < 5 || options.length > 9)) {
        throw GenerationException(
          '第 ${index + 1} 题的段落选项应为 5-9 个，实际 ${options.length} 个。',
        );
      }
      if (answer is! int || answer < 0 || answer >= options.length) {
        throw GenerationException('第 ${index + 1} 题答案编号无效。');
      }
      if (explanation.isEmpty) {
        throw GenerationException('第 ${index + 1} 题缺少解析。');
      }
      switch (_type) {
        case ExerciseType.newType:
        case ExerciseType.matching:
          if (!usedAnswers.add(answer)) {
            throw GenerationException('第 ${index + 1} 题与前面的答案重复，已丢弃。');
          }
        case ExerciseType.bankedCloze:
          // 一个词只能填一个空，答案必须互不相同。
          if (!usedAnswers.add(answer)) {
            throw GenerationException('选词填空出现重复答案，已丢弃。');
          }
        case ExerciseType.reading:
        case ExerciseType.cloze:
          break;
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

    if (_type == ExerciseType.matching) {
      final letters = questions.first['options'] as List;
      for (final question in questions) {
        final options = question['options'] as List;
        if (options.length != letters.length) {
          throw GenerationException('长篇阅读各题的段落选项数量不一致，已丢弃。');
        }
      }
    }
    if (_type == ExerciseType.bankedCloze) {
      usedAnswers.clear();
      for (final question in questions) {
        if (!usedAnswers.add(question['answer'] as int)) {
          throw GenerationException('选词填空出现重复答案，已丢弃。');
        }
      }
    }

    var storedBody = body;
    if (_type == ExerciseType.bankedCloze) {
      storedBody = '$body$wordBankMarker${jsonEncode(bank)}';
    }
    final translations = _readTranslations(payload, body);
    if (translations.isNotEmpty) {
      storedBody = '$storedBody$translationMarker${jsonEncode(translations)}';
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
              body: storedBody,
              wordCount: Value(wordCount),
              exerciseType: Value(_type.id),
              level: Value(_level.id),
              instructions: Value(instructions),
              sourceName: const Value('AI 原创 · 外刊风格'),
              generatedBy: Value(
                _config.model.isEmpty ? '免费额度' : _config.model,
              ),
              validated: const Value(true),
              updatedAt: Value(now),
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

  /// 选词填空的 15 个词；其他题型返回空表。
  Map<String, String> _readBank(Map<String, dynamic> payload) {
    if (_type != ExerciseType.bankedCloze) return const {};
    final raw = payload['wordBank'];
    if (raw is! List) {
      throw GenerationException('选词填空缺少 wordBank，已丢弃。');
    }
    final bank = <String, String>{};
    for (final item in raw) {
      if (item is! Map) continue;
      final letter = (item['letter'] ?? '').toString().trim().toUpperCase();
      final word = (item['word'] ?? '').toString().trim();
      if (letter.length != 1 || word.isEmpty) continue;
      if (bank.containsKey(letter)) {
        throw GenerationException('词库编号 $letter 重复，已丢弃。');
      }
      bank[letter] = word;
    }
    if (bank.length != 15) {
      throw GenerationException('词库应有 15 个词，实际 ${bank.length} 个，已丢弃。');
    }
    final expected = List.generate(15, (i) => String.fromCharCode(65 + i));
    if (!expected.every(bank.containsKey)) {
      throw GenerationException('词库编号必须从 A 到 O 连续，已丢弃。');
    }
    if (bank.values.toSet().length != bank.length) {
      throw GenerationException('词库出现重复单词，已丢弃。');
    }
    return bank;
  }

  /// 中文翻译：有就存下来。段数对不上时界面只按顺序显示能对上的部分，
  /// 总比整篇没有翻译好。
  List<String> _readTranslations(Map<String, dynamic> payload, String body) {
    final raw = payload['translations'];
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is String && item.trim().isNotEmpty) item.trim(),
    ];
  }

  static String _short(String value) =>
      value.length <= 300 ? value : '${value.substring(0, 300)}…';
}
