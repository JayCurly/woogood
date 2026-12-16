import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'cloud_config.dart';
import 'news_dedupe.dart';

/// 一条候选素材：新闻或「另一个栏目」。
class NewsCandidate {
  const NewsCandidate({
    required this.topic,
    required this.sourceName,
    required this.title,
    required this.url,
    required this.publishedAt,
    required this.content,
    this.slot = 'news',
    this.tag = 'NEWS',
  });

  final String topic;
  final String sourceName;
  final String title;
  final String url;
  final DateTime? publishedAt;
  final String content;

  /// headline（BBC Home 头条）/ domestic（国内）/ news（其他新闻）/ feature（栏目）。
  final String slot;

  /// 左上角标签：NEWS / DID YOU KNOW / ON THIS DAY / FEATURE。
  final String tag;

  /// 新闻素材至少要有这么多字符，避免拿一句话硬扩写。
  static const minMaterialChars = 1000;

  bool get isFeature => slot == 'feature';
  bool get hasEnoughMaterial =>
      isFeature || content.trim().length >= minMaterialChars;

  String get sourceLabel {
    final date = publishedAt?.toLocal();
    if (date == null) return sourceName;
    return '$sourceName · ${date.month} 月 ${date.day} 日';
  }

  String get sourceWithUrl => '$sourceLabel · $url';
}

/// 一次抓取得到的素材池。
class NewsPool {
  const NewsPool({
    this.headline,
    this.domestic = const [],
    this.news = const [],
    this.features = const [],
  });

  final NewsCandidate? headline;
  final List<NewsCandidate> domestic;
  final List<NewsCandidate> news;
  final List<NewsCandidate> features;

  bool get isEmpty =>
      headline == null &&
      domestic.isEmpty &&
      news.isEmpty &&
      features.isEmpty;
}

class _Feed {
  const _Feed(this.topic, this.name, this.url, {this.domestic = false});
  final String topic;
  final String name;
  final String url;
  final bool domestic;
}

/// 新闻源：优先服务端 Edge Function（可访问 BBC / Guardian / Wikipedia），
/// 失败时退回本机 CGTN。
class NewsSource {
  static const _localFeeds = <_Feed>[
    _Feed('国内', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/china.xml', domestic: true),
    _Feed('国际', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/world.xml'),
    _Feed('商业', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/business.xml'),
    _Feed('体育', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/sports.xml'),
    _Feed('文化', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/culture.xml'),
    _Feed('旅游', 'CGTN', 'https://www.cgtn.com/subscribe/rss/section/travel.xml'),
  ];

  static Future<NewsPool> fetchPool({
    Set<String> avoidTitles = const {},
    Set<String> excludeUrls = const {},
  }) async {
    final remote = await _fetchServer(
      avoidTitles: avoidTitles,
      excludeUrls: excludeUrls,
    );
    if (!remote.isEmpty) return remote;
    final local = await _fetchLocal(
      avoidTitles: avoidTitles,
      excludeUrls: excludeUrls,
    );
    debugPrint(
      '外刊素材：服务端不可用，已回退本机 CGTN '
      '(domestic=${local.domestic.length} news=${local.news.length})',
    );
    return local;
  }

  static Future<NewsPool> _fetchServer({
    required Set<String> avoidTitles,
    required Set<String> excludeUrls,
  }) async {
    try {
      await CloudConfig.initializeClient();
      final excluded = {for (final url in excludeUrls) canonicalNewsUrl(url)};
      final response = await CloudConfig.client.functions.invoke(
        'news-feed',
        body: {
          'excludeUrls': excludeUrls.toList(growable: false),
          'excludeTitles': avoidTitles.toList(growable: false),
        },
      );
      final data = response.data;
      if (data is! Map) {
        debugPrint('news-feed 返回格式异常：${data.runtimeType}');
        return const NewsPool();
      }
      List<NewsCandidate> parseList(Object? value, String slot) {
        if (value is! List) return const [];
        final list = <NewsCandidate>[];
        for (final item in value) {
          final candidate = _fromMap(
            item,
            slot,
            avoidTitles,
            excluded,
          );
          if (candidate != null) list.add(candidate);
        }
        return list;
      }

      final headline = _fromMap(
        data['headline'],
        'headline',
        avoidTitles,
        excluded,
      );
      final domestic = parseList(data['domestic'], 'domestic');
      final news = parseList(data['news'], 'news');
      final features = parseList(data['features'], 'feature');
      debugPrint(
        'news-feed 返回：headline=${headline != null ? 1 : 0} '
        'domestic=${domestic.length} news=${news.length} '
        'features=${features.length}'
        '${data['error'] != null ? ' error=${data['error']}' : ''}',
      );
      if (headline == null &&
          domestic.isEmpty &&
          news.isEmpty &&
          features.isEmpty) {
        return const NewsPool();
      }
      return NewsPool(
        headline: headline,
        domestic: domestic,
        news: news,
        features: features,
      );
    } catch (error) {
      debugPrint('调用 news-feed 失败：$error');
      return const NewsPool();
    }
  }

  static NewsCandidate? _fromMap(
    Object? item,
    String slot,
    Set<String> avoidTitles,
    Set<String> excludeUrls,
  ) {
    if (item is! Map) return null;
    final title = (item['title'] ?? '').toString().trim();
    final url = (item['url'] ?? '').toString().trim();
    if (title.isEmpty || url.isEmpty || avoidTitles.contains(title)) {
      return null;
    }
    if (excludeUrls.contains(canonicalNewsUrl(url))) return null;
    final publishedRaw = (item['publishedAt'] ?? '').toString();
    return NewsCandidate(
      topic: (item['topic'] ?? '国际').toString(),
      sourceName: (item['sourceName'] ?? 'News').toString(),
      title: title,
      url: url,
      publishedAt: DateTime.tryParse(publishedRaw),
      content: (item['content'] ?? '').toString(),
      slot: slot,
      tag: (item['tag'] ?? (slot == 'feature' ? 'FEATURE' : 'NEWS')).toString(),
    );
  }

  static Future<NewsPool> _fetchLocal({
    required Set<String> avoidTitles,
    required Set<String> excludeUrls,
  }) async {
    final excluded = {for (final url in excludeUrls) canonicalNewsUrl(url)};
    final domestic = <NewsCandidate>[];
    final news = <NewsCandidate>[];
    for (final feed in _localFeeds) {
      final items = await _fetchFeed(feed);
      debugPrint('本机 CGTN ${feed.url.split('/').last}: ${items.length} 条');
      if (items.isEmpty) continue;
      items.sort((a, b) {
        final left = a.publishedAt ?? DateTime(2000);
        final right = b.publishedAt ?? DateTime(2000);
        return right.compareTo(left);
      });
      for (final item in items) {
        if (avoidTitles.contains(item.title)) continue;
        if (excluded.contains(canonicalNewsUrl(item.url))) continue;
        if (feed.domestic) {
          domestic.add(item);
        } else {
          news.add(item);
        }
        break;
      }
    }
    return NewsPool(domestic: domestic, news: news);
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
        final contentRaw = _tag(block, 'content:encoded');
        final content = _clean(contentRaw.isNotEmpty ? contentRaw : description);
        final rawDate = _tag(block, 'pubDate').isNotEmpty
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
            slot: feed.domestic ? 'domestic' : 'news',
            tag: 'NEWS',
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
