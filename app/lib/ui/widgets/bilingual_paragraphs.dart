import 'package:material_ui/material_ui.dart';

/// 逐段对照：点右上角「翻译全文」整篇切中文；
/// 否则每段右侧有一个小按钮，只翻译这一段。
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
  final _translated = <int>{};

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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    widget.translateAll || _translated.contains(index)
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
                  IconButton(
                    tooltip: _translated.contains(index) ? '看英文' : '翻译本段',
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.only(left: 6),
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: () => setState(() {
                      if (!_translated.add(index)) _translated.remove(index);
                    }),
                    icon: Icon(
                      _translated.contains(index)
                          ? Icons.translate
                          : Icons.translate_outlined,
                      size: 16,
                      color: scheme.primary,
                    ),
                  ),
              ],
            ),
          ),
        if (widget.translations.length < widget.paragraphs.length)
          Text('其余段落暂无译文。', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
