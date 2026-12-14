import 'dart:convert';

// 构造函数保留公开参数名，依赖存入私有字段。
// ignore_for_file: prefer_initializing_formals

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../data/reading_repository.dart' show translationMarker;
import 'ai_config.dart';
import 'reading_generator.dart' show GenerationException;

/// 一篇待发布的外刊。
class DailyPostDraft {
  const DailyPostDraft({
    required this.id,
    required this.day,
    required this.kind,
    required this.title,
    required this.summary,
    required this.body,
    required this.wordCount,
    required this.source,
    required this.sortOrder,
  });

  final String id;
  final String day;
  final String kind;
  final String title;
  final String summary;
  final String body;
  final int wordCount;
  final String source;
  final int sortOrder;

  Map<String, dynamic> toRemote() => {
    'id': id,
    'day': day,
    'kind': kind,
    'title': title,
    'summary': summary,
    'body': body,
    'word_count': wordCount,
    'source': source,
    'sort_order': sortOrder,
  };
}

/// 生成每日外刊：新闻 180-260 词，故事 400-600 词，均带逐段中文翻译。
///
/// 只在本机（有 Key 的账号）调用，生成后由发布者上传到公共表；
/// 普通用户只读，不消耗自己的额度。
class DailyPostGenerator {
  DailyPostGenerator({required AiConfig config, Uuid? uuid})
    : _config = config,
      _uuid = uuid ?? const Uuid();

  final AiConfig _config;
  final Uuid _uuid;

  static const _commonRules = '''
通用要求：
1. 原创英文，不得照抄现成报道或小说；正文、标题不得出现中文。
2. 只输出 JSON，不要 markdown 代码块，不要解释。
3. translations 是与正文段落一一对应的中文翻译数组，段数必须与正文段落数相同。
''';

  Future<DailyPostDraft> generate({
    required bool news,
    required int index,
    String? id,
    String? day,
  }) async {
    final prompt = news ? _newsPrompt(index) : _storyPrompt();
    final content = await _request(prompt);
    final payload = _parse(content);

    final title = (payload['title'] as String? ?? '').trim();
    final summary = (payload['summary'] as String? ?? '').trim();
    final body = (payload['body'] as String? ?? '').trim();
    if (title.isEmpty || body.isEmpty) {
      throw GenerationException('生成结果缺少标题或正文');
    }

    final translations = [
      for (final item in (payload['translations'] as List? ?? const []))
        if (item is String && item.trim().isNotEmpty) item.trim(),
    ];
    final wordCount = RegExp(r"[A-Za-z][A-Za-z'-]*").allMatches(body).length;
    final minWords = news ? 120 : 300;
    final maxWords = news ? 360 : 800;
    if (wordCount < minWords || wordCount > maxWords) {
      throw GenerationException('正文长度异常（$wordCount 词），已丢弃');
    }

    final withTranslation = translations.isEmpty
        ? body
        : '$body$translationMarker${jsonEncode(translations)}';

    return DailyPostDraft(
      id: id ?? _uuid.v4(),
      day: day ?? _today(),
      kind: news ? 'news' : 'story',
      title: title,
      summary: summary,
      body: withTranslation,
      wordCount: wordCount,
      source: 'AI 改写 · 外刊风格',
      sortOrder: index,
    );
  }

  String _newsPrompt(int index) {
    final region = switch (index) {
      2 => '中国（国内视角，客观报道）',
      _ => '国际（欧美或亚洲）',
    };
    return '''
你是一位外刊编辑。请写一篇英文新闻报道（$region），供中国学生做每日阅读。

要求：
1. 180-260 词，标题 + 导语 + 两段细节 + 一句展望，结构像外刊短新闻。
2. 主题从科技、教育、环境、社会、经济、文化里选一个，不要与常见真题重复。
3. 语言自然，句子长短交替，允许从句，但不用冷僻词；不出现具体真实人物姓名。
4. 内容为原创改写，不照抄任何现有报道。
5. summary 是一句英文摘要（不超过 30 词）。

JSON：
{"title":"英文标题","summary":"英文摘要","body":"正文（段落之间空一行）","translations":["第一段中文","第二段中文", ...]}
$_commonRules''';
  }

  String _storyPrompt() {
    return '''
你是一位英文短篇故事作者。请写一个适合每日阅读的英文短故事。

要求：
1. 400-600 词，3-5 段，有起承转合，结尾留一点余味。
2. 题材轮换：中国民间故事、世界经典故事、现代生活小故事，三者选一，做英文重述，不要直译原文。
3. 语言干净，句子长短交替；不用冷僻词，不出现真实人物。
4. 故事里至少有一处对话。
5. summary 是一句英文摘要（不超过 30 词）。

JSON：
{"title":"英文标题","summary":"英文摘要","body":"正文（段落之间空一行）","translations":["第一段中文","第二段中文", ...]}
$_commonRules''';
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
                {'role': 'user', 'content': '请写一篇新的，主题不要和最近常见的内容重复。'},
              ],
              'temperature': 0.85,
            }),
          )
          .timeout(const Duration(seconds: 240));
      if (response.statusCode != 200) {
        throw GenerationException('接口返回 HTTP ${response.statusCode}');
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final content =
          data['choices']?[0]?['message']?['content']?.toString() ?? '';
      if (content.trim().isEmpty) throw GenerationException('模型返回了空内容');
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
      throw GenerationException('模型没有返回 JSON');
    }
    final decoded = jsonDecode(text.substring(start, end + 1));
    if (decoded is! Map<String, dynamic>) {
      throw GenerationException('模型返回的 JSON 结构不正确');
    }
    return decoded;
  }

  static String _today() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${now.year}-${two(now.month)}-${two(now.day)}';
  }
}
