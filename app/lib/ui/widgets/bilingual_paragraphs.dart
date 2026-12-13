import 'package:material_ui/material_ui.dart';

/// 逐段对照：默认显示英文，长按某段就地显示中文，松手恢复。
class BilingualParagraphs extends StatefulWidget {
  const BilingualParagraphs({
    super.key,
    required this.paragraphs,
    required this.translations,
    this.fontSize = 16.5,
    this.height = 1.9,
  });

  final List<String> paragraphs;
  final List<String> translations;
  final double fontSize;
  final double height;

  @override
  State<BilingualParagraphs> createState() => _BilingualParagraphsState();
}

class _BilingualParagraphsState extends State<BilingualParagraphs> {
  final _pressed = <int>{};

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
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPressStart: (_) => setState(() => _pressed.add(index)),
            onLongPressEnd: (_) => setState(() => _pressed.remove(index)),
            onLongPressCancel: () => setState(() => _pressed.remove(index)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: _pressed.contains(index)
                    ? scheme.primary.withValues(alpha: 0.07)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _pressed.contains(index)
                    ? widget.translations[index]
                    : widget.paragraphs[index],
                style: TextStyle(
                  fontSize: widget.fontSize,
                  height: widget.height,
                  color: _pressed.contains(index)
                      ? scheme.onSurface
                      : scheme.onSurface,
                ),
              ),
            ),
          ),
        if (widget.translations.length < widget.paragraphs.length)
          Text('其余段落暂无译文。', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
