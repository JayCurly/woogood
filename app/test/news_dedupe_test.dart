import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/services/news_dedupe.dart';

void main() {
  test('规范化链接会去掉常见追踪参数', () {
    expect(
      canonicalNewsUrl(
        'https://www.bbc.co.uk/news/articles/cz9k27yy839o?at_medium=RSS&at_campaign=rss#top',
      ),
      'https://www.bbc.co.uk/news/articles/cz9k27yy839o',
    );
    expect(
      canonicalNewsUrl('https://example.com/news/1/?utm_source=x&id=2'),
      'https://example.com/news/1?id=2',
    );
  });

  test('同一事件的不同标题会被判为相似', () {
    expect(
      newsTitleSimilar(
        'UK Plans £150 National Media Licence to Replace BBC TV Fee',
        'UK to Introduce £150 National Media Licence for All Households',
      ),
      isTrue,
    );
    expect(
      newsTitleSimilar(
        'Ice-Age Stone Tools Found in Central China',
        'UK Inflation Holds Steady at 3.6% as Cheaper Fuel Offsets Higher Food Costs',
      ),
      isFalse,
    );
  });

  test('原始素材指纹能识别高度重合的内容', () {
    final a = newsFingerprint(
      'Ice-Age Stone Tools Found in Central China',
      'Archaeologists discovered stone tools dating back thousands of years in central China. '
          'The excavation site revealed ancient human activity and tool making techniques.',
    );
    final b = newsFingerprint(
      'Ancient stone tools unearthed in central China',
      'Researchers found stone tools from the ice age in central China, revealing ancient human '
          'activity and tool making techniques at the excavation site.',
    );
    expect(
      newsMaterialsSimilar(
        titleA: 'Ice-Age Stone Tools Found in Central China',
        fingerprintA: a,
        titleB: 'Ancient stone tools unearthed in central China',
        fingerprintB: b,
      ),
      isTrue,
    );
  });
}
