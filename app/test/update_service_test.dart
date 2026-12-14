import 'package:flutter_test/flutter_test.dart';
import 'package:kaoyan_english_app/services/update_service.dart';

void main() {
  group('compareVersions', () {
    test('按段比较数字', () {
      expect(compareVersions('1.1.0', '1.0.0'), greaterThan(0));
      expect(compareVersions('1.0.0', '1.1.0'), lessThan(0));
      expect(compareVersions('1.0.0', '1.0.0'), 0);
      expect(compareVersions('1.10.0', '1.9.9'), greaterThan(0));
    });

    test('忽略 v 前缀和 +build 后缀', () {
      expect(compareVersions('v1.2.0', '1.1.9'), greaterThan(0));
      expect(compareVersions('1.2.0+12', '1.2.0'), 0);
      expect(compareVersions('V2.0', '2.0.0'), 0);
    });

    test('缺失的段按 0 处理', () {
      expect(compareVersions('1.2', '1.2.0'), 0);
      expect(compareVersions('1.2.1', '1.2'), greaterThan(0));
    });

    test('beta 版本低于同主版本的正式版', () {
      expect(compareVersions('1.4.9', '1.4.9-beta.1'), greaterThan(0));
      expect(compareVersions('1.4.9-beta.1', '1.4.9'), lessThan(0));
      expect(compareVersions('1.4.9-beta.2', '1.4.9-beta.1'), greaterThan(0));
      expect(compareVersions('1.4.9-beta.1', '1.4.8'), greaterThan(0));
    });
  });
}
