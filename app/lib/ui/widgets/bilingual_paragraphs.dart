import 'dart:io';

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
  final _locked = <int>{};

  /// 电脑上没有长按习惯，改成点一下切换、再点一下回英文。
  bool get _tapToToggle =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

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
            onTap: _tapToToggle
                ? () => setState(() {
                    if (!_locked.add(index)) _locked.remove(index);
                  })
                : null,
            onLongPressStart: _tapToToggle
                ? null
                : (_) => setState(() => _pressed.add(index)),
            onLongPressEnd: _tapToToggle
                ? null
                : (_) => setState(() => _pressed.remove(index)),
            onLongPressCancel: _tapToToggle
                ? null
                : () => setState(() => _pressed.remove(index)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color:
                    (_tapToToggle
                        ? _locked.contains(index)
                        : _pressed.contains(index))
                    ? scheme.primary.withValues(alpha: 0.07)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                (_tapToToggle
                        ? _locked.contains(index)
                        : _pressed.contains(index))
                    ? widget.translations[index]
                    : widget.paragraphs[index],
                style: TextStyle(
                  fontSize: widget.fontSize,
                  height: widget.height,
                  color: scheme.onSurface,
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
