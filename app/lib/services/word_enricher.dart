import 'dart:convert';

// 构造函数使用公开参数名，依赖保存到私有字段。
// ignore_for_file: prefer_initializing_formals

import 'package:http/http.dart' as http;

import 'ai_config.dart';

/// 用 AI 给词典缺失的生词补音标和中文释义。
class WordEnricher {
  WordEnricher({required AiConfig config}) : _config = config;

  final AiConfig _config;

  static const _prompt = '''
你是考研英语词典编辑。用户给一个英文单词或短语，请返回 JSON：
{"phonetic":"/.../","meaning":"中文释义"}
要求：
1. phonetic 用国际音标，带斜杠；短语可以给常见读法或留空。
2. meaning 用简洁中文，最多 30 字，写最常用的 1-2 个义项。
3. 只输出 JSON，不要解释。
''';

  Future<({String phonetic, String meaning})?> enrich(String text) async {
    if (!_config.isEnrichUsable) return null;
    final client = http.Client();
    try {
      final response = await client
          .post(
            Uri.parse(_config.chatCompletionsUrl),
            headers: _config.buildHeaders(),
            body: jsonEncode({
              'model': _config.model,
              'messages': [
                {'role': 'system', 'content': _prompt},
                {'role': 'user', 'content': text},
              ],
              'temperature': 0.2,
            }),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode != 200) return null;
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final content =
          body['choices']?[0]?['message']?['content']?.toString() ?? '';
      final start = content.indexOf('{');
      final end = content.lastIndexOf('}');
      if (start < 0 || end <= start) return null;
      final decoded = jsonDecode(content.substring(start, end + 1));
      if (decoded is! Map) return null;
      final phonetic = (decoded['phonetic'] ?? '').toString().trim();
      final meaning = (decoded['meaning'] ?? '').toString().trim();
      if (phonetic.isEmpty && meaning.isEmpty) return null;
      return (phonetic: phonetic, meaning: meaning);
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }
}
