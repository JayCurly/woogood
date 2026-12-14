import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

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

  /// 抓取候选新闻：每个题材最多一条，优先最近 48 小时。
  static Future<List<NewsCandidate>> fetch({
    int limit = 8,
    Set<String> avoidTitles = const {},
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
    final now = DateTime.now();
    final recent = candidates
        .where(
          (item) =>
              item.publishedAt == null ||
              now.difference(item.publishedAt!).inDays <= 7,
        )
        .toList();
    final pool = recent.length >= 3 ? recent : candidates;
    pool.sort((a, b) {
      final left = a.publishedAt ?? DateTime(2000);
      final right = b.publishedAt ?? DateTime(2000);
      return right.compareTo(left);
    });
    return pool.take(limit).toList(growable: false);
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
