import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kaoyan_english_app/ui/widgets/face_icon.dart';
import 'package:kaoyan_english_app/ui/widgets/splash_screen.dart';

void main() {
  test('主题 id 映射到对应的脸和名字', () {
    expect(faceLabelForPalette('wen'), '温');
    expect(faceLabelForPalette('wengu'), '故');
    expect(faceLabelForPalette('woogood'), 'Woo');
    expect(faceLabelForPalette('good'), 'Good');

    expect(faceIdForPalette('wen'), 'wen');
    expect(faceIdForPalette('wengu'), 'gu');
    expect(faceIdForPalette('woogood'), 'woo');
    expect(faceIdForPalette('good'), 'good');
  });

  test('名言按天轮换，同一天不变', () {
    expect(splashQuotes.length, greaterThan(1));
    final a = quoteFor(DateTime(2026, 12, 13, 8));
    final b = quoteFor(DateTime(2026, 12, 13, 23));
    expect(a.chinese, b.chinese);
    final next = quoteFor(DateTime(2026, 12, 14, 8));
    expect(next.chinese, isNot(a.chinese));
    // 轮完一圈会回到第一句
    final loop = quoteFor(DateTime(2026, 12, 13 + splashQuotes.length, 8));
    expect(loop.chinese, a.chinese);
    // 每天都落在表内，不会越界
    for (var d = 0; d < 400; d++) {
      final q = quoteFor(DateTime(2026, 1, 1).add(Duration(days: d)));
      expect(q.chinese, isNotEmpty);
      expect(q.english, isNotEmpty);
    }
  });

  testWidgets('开屏显示软件名和每日名言，结束后让出主界面', (tester) async {
    const quote = SplashQuote('温故而知新', 'Practice makes perfect.');
    await tester.pumpWidget(
      MaterialApp(
        home: SplashGate(
          paletteId: 'woogood',
          background: const Color(0xFF14161C),
          ink: const Color(0xFFECEAF5),
          quote: quote,
          child: const Text('主界面'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Woo'), findsOneWidget);
    expect(find.text('温故 · WooGood'), findsOneWidget);
    expect(find.text('温故而知新'), findsOneWidget);
    expect(find.text('Practice makes perfect.'), findsOneWidget);
    // 开屏在 Navigator 之上，必须自带 Material，否则文字会掉进兜底样式（黄下划线）
    expect(
      find.ancestor(
        of: find.text('Practice makes perfect.'),
        matching: find.byType(Material),
      ),
      findsWidgets,
    );
    // 主界面在开屏下面就已经构建好了，不是等动画结束才开始
    expect(find.text('主界面'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pump();

    expect(find.text('Woo'), findsNothing);
    expect(find.text('温故 · WooGood'), findsNothing);
    expect(find.text('主界面'), findsOneWidget);
  });

  testWidgets('浅色主题胶囊：故保持砖红并与温的琥珀色区分', (tester) async {
    Future<Color?> pillColor(
      String paletteId,
      String label,
      Color background,
      Color ink,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SplashGate(
            key: UniqueKey(),
            paletteId: paletteId,
            background: background,
            ink: ink,
            quote: const SplashQuote('温故而知新', 'Practice makes perfect.'),
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pump();
      return tester.widget<Text>(find.text(label)).style?.color;
    }

    expect(
      await pillColor(
        'wen',
        '温',
        const Color(0xFFFBF6E8),
        const Color(0xFF2B2116),
      ),
      Color.lerp(const Color(0xFFBF7420), Colors.black, 0.22),
    );
    expect(
      await pillColor(
        'wengu',
        '故',
        const Color(0xFFFAF7F1),
        const Color(0xFF232A26),
      ),
      Color.lerp(const Color(0xFFB4453A), Colors.black, 0.08),
    );
  });
}
