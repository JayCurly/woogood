import 'package:material_ui/material_ui.dart';

/// 段落对照：英文原样保留，点段落右侧的「译」在下方展开中文。
///
/// translateAll 为 true 时（翻译全文）只显示中文，再点右上角恢复英文。
class BilingualParagraphs extends StatefulWidget {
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
  State<BilingualParagraphs> createState() => _BilingualParagraphsState();
}

class _BilingualParagraphsState extends State<BilingualParagraphs> {
  final _expanded = <int>{};

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = widget.paragraphs.length < widget.translations.length
        ? widget.paragraphs.length
        : widget.translations.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < count; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        widget.translateAll
                            ? widget.translations[index]
                            : widget.paragraphs[index],
                        style: TextStyle(
                          fontSize: widget.fontSize,
                          height: widget.height,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    if (!widget.translateAll)
                      TextButton(
                        onPressed: () => setState(() {
                          if (!_expanded.add(index)) _expanded.remove(index);
                        }),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(40, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(
                          _expanded.contains(index) ? '收起' : '译',
                          style: TextStyle(fontSize: 12, color: scheme.primary),
                        ),
                      ),
                  ],
                ),
                if (!widget.translateAll && _expanded.contains(index))
                  Container(
                    margin: const EdgeInsets.only(top: 4, bottom: 6),
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.translations[index],
                      style: TextStyle(
                        fontSize: widget.fontSize - 1,
                        height: widget.height - 0.1,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
