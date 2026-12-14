import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'cloud_config.dart';

/// 一条候选新闻：只取标题、来源、链接和正文/摘要，用于改写。
class NewsCandidate {
  const NewsCandidate({
    required this.topic,
    required this.sourceName,
    required this.title,
    required this.url,
    required this.publishedAt,
    required this.content,
  });

  final String topic;
  final String sourceName;
  final String title;
  final String url;
  final DateTime? publishedAt;
  final String content;

  String get sourceLabel {
    final date = publishedAt?.toLocal();
    if (date == null) return sourceName;
    return '$sourceName · ${date.month} 月 ${date.day} 日';
  }

  String get sourceWithUrl => '$sourceLabel · $url';
}

class _Feed {
  const _Feed(this.topic, this.name, this.url);
  final String topic;
  final String name;
  final String url;
}

/// 英文新闻源。优先国内可访问的 CGTN，再试 BBC / Guardian。
class NewsSource {
  static const _feeds = <_Feed>[
    _Feed('国内', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/china.xml'),
    _Feed('国际', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/world.xml'),
    _Feed('商业', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/business.xml'),
    _Feed('体育', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/sports.xml'),
    _Feed('文化', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/culture.xml'),
    _Feed('旅游', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/travel.xml'),
    _Feed('国际', 'BBC', 'https://feeds.bbci.co.uk/news/world/rss.xml'),
    _Feed('国际', 'The Guardian', 'https://www.theguardian.com/world/rss'),
  ];

  /// 抓取候选新闻：优先服务端 Edge Function（可访问 BBC/Guardian），
  /// 失败时退回本机 CGTN。
  static Future<List<NewsCandidate>> fetch({
    int limit = 8,
    Set<String> avoidTitles = const {},
  }) async {
    final remote = await _fetchServer(avoidTitles: avoidTitles, limit: limit);
    if (remote.isNotEmpty) return remote;
    return _fetchLocal(avoidTitles: avoidTitles, limit: limit);
  }

  static Future<List<NewsCandidate>> _fetchServer({
    required Set<String> avoidTitles,
    required int limit,
  }) async {
    try {
      await CloudConfig.initializeClient();
      final response = await CloudConfig.client.functions.invoke('news-feed');
      final data = response.data;
      if (data is! Map) return const [];
      final items = data['items'];
      if (items is! List) return const [];
      final candidates = <NewsCandidate>[];
      for (final item in items) {
        if (item is! Map) continue;
        final title = (item['title'] ?? '').toString().trim();
        final url = (item['url'] ?? '').toString().trim();
        if (title.isEmpty || url.isEmpty || avoidTitles.contains(title)) {
          continue;
        }
        final publishedRaw = (item['publishedAt'] ?? '').toString();
        candidates.add(
          NewsCandidate(
            topic: (item['topic'] ?? '国际').toString(),
            sourceName: (item['sourceName'] ?? 'News').toString(),
            title: title,
            url: url,
            publishedAt: DateTime.tryParse(publishedRaw),
            content: (item['content'] ?? '').toString(),
          ),
        );
      }
      return _diversify(candidates, limit);
    } catch (_) {
      return const [];
    }
  }

  static Future<List<NewsCandidate>> _fetchLocal({
    required Set<String> avoidTitles,
    required int limit,
  }) async {
    final candidates = <NewsCandidate>[];
    for (final feed in _feeds) {
      if (candidates.where((c) => c.topic == feed.topic).length >= 2) {
        continue;
      }
      final items = await _fetchFeed(feed);
      if (items.isEmpty) continue;
      items.sort((a, b) {
        final left = a.publishedAt ?? DateTime(2000);
        final right = b.publishedAt ?? DateTime(2000);
        return right.compareTo(left);
      });
      for (final item in items) {
        if (avoidTitles.contains(item.title)) continue;
        if (candidates.any((c) => c.title == item.title)) continue;
        candidates.add(item);
        break;
      }
      if (candidates.length >= limit) break;
    }
    return _diversify(candidates, limit);
  }

  /// 按时间排序，同一题材最多保留两条。
  static List<NewsCandidate> _diversify(
    List<NewsCandidate> input,
    int limit,
  ) {
    final sorted = [...input]
      ..sort((a, b) {
        final left = a.publishedAt ?? DateTime(2000);
        final right = b.publishedAt ?? DateTime(2000);
        return right.compareTo(left);
      });
    final now = DateTime.now();
    final recent = sorted
        .where(
          (item) =>
              item.publishedAt == null ||
              now.difference(item.publishedAt!).inDays <= 7,
        )
        .toList();
    final pool = recent.length >= 3 ? recent : sorted;
    final perTopic = <String, int>{};
    final result = <NewsCandidate>[];
    for (final item in pool) {
      final count = perTopic[item.topic] ?? 0;
      if (count >= 2) continue;
      perTopic[item.topic] = count + 1;
      result.add(item);
      if (result.length >= limit) break;
    }
    return result;
  }

  static Future<List<NewsCandidate>> _fetchFeed(_Feed feed) async {
    try {
      final response = await http
          .get(
            Uri.parse(feed.url),
            headers: const {'User-Agent': 'Wengu/1.0'},
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return const [];
      final xml = utf8.decode(response.bodyBytes, allowMalformed: true);
      final items = <NewsCandidate>[];
      for (final match in RegExp(r'<item>([\s\S]*?)</item>').allMatches(xml)) {
        final block = match.group(1) ?? '';
        final title = _clean(_tag(block, 'title'));
        final link = _tag(block, 'link');
        final description = _clean(_tag(block, 'description'));
        final content = _clean(
          _tag(block, 'content:encoded').isNotEmpty
              ? _tag(block, 'content:encoded')
              : description,
        );
        final rawDate =
            _tag(block, 'pubDate').isNotEmpty
            ? _tag(block, 'pubDate')
            : _tag(block, 'dc:date');
        if (title.isEmpty || link.isEmpty) continue;
        items.add(
          NewsCandidate(
            topic: feed.topic,
            sourceName: feed.name,
            title: title,
            url: link,
            publishedAt: _parseDate(rawDate),
            content: content.length > 2200
                ? content.substring(0, 2200)
                : content,
          ),
        );
      }
      return items;
    } catch (_) {
      return const [];
    }
  }

  static String _tag(String block, String name) {
    final match = RegExp(
      '<$name[^>]*>(?:<!\\[CDATA\\[)?([\\s\\S]*?)(?:\\]\\]>)?</$name>',
    ).firstMatch(block);
    return (match?.group(1) ?? '').trim();
  }

  static String _clean(String raw) {
    var text = raw
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'&#x?[0-9a-fA-F]+;'), ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  static DateTime? _parseDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;
    try {
      return HttpDate.parse(value);
    } catch (_) {
      return DateTime.tryParse(value);
    }
  }
}
