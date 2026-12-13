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

  testWidgets('开屏显示当前主题的名字，结束后让出主界面', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SplashGate(
          paletteId: 'woogood',
          background: const Color(0xFF14161C),
          ink: const Color(0xFFECEAF5),
          child: const Text('主界面'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Woo'), findsOneWidget);
    // 主界面在开屏下面就已经构建好了，不是等动画结束才开始
    expect(find.text('主界面'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();

    expect(find.text('Woo'), findsNothing);
    expect(find.text('主界面'), findsOneWidget);
  });
}
