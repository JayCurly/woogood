import 'dart:convert';

// 构造函数保留公开参数名，依赖存入私有字段。
// ignore_for_file: prefer_initializing_formals

import 'package:http/http.dart' as http;

import 'ai_config.dart';
import 'reading_generator.dart' show GenerationException;

/// 给已经生成过的文章补一份逐段中文翻译。
///
/// 只用于旧文章（生成时还没有 translations 字段）；会消耗一次 AI 额度。
class ArticleTranslator {
  ArticleTranslator({required AiConfig config}) : _config = config;

  final AiConfig _config;

  Future<List<String>> translate({
    required String title,
    required String body,
    required int paragraphs,
  }) async {
    final prompt =
        '''
你是一位英译中译者。把下面这篇文章逐段翻译成中文。

要求：
1. 严格按原文段落一一对应，输出 JSON：{"translations":["第 1 段译文","第 2 段译文", ...]}。
2. 本文一共 $paragraphs 段，translations 必须正好 $paragraphs 条，不得合并或拆分段落。
3. 原文里的 (1)、(2)、[41] 等空位标记保留编号，译文里写成 ____(1)、____(41)。
4. 只输出 JSON，不要解释，不要重复原文，不要 markdown 代码块。
''';

    final client = http.Client();
    try {
      final response = await client
          .post(
            Uri.parse(_config.chatCompletionsUrl),
            headers: _config.buildHeaders(),
            body: jsonEncode({
              'model': _config.model,
              'messages': [
                {'role': 'system', 'content': prompt},
                {'role': 'user', 'content': '$title\n\n$body'},
              ],
              'temperature': 0.3,
            }),
          )
          .timeout(const Duration(seconds: 180));

      if (response.statusCode != 200) {
        throw GenerationException('翻译接口返回 HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final content =
          decoded['choices']?[0]?['message']?['content']?.toString() ?? '';
      final translations = _parse(content);
      if (translations.isEmpty) {
        throw GenerationException('模型没有返回可用的翻译，请重试');
      }
      return translations;
    } on GenerationException {
      rethrow;
    } catch (error) {
      throw GenerationException('翻译失败：$error');
    } finally {
      client.close();
    }
  }

  List<String> _parse(String raw) {
    var text = raw.trim();
    if (text.startsWith('```')) {
      text = text.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '');
      final fence = text.lastIndexOf('```');
      if (fence >= 0) text = text.substring(0, fence);
    }
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) return const [];
    try {
      final decoded = jsonDecode(text.substring(start, end + 1));
      if (decoded is Map && decoded['translations'] is List) {
        return [
          for (final item in decoded['translations'] as List)
            if (item is String && item.trim().isNotEmpty) item.trim(),
        ];
      }
    } on FormatException {
      // 解析失败按没有译文处理。
    }
    return const [];
  }
}
