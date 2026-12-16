import 'dart:math' as math;

/// 外刊素材去重相关的小工具：源链接规范化、原始素材指纹和相似度判断。
///
/// 服务端 `news-feed` 里有一份等价实现，修改这里时请同步更新服务端。

const _newsStopWords = <String>{
  'the', 'and', 'with', 'from', 'that', 'this', 'have', 'has', 'had',
  'were', 'was', 'are', 'for', 'its', 'their', 'after', 'over', 'into',
  'about', 'more', 'than', 'will', 'would', 'could', 'should', 'been',
  'being', 'also', 'but', 'not', 'you', 'your', 'they', 'them', 'his',
  'her', 'she', 'him', 'who', 'what', 'when', 'where', 'which', 'while',
  'one', 'two', 'three', 'four', 'five', 'first', 'last', 'new', 'year',
  'years', 'day', 'days', 'week', 'weeks', 'month', 'months', 'today',
  'yesterday', 'tomorrow', 'said', 'says', 'say', 'told', 'according',
  'report', 'reports', 'reported', 'breaking', 'latest', 'live', 'update',
  'updates', 'news', 'video', 'watch', 'read', 'million', 'billion',
  'thousand', 'percent', 'government', 'country', 'countries', 'world',
  'global', 'amid', 'ahead', 'against', 'between', 'during', 'under',
  'before', 'through', 'across', 'around', 'without', 'within', 'since',
  'until', 'onto', 'upon', 'off', 'out', 'own', 'same', 'such', 'both',
  'each', 'other', 'others', 'some', 'many', 'most', 'much', 'very',
  'just', 'like', 'make', 'made', 'take', 'takes', 'taking', 'took',
  'comes', 'come', 'came', 'goes', 'going', 'went', 'gets', 'getting',
  'got', 'set', 'sets', 'tells', 'plan', 'plans', 'planned',
  'planning', 'may', 'might', 'must', 'shall', 'does', 'did',
  'doing', 'done', 'near', 'here', 'there', 'then', 'now', 'still',
  'already', 'however', 'though', 'although', 'because', 'why',
  'how', 'all', 'any', 'few', 'several', 'less', 'least',
  'big', 'large', 'small', 'high', 'low', 'long', 'short', 'good', 'bad',
};

final _newsWordPattern = RegExp(r'[a-z]{3,}');
final _newsAcronymPattern = RegExp(r'\b[A-Z]{2,6}\b');

/// 去除常见追踪参数后的规范链接，用于跨文章判断“是不是同一来源”。
String canonicalNewsUrl(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return '';
  try {
    final uri = Uri.parse(value);
    final host = uri.host.toLowerCase();
    if (host.isEmpty) return value.toLowerCase();
    var path = uri.path;
    if (path.length > 1 && path.endsWith('/')) {
      path = path.replaceFirst(RegExp(r'/+$'), '');
    }
    final kept = <String, String>{};
    uri.queryParameters.forEach((key, val) {
      final lower = key.toLowerCase();
      if (lower.startsWith('utm_') ||
          lower.startsWith('at_') ||
          lower.startsWith('mc_') ||
          lower.startsWith('ns_') ||
          lower.startsWith('ocid') ||
          lower == 'fbclid' ||
          lower == 'gclid' ||
          lower == 'ref' ||
          lower == 'cmp' ||
          lower == 'smid' ||
          lower == 'partner') {
        return;
      }
      kept[lower] = val;
    });
    final keys = kept.keys.toList()..sort();
    final query = keys.isEmpty
        ? ''
        : '?${keys.map((key) => '${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(kept[key]!)}').join('&')}';
    final scheme = uri.scheme.isEmpty ? 'https' : uri.scheme.toLowerCase();
    final port = uri.hasPort ? ':${uri.port}' : '';
    return '$scheme://$host$port$path$query';
  } catch (_) {
    return value.toLowerCase();
  }
}

/// 标题关键词（用于识别同一事件的不同媒体报道，也用于标题查重）。
List<String> newsTitleTokens(String text, {int max = 32}) {
  final tokens = <String>[];
  final seen = <String>{};
  void add(String word) {
    if (tokens.length >= max) return;
    if (_newsStopWords.contains(word)) return;
    if (seen.add(word)) tokens.add(word);
  }

  final lower = text.toLowerCase();
  for (final match in _newsWordPattern.allMatches(lower)) {
    add(match.group(0)!);
  }
  for (final match in _newsAcronymPattern.allMatches(text)) {
    add(match.group(0)!.toLowerCase());
  }
  return tokens;
}

/// 原始素材指纹：标题 + 正文里的关键词序列，最多 [max] 个。
String newsFingerprint(String title, String content, {int max = 160}) {
  final tokens = <String>[];
  final seen = <String>{};
  void add(String word) {
    if (tokens.length >= max) return;
    if (_newsStopWords.contains(word)) return;
    if (seen.add(word)) tokens.add(word);
  }

  final lower = '$title $content'.toLowerCase();
  for (final match in _newsWordPattern.allMatches(lower)) {
    add(match.group(0)!);
  }
  for (final match in _newsAcronymPattern.allMatches('$title $content')) {
    add(match.group(0)!.toLowerCase());
  }
  return tokens.join(' ');
}

Set<String> newsFingerprintTokens(String fingerprint) {
  if (fingerprint.trim().isEmpty) return const {};
  return fingerprint
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toSet();
}

double newsJaccard(Set<String> a, Set<String> b) {
  if (a.isEmpty || b.isEmpty) return 0;
  var intersection = 0;
  for (final item in a) {
    if (b.contains(item)) intersection++;
  }
  final union = a.length + b.length - intersection;
  if (union <= 0) return 0;
  return intersection / union;
}

/// 标题是否在说同一件事（共享 2 个以上关键词，且有足够覆盖率）。
bool newsTitleSimilar(String a, String b) {
  final left = newsTitleTokens(a).toSet();
  final right = newsTitleTokens(b).toSet();
  if (left.isEmpty || right.isEmpty) return false;
  var intersection = 0;
  for (final item in left) {
    if (right.contains(item)) intersection++;
  }
  if (intersection == 0) return false;
  final minLen = math.min(left.length, right.length);
  final union = left.length + right.length - intersection;
  if (intersection >= 2 &&
      (intersection / minLen >= 0.5 || intersection / union >= 0.32)) {
    return true;
  }
  if (intersection >= 3 && intersection / minLen >= 0.4) return true;
  return intersection / union >= 0.45;
}

/// 原始素材相似度：标题相近，或正文指纹重合度达到阈值。
bool newsMaterialsSimilar({
  required String titleA,
  required String fingerprintA,
  required String titleB,
  required String fingerprintB,
  double fingerprintThreshold = 0.24,
}) {
  if (newsTitleSimilar(titleA, titleB)) return true;
  final a = newsFingerprintTokens(fingerprintA);
  final b = newsFingerprintTokens(fingerprintB);
  return newsJaccard(a, b) >= fingerprintThreshold;
}
