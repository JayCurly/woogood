import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/annotations_repository.dart';

enum TextHighlightKind { unknownWord, keyWord }

class TextHighlight {
  const TextHighlight({
    required this.start,
    required this.end,
    required this.kind,
  });

  final int start;
  final int end;
  final TextHighlightKind kind;
}

/// 可批注的正文：选中文字后自动浮出图标工具栏，不需要右键。
class AnnotatedText extends StatefulWidget {
  const AnnotatedText({
    super.key,
    required this.text,
    required this.annotations,
    required this.fontSize,
    required this.height,
    required this.onAnnotate,
    required this.onCollect,
    required this.onClear,
    this.onLookup,
    this.highlights = const [],
  });

  final String text;
  final List<AnnotationItem> annotations;
  final List<TextHighlight> highlights;
  final double fontSize;
  final double height;
  final Future<void> Function(
    int start,
    int end,
    String text,
    AnnotationStyle style,
  )
  onAnnotate;

  /// 单个词由上层判断进入生词本，带空格的短语/句子进入收藏。
  final Future<void> Function(String text, int start, int end) onCollect;
  final Future<void> Function(int start, int end) onClear;

  /// 选中单个单词时，工具栏多一个「查词」按钮。
  final Future<void> Function(String word)? onLookup;

  @override
  State<AnnotatedText> createState() => _AnnotatedTextState();
}

class _AnnotatedTextState extends State<AnnotatedText> {
  TextSelection? _selection;

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      fontSize: widget.fontSize,
      height: widget.height,
    );
    final selection = _validSelection();

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            SelectableText.rich(
              TextSpan(
                style: baseStyle,
                children: _buildSpans(context, baseStyle),
              ),
              onSelectionChanged: (value, cause) {
                setState(() => _selection = value);
              },
              // 关闭系统自带的选中浮窗，只保留我们自己的图标栏。
              contextMenuBuilder: (context, state) => const SizedBox.shrink(),
            ),
            if (selection != null)
              _buildToolbar(
                context,
                constraints.maxWidth,
                baseStyle,
                selection,
              ),
          ],
        );
      },
    );
  }

  TextSelection? _validSelection() {
    final selection = _selection;
    if (selection == null || !selection.isValid || selection.isCollapsed) {
      return null;
    }
    final start = math.min(selection.start, selection.end);
    final end = math.max(selection.start, selection.end);
    if (start < 0 || end > widget.text.length || end <= start) return null;
    return TextSelection(baseOffset: start, extentOffset: end);
  }

  List<InlineSpan> _buildSpans(BuildContext context, TextStyle baseStyle) {
    final scheme = Theme.of(context).colorScheme;
    final length = widget.text.length;
    final ordered = [...widget.annotations]
      ..sort((left, right) => left.start.compareTo(right.start));
    final highlights = widget.highlights
        .where((item) => item.end > item.start)
        .toList();
    if (highlights.isEmpty) {
      final spans = <InlineSpan>[];
      var cursor = 0;
      void addPlain(int start, int end) {
        if (end > start) {
          spans.add(TextSpan(text: widget.text.substring(start, end)));
        }
      }

      for (final item in ordered) {
        final start = item.start.clamp(0, length);
        final end = item.end.clamp(0, length);
        if (end <= start) continue;
        final visibleStart = math.max(start, cursor);
        if (visibleStart >= end) continue;
        addPlain(cursor, visibleStart);
        final style = item.style == AnnotationStyle.highlight
            ? TextStyle(
                backgroundColor: scheme.primary.withValues(alpha: 0.18),
                color: scheme.onSurface,
              )
            : TextStyle(
                decoration: TextDecoration.underline,
                decorationColor: scheme.secondary,
                decorationThickness: 2,
              );
        spans.add(
          TextSpan(text: widget.text.substring(visibleStart, end), style: style),
        );
        cursor = end;
      }
      addPlain(cursor, length);
      return spans;
    }

    final cuts = <int>{0, length};
    for (final item in ordered) {
      cuts.add(item.start.clamp(0, length));
      cuts.add(item.end.clamp(0, length));
    }
    for (final item in highlights) {
      cuts.add(item.start.clamp(0, length));
      cuts.add(item.end.clamp(0, length));
    }
    final points = cuts.toList()..sort();

    TextStyle? styleFor(int start, int end) {
      for (final item in ordered) {
        if (item.start <= start && item.end >= end) {
          return item.style == AnnotationStyle.highlight
              ? TextStyle(
                  backgroundColor: scheme.primary.withValues(alpha: 0.18),
                  color: scheme.onSurface,
                )
              : TextStyle(
                  decoration: TextDecoration.underline,
                  decorationColor: scheme.secondary,
                  decorationThickness: 2,
                );
        }
      }
      for (final item in highlights) {
        if (item.start <= start && item.end >= end) {
          return item.kind == TextHighlightKind.unknownWord
              ? const TextStyle(
                  backgroundColor: Color(0x38F59E0B),
                  fontWeight: FontWeight.w600,
                )
              : TextStyle(
                  backgroundColor: scheme.tertiary.withValues(alpha: 0.16),
                );
        }
      }
      return null;
    }

    final spans = <InlineSpan>[];
    for (var index = 0; index < points.length - 1; index++) {
      final start = points[index];
      final end = points[index + 1];
      if (end <= start) continue;
      spans.add(
        TextSpan(
          text: widget.text.substring(start, end),
          style: styleFor(start, end),
        ),
      );
    }
    return spans;
  }

  bool _lookupable(String selected) {
    if (widget.onLookup == null) return false;
    return RegExp(r"^[A-Za-z][A-Za-z'-]*$").hasMatch(selected);
  }

  Widget _buildToolbar(
    BuildContext context,
    double maxWidth,
    TextStyle baseStyle,
    TextSelection selection,
  ) {
    final start = selection.start;
    final end = selection.end;
    final selected = widget.text.substring(start, end).trim();
    if (selected.isEmpty) return const SizedBox.shrink();
    final hasAnnotation = widget.annotations.any(
      (item) => item.start < end && item.end > start,
    );

    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: baseStyle),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: maxWidth);
    final caret = painter.getOffsetForCaret(
      TextPosition(offset: end),
      Rect.zero,
    );
    final lineHeight = painter.preferredLineHeight;
    painter.dispose();

    final buttonCount =
        3 + (hasAnnotation ? 1 : 0) + (_lookupable(selected) ? 1 : 0);
    final barWidth = buttonCount * 40.0 + 8;
    final left = (caret.dx - barWidth / 2)
        .clamp(0.0, math.max(0.0, maxWidth - barWidth))
        .toDouble();
    var top = caret.dy - 54;
    if (top < 0) top = caret.dy + lineHeight + 6;

    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      left: left,
      top: top,
      child: Material(
        elevation: 4,
        color: scheme.surface,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_lookupable(selected))
                _barButton(
                  context,
                  icon: Icons.manage_search,
                  tooltip: '查词（离线词典）',
                  onTap: () {
                    _hideToolbar();
                    widget.onLookup?.call(selected);
                  },
                ),
              _barButton(
                context,
                icon: Icons.format_color_fill,
                tooltip: '高亮',
                onTap: () {
                  _hideToolbar();
                  widget.onAnnotate(
                    start,
                    end,
                    selected,
                    AnnotationStyle.highlight,
                  );
                },
              ),
              _barButton(
                context,
                icon: Icons.format_underline,
                tooltip: '下划线',
                onTap: () {
                  _hideToolbar();
                  widget.onAnnotate(
                    start,
                    end,
                    selected,
                    AnnotationStyle.underline,
                  );
                },
              ),
              _barButton(
                context,
                icon: Icons.copy,
                tooltip: '复制',
                onTap: () {
                  Clipboard.setData(ClipboardData(text: selected));
                  _hideToolbar();
                },
              ),
              _barButton(
                context,
                icon: Icons.bookmark_add_outlined,
                tooltip: '收藏（单词自动进生词本）',
                onTap: () {
                  _hideToolbar();
                  widget.onCollect(selected, start, end);
                },
              ),
              if (hasAnnotation)
                _barButton(
                  context,
                  icon: Icons.format_clear,
                  tooltip: '清除批注',
                  onTap: () {
                    _hideToolbar();
                    widget.onClear(start, end);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _barButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      iconSize: 20,
      icon: Icon(icon),
    );
  }

  void _hideToolbar() {
    if (mounted) setState(() => _selection = null);
  }
}
