import 'dart:convert';

// 构造函数使用公开参数名，依赖保存到私有字段。
// ignore_for_file: prefer_initializing_formals

import 'package:http/http.dart' as http;

import '../data/writing_repository.dart';
import 'exam_level.dart';
import 'ai_config.dart';
import 'reading_generator.dart' show GenerationException;

/// 生成每日写作素材：主题、题目、范文、好词好句和写作提示。
class WritingGenerator {
  WritingGenerator({
    required WritingRepository repository,
    required AiConfig config,
    ExamLevel level = ExamLevel.english1,
  }) : _repository = repository,
       _config = config,
       _level = level;

  final WritingRepository _repository;
  final AiConfig _config;
  final ExamLevel _level;

  String get _systemPrompt =>
      '''
你是一位${_level.examName}写作辅导老师。请为今天设计一份写作练习，包含主题、题目、范文、好词好句和写作提示。

本次题型：$_genre
字数要求：$_words 词（范文必须落在这个区间）
结构要求：$_structure
语言要求：难度对标${_level.examName}；允许复杂句，但不能生硬堆砌；至少 2 处使用从句或分词结构；不使用冷僻词。

要求：
1. topic 是中文主题，选一个具体角度（例如"线上学习对自律的影响"），不要空泛。
2. promptCn 是中文题目要求，100 字以内，包含 2-3 条写作提纲，并写明字数要求（$_words 词）。
3. essay 是英文范文，必须严格按上面的结构写，且词数在 $_words 之间。
4. phrases 给 5 条可直接用在作文里的表达，每条包含英文（可带 X 占位）、中文意思，以及 note——note 必须写明适用段落，格式如"适用于第一段描述现象"。
5. tips 给 3 条中文提示：本篇最容易拿分的地方、最容易失分的地方、结构与衔接上的一条建议。
6. 不要出现中文范文，不要输出任何解释性文字。

只输出 JSON：
{"topic":"中文主题","promptCn":"中文题目与提纲","essay":"英文范文","phrases":[{"en":"...","zh":"...","note":"..."}],"tips":["...","...","..."]}
''';

  /// 免费生成：提示词发给 Edge Function，由服务端调用发布者的 Key。
  String buildSystemPrompt() => _systemPrompt;

  String buildUserPrompt() => '请设计一份新的写作练习，主题不要与常见真题重复。';

  Future<WritingLesson> persistContent(String raw) async {
    final payload = _parse(raw);
    return _persist(payload);
  }

  String get _genre => switch (_level) {
    ExamLevel.cet4 || ExamLevel.cet6 => '命题议论文（可带应用文色彩）',
    ExamLevel.english1 => '图画作文（文字描述图画）',
    ExamLevel.english2 => '图表作文（文字描述图表）',
  };

  String get _words => switch (_level) {
    ExamLevel.cet4 => '120-180',
    ExamLevel.cet6 => '150-200',
    ExamLevel.english1 => '160-200',
    ExamLevel.english2 => '150-170',
  };

  String get _structure => switch (_level) {
    ExamLevel.cet4 || ExamLevel.cet6 => '三段：提出观点或描述现象 → 两条理由或原因 → 结论或建议',
    ExamLevel.english1 => '三段：描述图画内容并点明寓意 → 分析原因或影响（两条以上）→ 评论、建议或展望',
    ExamLevel.english2 => '三段：描述图表的关键数据与趋势 → 分析原因（两条以上）→ 结论或趋势判断',
  };

  Future<WritingLesson> generate() async {
    if (!_config.isWritingUsable) {
      throw GenerationException('写作素材未启用，或接口配置不完整。请到设置页检查。');
    }
    if (!await AiConfig.hasQuotaToday(_config.dailyLimit, kind: 'writing')) {
      throw GenerationException('今天的写作素材额度已用完（上限 ${_config.dailyLimit} 篇）。');
    }

    final content = await _request();
    final payload = _parse(content);
    final lesson = await _persist(payload);
    await AiConfig.recordUsage(kind: 'writing');
    return lesson;
  }

  Future<String> _request() async {
    final client = http.Client();
    try {
      final response = await client
          .post(
            Uri.parse(_config.chatCompletionsUrl),
            headers: _config.buildHeaders(),
            body: jsonEncode({
              'model': _config.model,
              'messages': [
                {'role': 'system', 'content': _systemPrompt},
                {'role': 'user', 'content': '请设计今天的写作练习，主题不要与常见的考研真题重复。'},
              ],
              'temperature': 0.85,
            }),
          )
          .timeout(const Duration(seconds: 180));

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

  Future<WritingLesson> _persist(Map<String, dynamic> payload) async {
    final topic = (payload['topic'] as String? ?? '').trim();
    final promptCn = (payload['promptCn'] as String? ?? '').trim();
    final essay = (payload['essay'] as String? ?? '').trim();

    if (topic.isEmpty || promptCn.isEmpty || essay.isEmpty) {
      throw GenerationException('生成结果缺少主题、题目或范文。');
    }

    final wordCount = RegExp(r"[A-Za-z][A-Za-z'-]*").allMatches(essay).length;
    // 长度只做宽松兜底：模型偶尔会略超字数，不该因此丢掉整篇。
    if (wordCount < 60 || wordCount > 600) {
      throw GenerationException('范文长度异常（$wordCount 词），已丢弃，请重试。');
    }

    final phrases = <WritingPhrase>[];
    final rawPhrases = payload['phrases'];
    if (rawPhrases is List) {
      for (final item in rawPhrases) {
        if (item is! Map) continue;
        final english = (item['en'] ?? '').toString().trim();
        if (english.isEmpty) continue;
        phrases.add(
          WritingPhrase(
            english: english,
            chinese: (item['zh'] ?? '').toString().trim(),
            note: (item['note'] ?? '').toString().trim(),
          ),
        );
      }
    }
    if (phrases.length < 3) {
      throw GenerationException('好词好句少于 3 条，已丢弃。');
    }

    final tips = <String>[];
    final rawTips = payload['tips'];
    if (rawTips is List) {
      for (final item in rawTips) {
        final text = item.toString().trim();
        if (text.isNotEmpty) tips.add(text);
      }
    }

    return _repository.save(
      topic: topic,
      promptCn: promptCn,
      essay: essay,
      phrases: phrases,
      tips: tips,
      generatedBy: _config.model,
    );
  }

  static String _short(String value) =>
      value.length <= 300 ? value : '${value.substring(0, 300)}…';
}
