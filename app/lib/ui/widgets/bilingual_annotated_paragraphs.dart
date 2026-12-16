import 'package:material_ui/material_ui.dart';

import '../../data/annotations_repository.dart';
import '../../data/reading_repository.dart';
import 'annotated_text.dart';

/// 段落对照，但英文段落仍然可以划词、批注、收藏。
///
/// 每个段落用 [AnnotatedText] 渲染，批注偏移按段落起始位置映射回全文。
class BilingualAnnotatedParagraphs extends StatefulWidget {
  const BilingualAnnotatedParagraphs({
    super.key,
    required this.spans,
    required this.translations,
    required this.annotations,
    required this.onAnnotate,
    required this.onCollect,
    required this.onClear,
    this.onLookup,
    this.footerBuilder,
    this.highlightsBuilder,
    this.translateAll = false,
    this.fontSize = 16.5,
    this.height = 1.9,
  });

  final List<ParagraphSpan> spans;
  final List<String> translations;
  final List<AnnotationItem> annotations;
  final bool translateAll;
  final double fontSize;
  final double height;
  final Future<void> Function(
    int start,
    int end,
    String text,
    AnnotationStyle style,
  )
  onAnnotate;
  final Future<void> Function(String text, int start, int end) onCollect;
  final Future<void> Function(int start, int end) onClear;
  final Future<void> Function(String word)? onLookup;
  final Widget? Function(BuildContext context, int index, ParagraphSpan span)?
  footerBuilder;
  final List<TextHighlight> Function(int index, ParagraphSpan span)?
  highlightsBuilder;

  @override
  State<BilingualAnnotatedParagraphs> createState() =>
      _BilingualAnnotatedParagraphsState();
}

class _BilingualAnnotatedParagraphsState
    extends State<BilingualAnnotatedParagraphs> {
  final _expanded = <int>{};

  List<AnnotationItem> _localAnnotations(ParagraphSpan span) {
    final result = <AnnotationItem>[];
    for (final item in widget.annotations) {
      final localStart = item.start - span.start;
      final localEnd = item.end - span.start;
      if (localEnd <= 0 || localStart >= span.text.length) continue;
      final start = localStart < 0 ? 0 : localStart;
      final end = localEnd > span.text.length ? span.text.length : localEnd;
      if (end <= start) continue;
      result.add(
        AnnotationItem(
          id: item.id,
          refType: item.refType,
          refId: item.refId,
          start: start,
          end: end,
          text: item.text,
          style: item.style,
        ),
      );
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < widget.spans.length; index++)
          _buildParagraph(context, scheme, index, widget.spans[index]),
      ],
    );
  }

  Widget _buildParagraph(
    BuildContext context,
    ColorScheme scheme,
    int index,
    ParagraphSpan span,
  ) {
    final translation = index < widget.translations.length
        ? widget.translations[index]
        : null;
    final expanded =
        translation != null &&
        (widget.translateAll || _expanded.contains(index));
    return Padding(
      key: ValueKey(span.start),
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AnnotatedText(
                  text: span.text,
                  annotations: _localAnnotations(span),
                  highlights:
                      widget.highlightsBuilder?.call(index, span) ?? const [],
                  fontSize: widget.fontSize,
                  height: widget.height,
                  onAnnotate: (start, end, text, style) => widget.onAnnotate(
                    start + span.start,
                    end + span.start,
                    text,
                    style,
                  ),
                  onCollect: (text, start, end) => widget.onCollect(
                    text,
                    start + span.start,
                    end + span.start,
                  ),
                  onClear: (start, end) =>
                      widget.onClear(start + span.start, end + span.start),
                  onLookup: widget.onLookup == null
                      ? null
                      : (word) => widget.onLookup!(word),
                ),
              ),
              if (translation != null && !widget.translateAll)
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
                    expanded ? '收起' : '译',
                    style: TextStyle(fontSize: 12, color: scheme.primary),
                  ),
                ),
            ],
          ),
          if (expanded)
            Container(
              margin: const EdgeInsets.only(top: 4, bottom: 6),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                translation,
                style: TextStyle(
                  fontSize: widget.fontSize - 1,
                  height: widget.height - 0.1,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          if (widget.footerBuilder != null)
            widget.footerBuilder!(context, index, span) ??
                const SizedBox.shrink(),
        ],
      ),
    );
  }
}
