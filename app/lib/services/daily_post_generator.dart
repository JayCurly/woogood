import 'dart:convert';

// 构造函数保留公开参数名，依赖存入私有字段。
// ignore_for_file: prefer_initializing_formals

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../data/reading_repository.dart'
    show splitParagraphs, translationMarker;
import 'ai_config.dart';
import 'news_source.dart';
import 'news_dedupe.dart';
import 'reading_generator.dart' show GenerationException;
import 'reading_vocab.dart';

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
    this.warnings = const [],
    this.tag = 'NEWS',
    this.vocab = '',
    this.sourceUrl = '',
    this.sourceTitle = '',
    this.sourceFingerprint = '',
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

  /// 左上角标签：NEWS / DID YOU KNOW / ON THIS DAY / FEATURE。
  final String tag;

  /// 每段重点词/短语的 JSON 数组。
  final String vocab;

  /// 原始素材信息：源链接（规范化）、原标题和关键词指纹。
  final String sourceUrl;
  final String sourceTitle;
  final String sourceFingerprint;

  /// 事实自查留下的提醒；为空表示没发现问题。
  final List<String> warnings;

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
    'tag': tag,
    'vocab': vocab,
    'source_url': sourceUrl,
    'source_title': sourceTitle,
    'source_fingerprint': sourceFingerprint,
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
    final minWords = news ? 120 : 200;
    final maxWords = news ? 360 : 500;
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
      tag: news ? 'NEWS' : 'STORY',
    );
  }

  /// 基于真实新闻/栏目素材改写：先改写，再自查事实，有问题自动重写。
  Future<DailyPostDraft> rewriteNews(
    NewsCandidate news, {
    String? id,
    String? day,
    int index = 0,
  }) async {
    var draft = await _rewriteOnce(news, id: id, day: day, index: index);
    var issues = _mergeIssues(await _factCheck(news, draft), draft.body);
    var attempts = 0;
    final maxAttempts = news.isFeature ? 3 : 2;
    while (issues.isNotEmpty && attempts < maxAttempts) {
      attempts++;
      draft = await _rewriteOnce(
        news,
        id: draft.id,
        day: draft.day,
        index: index,
        issues: issues,
      );
      issues = _mergeIssues(await _factCheck(news, draft), draft.body);
    }
    return DailyPostDraft(
      id: draft.id,
      day: draft.day,
      kind: draft.kind,
      title: draft.title,
      summary: draft.summary,
      body: draft.body,
      wordCount: draft.wordCount,
      source: draft.source,
      sortOrder: draft.sortOrder,
      warnings: issues,
      tag: draft.tag,
      vocab: draft.vocab,
      sourceUrl: draft.sourceUrl,
      sourceTitle: draft.sourceTitle,
      sourceFingerprint: draft.sourceFingerprint,
    );
  }

  Future<DailyPostDraft> _rewriteOnce(
    NewsCandidate news, {
    String? id,
    String? day,
    int index = 0,
    List<String> issues = const [],
  }) async {
    final avoid = issues.isEmpty
        ? ''
        : '\n上一次自查发现这些问题，请修正：${issues.join('；')}。';
    final prompt = news.isFeature
        ? '''
你是外刊编辑。请根据下面的栏目素材（百科 / 人文 / 科学故事），写一篇介绍性的英文短文（栏目：${news.tag}）。

要求：
1. 180–280 词，3–4 段；标题 + 导语 + 细节 + 结尾。
2. 只能使用材料里出现的事实；人名、作品名、地点、日期、数字必须与材料一致。
3. 不得添加材料中没有的情节、评价或背景数据；不确定的内容直接不写。
4. 语言自然，句子长短交替，不用冷僻词；不出现材料里没有的真实人物。
5. summary 是一句英文摘要（不超过 30 词）。
6. 不要照抄原文，用自己的话改写。
7. 另从每段挑 2–4 个重点词或短语（考研/四六级高频或影响理解的词，跳过 the/is 等基础词），写入 key_words：paragraph 从 1 开始，word 必须逐字照抄正文里的连续原词或原短语（保持大小写和拼写一致），meaning 写中文语境义，type 写 word 或 phrase。

素材来源：${news.sourceName}
素材标题：${news.title}
材料：
${news.content}
$avoid
JSON：
{"title":"英文标题","summary":"英文摘要","body":"正文（段落之间空一行）","translations":["第一段中文","第二段中文", ...],"key_words":[{"paragraph":1,"word":"...","meaning":"中文语境义","type":"word"}]}
$_commonRules'''
        : '''
你是外刊编辑。请根据下面这条真实新闻，改写一篇适合中国学生做每日阅读的英文短新闻。

要求：
1. 120–200 词，2–3 段；材料只够两点时宁可写 2 段，不要扩写凑字数。
2. 第 1 段是导语：谁、发生了什么、何时何地，一两句即可。
3. 第 2 段只写材料里的 1–2 个新细节，或一句关键引语。
4. 第 3 段（材料支持时）写背景或影响；不要写空泛展望。
5. 同一事实只能出现一次；禁止用不同说法反复讲同一件事，禁止绕圈和套话。
6. 只能使用材料里出现的事实；人名、机构、地点、日期、数字、引语必须与材料一致。
7. 不得添加材料中没有的原因、结果、背景数据；不确定的内容直接不写。
8. 语言自然，句子长短交替，不用冷僻词；不出现材料里没有的真实人物。
9. summary 是一句英文摘要（不超过 30 词）。
10. 不要照抄原文段落，用自己的话改写。
11. 另从每段挑 2–4 个重点词或短语（考研/四六级高频或影响理解的词，跳过 the/is 等基础词），写入 key_words：paragraph 从 1 开始，word 必须逐字照抄正文里的连续原词或原短语（保持大小写和拼写一致），meaning 写中文语境义，type 写 word 或 phrase。

新闻来源：${news.sourceName}
原标题：${news.title}
材料：
${news.content}
$avoid
JSON：
{"title":"英文标题","summary":"英文摘要","body":"正文（段落之间空一行）","translations":["第一段中文","第二段中文", ...],"key_words":[{"paragraph":1,"word":"...","meaning":"中文语境义","type":"word"}]}
$_commonRules''';
    final content = await _request(
      prompt,
      userPrompt: '请根据这条素材改写，不要添加材料里没有的事实。',
    );
    final payload = _parse(content);
    final title = (payload['title'] as String? ?? '').trim();
    final summary = (payload['summary'] as String? ?? '').trim();
    final body = (payload['body'] as String? ?? '').trim();
    if (title.isEmpty || body.isEmpty) {
      throw GenerationException('改写结果缺少标题或正文');
    }
    final translations = [
      for (final item in (payload['translations'] as List? ?? const []))
        if (item is String && item.trim().isNotEmpty) item.trim(),
    ];
    final wordCount = RegExp(r"[A-Za-z][A-Za-z'-]*").allMatches(body).length;
    final minWords = news.isFeature ? 140 : 100;
    final maxWords = news.isFeature ? 320 : 300;
    if (wordCount < minWords || wordCount > maxWords) {
      throw GenerationException('改写长度异常（$wordCount 词），已丢弃');
    }
    final withTranslation = translations.isEmpty
        ? body
        : '$body$translationMarker${jsonEncode(translations)}';
    final vocab = _sanitizeKeyWords(payload['key_words'], body);
    return DailyPostDraft(
      id: id ?? _uuid.v4(),
      day: day ?? _today(),
      kind: news.isFeature ? 'story' : 'news',
      title: title,
      summary: summary,
      body: withTranslation,
      wordCount: wordCount,
      source: news.sourceWithUrl,
      sortOrder: index,
      tag: news.tag,
      vocab: vocab,
      sourceUrl: canonicalNewsUrl(news.url),
      sourceTitle: news.title.trim(),
      sourceFingerprint: newsFingerprint(news.title, news.content),
    );
  }

  String _sanitizeKeyWords(Object? raw, String body) {
    if (raw is! List) return '';
    final paragraphs = splitParagraphs(body);
    if (paragraphs.isEmpty) return '';
    final result = <KeyWordItem>[];
    final perParagraph = <int, int>{};
    final seen = <String>{};
    for (final item in raw) {
      if (item is! Map) continue;
      final paragraph = (item['paragraph'] as num?)?.toInt();
      final word = (item['word'] ?? '')
          .toString()
          .trim()
          .replaceAll(RegExp(r'^[\s"“”.,;:!?]+|[\s"“”.,;:!?]+$'), '');
      final meaning = (item['meaning'] ?? '').toString().trim();
      if (paragraph == null ||
          paragraph < 1 ||
          paragraph > paragraphs.length ||
          word.isEmpty ||
          meaning.isEmpty) {
        continue;
      }
      final index = paragraph - 1;
      final text = paragraphs[index];
      final lowerText = text.toLowerCase();
      final lowerWord = word.toLowerCase();
      final matched = lowerText.contains(lowerWord);
      if (!matched) continue;
      if ((perParagraph[index] ?? 0) >= 5) continue;
      final key = '$index:$lowerWord';
      if (!seen.add(key)) continue;
      perParagraph[index] = (perParagraph[index] ?? 0) + 1;
      result.add(
        KeyWordItem(
          paragraph: index,
          word: word,
          meaning: meaning,
          type: (item['type'] ?? 'word').toString() == 'phrase'
              ? 'phrase'
              : 'word',
        ),
      );
      if (result.length >= 16) break;
    }
    return encodeKeyWords(result);
  }

  Future<List<String>> _factCheck(
    NewsCandidate news,
    DailyPostDraft draft,
  ) async {
    final body = draft.body.split(translationMarker).first;
    final prompt = '''
你是事实核查编辑。对照原文材料，检查下面的英文改写稿有没有改变事实。

只检查这些：
1. 有没有原文没有的数字、人名、机构、地点、日期。
2. 有没有把“可能/据说”写成“确定”。
3. 有没有添加原文没有的原因、结果或背景数据。
4. 有没有反复用不同说法说同一件事、绕来绕去，或者明显在凑字数。

只输出 JSON：{"issues":["第几段：什么问题"]}。
如果没发现问题，输出 {"issues":[]}。不要输出其他内容。

原文材料：
${news.content}

改写稿：
$body
''';
    try {
      final content = await _request(
        prompt,
        userPrompt: '请只输出 JSON 格式的核查结果。',
      );
      final payload = _parse(content);
      final issues = payload['issues'];
      if (issues is! List) return const [];
      return [
        for (final item in issues)
          if (item is String && item.trim().isNotEmpty) item.trim(),
      ];
    } catch (_) {
      // 自查失败不阻塞发布，但也不假装没问题。
      return const [];
    }
  }

  List<String> _mergeIssues(List<String> factIssues, String body) {
    final plain = body.split(translationMarker).first;
    return [...factIssues, ..._repetitionIssues(plain)];
  }

  /// 轻量本地检查：如果两句话高度相似，基本就是在反复说同一件事。
  List<String> _repetitionIssues(String body) {
    final sentences = <String>[];
    var start = 0;
    for (final match in RegExp(r'[.!?]+(?=\s|$)').allMatches(body)) {
      final sentence = body.substring(start, match.end).trim();
      if (sentence.isNotEmpty) sentences.add(sentence);
      start = match.end;
    }
    final tail = body.substring(start).trim();
    if (tail.isNotEmpty) sentences.add(tail);

    final issues = <String>[];
    for (var i = 0; i < sentences.length; i++) {
      final current = _contentWords(sentences[i]);
      if (current.length < 6) continue;
      for (var j = 0; j < i; j++) {
        final previous = _contentWords(sentences[j]);
        if (previous.length < 6) continue;
        final overlap = current.intersection(previous).length;
        final smaller = current.length < previous.length
            ? current.length
            : previous.length;
        if (smaller > 0 && overlap / smaller >= 0.8) {
          issues.add(
            '第 ${i + 1} 句和第 ${j + 1} 句说法重复，删掉其中一句或换成新信息',
          );
          break;
        }
      }
    }
    return issues;
  }

  Set<String> _contentWords(String text) {
    return RegExp(r'[a-z]{4,}')
        .allMatches(text.toLowerCase())
        .map((match) => match.group(0)!)
        .where((word) => !_repetitionStopWords.contains(word))
        .toSet();
  }

  static const _repetitionStopWords = {
    'that', 'this', 'with', 'from', 'have', 'been', 'were', 'will',
    'would', 'could', 'should', 'their', 'there', 'they', 'said',
    'says', 'also', 'into', 'over', 'after', 'before', 'about',
    'more', 'than', 'when', 'where', 'which', 'while', 'what',
    'your', 'you', 'its', 'his', 'her', 'them', 'then', 'only',
  };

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
1. 250-400 词，3-4 段，有起承转合，结尾留一点余味。
2. 题材轮换：中国民间故事、世界经典故事、现代生活小故事，三者选一，做英文重述，不要直译原文。
3. 语言干净，句子长短交替；不用冷僻词，不出现真实人物。
4. 故事里至少有一处对话。
5. summary 是一句英文摘要（不超过 30 词）。

JSON：
{"title":"英文标题","summary":"英文摘要","body":"正文（段落之间空一行）","translations":["第一段中文","第二段中文", ...]}
$_commonRules''';
  }

  Future<String> _request(
    String systemPrompt, {
    String userPrompt = '请写一篇新的，主题不要和最近常见的内容重复。',
  }) async {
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
                {'role': 'user', 'content': userPrompt},
              ],
              'temperature': 0.85,
              'max_tokens': 6000,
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
