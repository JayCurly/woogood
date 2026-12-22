import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 可查词的正文：选中单个英文单词时浮出「查词 / 复制」小工具栏。
class LookupableText extends StatefulWidget {
  const LookupableText({
    super.key,
    required this.text,
    this.style,
    this.onLookup,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final Future<void> Function(String word)? onLookup;
  final TextAlign? textAlign;

  @override
  State<LookupableText> createState() => _LookupableTextState();
}

class _LookupableTextState extends State<LookupableText> {
  TextSelection? _selection;

  @override
  Widget build(BuildContext context) {
    final baseStyle = widget.style ?? DefaultTextStyle.of(context).style;
    final selection = _validSelection();
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            SelectableText(
              widget.text,
              style: widget.style,
              textAlign: widget.textAlign,
              onSelectionChanged: (value, cause) {
                setState(() => _selection = value);
              },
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
    final canLookup = _lookupable(selected);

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

    final buttonCount = canLookup ? 2 : 1;
    final barWidth = buttonCount * 40.0 + 8;
    final left = (caret.dx - barWidth / 2)
        .clamp(0.0, math.max(0.0, maxWidth - barWidth))
        .toDouble();
    var top = caret.dy - 52;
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
              if (canLookup)
                _barButton(
                  icon: Icons.manage_search,
                  tooltip: '查词（离线词典）',
                  onTap: () {
                    _hideToolbar();
                    widget.onLookup?.call(selected);
                  },
                ),
              _barButton(
                icon: Icons.copy,
                tooltip: '复制',
                onTap: () {
                  Clipboard.setData(ClipboardData(text: selected));
                  _hideToolbar();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _barButton({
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
