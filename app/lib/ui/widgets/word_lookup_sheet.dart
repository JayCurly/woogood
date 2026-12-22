import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/dictionary_repository.dart';

/// 弹出离线词典查词面板；用户点收藏后自动调用 controller.collectWord。
Future<void> showWordLookupSheet({
  required BuildContext context,
  required AppController controller,
  required String word,
  String? sourceTitle,
}) async {
  final trimmed = word.trim();
  if (trimmed.isEmpty) return;
  final entry = await controller.lookupOffline(trimmed);
  if (!context.mounted) return;
  var add = false;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => _WordLookupSheet(
      word: trimmed,
      entry: entry,
      onSpeak: () async {
        final ok = await controller.pronunciation.speak(
          word: trimmed,
          url: '',
          accent: 'us',
        );
        if (!ok && sheetContext.mounted) {
          ScaffoldMessenger.of(sheetContext).showSnackBar(
            const SnackBar(
              content: Text(
                '没有播放出声音：请检查网络，并在系统设置里启用英文文字转语音（TTS）语音包',
              ),
            ),
          );
        }
      },
      onFreeLookup: () => controller.freeLookupWord(trimmed),
      onAdd: () async {
        add = true;
        Navigator.of(sheetContext).pop();
      },
    ),
  );
  if (!context.mounted || !add) return;
  await controller.collectWord(trimmed, sourceTitle: sourceTitle ?? '');
  if (!context.mounted) return;
  final auto = controller.autoAddFavoriteWordToReview;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(auto ? '已收藏并加入复习队列：$trimmed' : '已收藏到单词收藏夹：$trimmed'),
    ),
  );
}

class _WordLookupSheet extends StatefulWidget {
  const _WordLookupSheet({
    required this.word,
    required this.entry,
    required this.onAdd,
    required this.onSpeak,
    required this.onFreeLookup,
  });

  final String word;
  final DictionaryEntry? entry;
  final Future<void> Function() onAdd;
  final Future<void> Function() onSpeak;
  final Future<DictionaryEntry?> Function() onFreeLookup;

  @override
  State<_WordLookupSheet> createState() => _WordLookupSheetState();
}

class _WordLookupSheetState extends State<_WordLookupSheet> {
  DictionaryEntry? _entry;
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  Future<void> _freeLookup() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final entry = await widget.onFreeLookup();
      if (!mounted) return;
      setState(() {
        _entry = entry;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entry = _entry;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.word,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              if (entry != null)
                IconButton(
                  tooltip: '朗读',
                  onPressed: widget.onSpeak,
                  icon: const Icon(Icons.volume_up),
                ),
            ],
          ),
          if (entry == null) ...[
            const SizedBox(height: 8),
            Text('离线词典里没有这个词。', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 6),
            Text(
              '可以用每日免费积分让 AI 补一份音标和释义（登录后可用，每词 1 分）。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: _busy ? null : _freeLookup,
              icon: _busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome, size: 18),
              label: Text(_busy ? '查询中…' : 'AI 查词（免费积分）'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: scheme.error, fontSize: 12),
              ),
            ],
          ] else ...[
            if (entry.phonetic.isNotEmpty)
              Text(
                entry.phonetic,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            const SizedBox(height: 10),
            if (entry.translation.isNotEmpty)
              Text(
                entry.translation,
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
            if (entry.definition.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                entry.definition,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              FilledButton.icon(
                onPressed: widget.onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('收藏单词'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
