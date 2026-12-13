import 'package:material_ui/material_ui.dart';

/// 整篇对照：translateAll 为 true 时显示中文，否则显示英文。
///
/// 分段小按钮暂时下线（部分文章的译文段数对不上，容易错位），
/// 只保留右上角的「翻译全文 / 看英文」切换。
class BilingualParagraphs extends StatelessWidget {
  const BilingualParagraphs({
    super.key,
    required this.paragraphs,
    required this.translations,
    this.translateAll = false,
    this.fontSize = 16.5,
    this.height = 1.9,
  });

  final List<String> paragraphs;
  final List<String> translations;
  final bool translateAll;
  final double fontSize;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = translateAll
        ? (paragraphs.length < translations.length
              ? paragraphs.length
              : translations.length)
        : paragraphs.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < count; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              translateAll ? translations[index] : paragraphs[index],
              style: TextStyle(
                fontSize: fontSize,
                height: height,
                color: scheme.onSurface,
              ),
            ),
          ),
      ],
    );
  }
}
