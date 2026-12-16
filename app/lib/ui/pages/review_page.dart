import 'package:flutter/services.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../data/favorites_repository.dart';
import '../../data/study_models.dart';
import '../../services/review_key_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/face_icon.dart';
import '../widgets/favorite_button.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({
    super.key,
    required this.controller,
    this.active = true,
    this.onOpenLibrary,
  });

  final AppController controller;

  /// 只有当前真正显示在「复习」标签上时才接收键盘快捷键，
  /// 避免在错词库或其它页面按空格误触。
  final bool active;

  /// 计划完成后跳到错词库。
  final VoidCallback? onOpenLibrary;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final _stopwatch = Stopwatch();
  String? _cardId;
  String? _spokenCardId;
  String? _preparedCardId;
  var _revealed = false;
  var _verticalRatings = false;
  var _showEnglishDefinition = false;

  @override
  void initState() {
    super.initState();
    // 直接监听硬件键盘，不依赖焦点：切换标签、点过按钮之后仍然可用。
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void didUpdateWidget(covariant ReviewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 从其它页面切回来时，为当前单词补一次自动发音。
    if (widget.active && !oldWidget.active) {
      _scheduleAutoSpeak(widget.controller.currentCard);
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    _stopwatch.stop();
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (!mounted || !widget.active) return false;
    if (MediaQuery.sizeOf(context).width < 700) return false;
    if (event is! KeyDownEvent) return false;
    if (ModalRoute.of(context)?.isCurrent == false) return false;

    // 正在输入文字时不抢按键，避免在搜索框里打空格触发显示答案。
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext != null && focusContext.widget is EditableText) {
      return false;
    }

    final rating = _ratingFor(event.logicalKey);
    if (rating != null) {
      _submit(rating);
      return true;
    }
    final keys = widget.controller.reviewKeys;
    if (event.logicalKey == keys.reveal) {
      // 第一次按显示答案；已显示时按设置执行「再按一次」的行为。
      if (_revealed) {
        switch (keys.secondPress) {
          case SecondPressAction.none:
            break;
          case SecondPressAction.again:
            _submit(fsrs.Rating.again);
          case SecondPressAction.hard:
            _submit(fsrs.Rating.hard);
          case SecondPressAction.good:
            _submit(fsrs.Rating.good);
        }
      } else {
        _reveal();
      }
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.space) {
      // 空格没有被分配给任何复习动作时，也吃掉它，
      // 避免激活当前获得焦点的按钮（例如收藏）。
      return true;
    }
    return false;
  }

  fsrs.Rating? _ratingFor(LogicalKeyboardKey key) {
    final keys = widget.controller.reviewKeys;
    if (key == keys.again) return fsrs.Rating.again;
    if (key == keys.hard) return fsrs.Rating.hard;
    if (key == keys.good) return fsrs.Rating.good;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final card = widget.controller.currentCard;
        if (card == null) {
          _stopwatch.stop();
          return _ReviewFinished(
            paletteId: widget.controller.themeId,
            onExtraRound: _startExtraRound,
            onOpenLibrary: widget.onOpenLibrary,
          );
        }

        if (_cardId != card.word.id) {
          _cardId = card.word.id;
          _revealed = false;
          _stopwatch
            ..reset()
            ..start();
        }
        _scheduleAutoSpeak(card);

        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1000;
            final showShortcuts = MediaQuery.sizeOf(context).width >= 700;
            final padding = wide ? 32.0 : 16.0;
            final accent = widget.controller.settings?.audioAccent ?? 'uk';

            final wordPanel = _WordPanel(
              card: card,
              revealed: _revealed,
              accent: accent,
              wide: wide,
              showShortcuts: showShortcuts,
              showEnglishDefinition: _showEnglishDefinition,
              onToggleDefinition: () => setState(
                () => _showEnglishDefinition = !_showEnglishDefinition,
              ),
              ratingVertical: _verticalRatings,
              onToggleRatings: () =>
                  setState(() => _verticalRatings = !_verticalRatings),
              keys: widget.controller.reviewKeys,
              onReveal: _reveal,
              favorite: FavoriteButton(
                controller: widget.controller,
                size: 22,
                draft: FavoriteDraft(
                  kind: FavoriteKind.word,
                  refId: card.word.id,
                  title: card.word.word,
                  subtitle: card.phonetic,
                  content: card.chineseSenses.isEmpty
                      ? card.word.translation
                      : card.chineseSenses
                            .map((sense) => sense.display)
                            .join('；'),
                  extra: {'note': card.word.note, 'source': 'review'},
                ),
              ),
              onSpeak: (value) async {
                final ok = await widget.controller.pronunciation.speak(
                  word: card.word.word,
                  url: value == 'uk'
                      ? card.word.audioUkUrl
                      : card.word.audioUsUrl,
                  accent: value,
                );
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        '没有播放出声音：请检查网络，并在系统设置里启用英文文字转语音（TTS）语音包',
                      ),
                    ),
                  );
                }
              },
              onRating: _submit,
              busy: widget.controller.busy,
            );

            final infoPanel = _InfoPanel(
              card: card,
              summary: widget.controller.summary,
              showShortcuts: showShortcuts,
              ratingVertical: _verticalRatings,
              onToggleRatings: () =>
                  setState(() => _verticalRatings = !_verticalRatings),
              keys: widget.controller.reviewKeys,
            );

            final Widget content;
            if (wide) {
              content = Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(width: 700, child: wordPanel),
                  const SizedBox(width: 24),
                  SizedBox(width: 340, child: infoPanel),
                ],
              );
            } else {
              content = Column(
                children: [
                  _MobileProgress(summary: widget.controller.summary),
                  const SizedBox(height: 10),
                  wordPanel,
                ],
              );
            }

            return SingleChildScrollView(
              padding: EdgeInsets.all(padding),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - padding * 2,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: content,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _reveal() {
    if (!mounted || _revealed) return;
    setState(() => _revealed = true);
  }

  Future<void> _startExtraRound() async {
    final started = await widget.controller.startExtraRound();
    if (!mounted) return;
    if (!started) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('暂时没有更多单词了，明天再来吧')));
    }
  }

  void _scheduleAutoSpeak(ReviewCardData? card) {
    if (card == null || !widget.active) return;
    final accent = widget.controller.settings?.audioAccent ?? 'uk';
    if (_preparedCardId != card.word.id) {
      _preparedCardId = card.word.id;
      // 提前把当前词的英/美音缓存到本地，点喇叭时不用等网络。
      widget.controller.pronunciation.prepare(card.word.word, accent: 'uk');
      widget.controller.pronunciation.prepare(card.word.word, accent: 'us');
    }
    if (!widget.controller.autoSpeak) return;
    if (_spokenCardId == card.word.id) return;
    _spokenCardId = card.word.id;

    final url = accent == 'uk' ? card.word.audioUkUrl : card.word.audioUsUrl;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.active || !widget.controller.autoSpeak) return;
      widget.controller.pronunciation.speak(
        word: card.word.word,
        url: url,
        accent: accent,
      );
    });
  }

  Future<void> _submit(fsrs.Rating rating) async {
    if (!mounted || !_revealed || widget.controller.busy) return;
    _stopwatch.stop();
    try {
      final result = await widget.controller.review(
        rating,
        durationMs: _stopwatch.elapsedMilliseconds,
      );
      // 不加底部提示：评价后直接进入下一个词，避免打断节奏。
      // 只有保存失败才弹提示。
      if (!mounted || result == null) return;
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('保存复习失败：$error')));
    }
  }
}

class _WordPanel extends StatelessWidget {
  const _WordPanel({
    required this.card,
    required this.revealed,
    required this.accent,
    required this.wide,
    required this.showShortcuts,
    required this.showEnglishDefinition,
    required this.onToggleDefinition,
    required this.ratingVertical,
    required this.onToggleRatings,
    required this.keys,
    required this.onReveal,
    required this.favorite,
    required this.onSpeak,
    required this.onRating,
    required this.busy,
  });

  final ReviewCardData card;
  final bool revealed;
  final String accent;
  final bool wide;
  final bool showShortcuts;
  final bool showEnglishDefinition;
  final VoidCallback onToggleDefinition;
  final bool ratingVertical;
  final VoidCallback onToggleRatings;
  final ReviewKeys keys;
  final VoidCallback onReveal;
  final Widget favorite;
  final ValueChanged<String> onSpeak;
  final ValueChanged<fsrs.Rating> onRating;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: wide ? 40 : 22,
          vertical: wide ? 48 : 28,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _buildChildren(context),
            ),
          ),
        ),
      ),
    );
  }

  String _phoneticText(ReviewCardData card) {
    final uk = card.word.phoneticUk;
    final us = card.word.phoneticUs;
    if (uk.isNotEmpty && us.isNotEmpty && uk != us) {
      return '英 $uk    美 $us';
    }
    if (uk.isNotEmpty) return uk;
    if (us.isNotEmpty) return us;
    return card.word.phonetic;
  }

  List<Widget> _buildChildren(BuildContext context) {
    final children = <Widget>[
      Row(
        children: [
          _ReviewStatusChip(isNew: card.isNew),
          const Spacer(),
          IconButton(
            tooltip: ratingVertical ? '改为横排' : '改为竖排',
            onPressed: onToggleRatings,
            icon: Icon(
              ratingVertical
                  ? Icons.view_stream_outlined
                  : Icons.view_column_outlined,
              size: 20,
            ),
          ),
          favorite,
        ],
      ),
      const SizedBox(height: 8),
      Text(
        card.word.word,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: wide ? 60 : 42,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          height: 1.15,
        ),
      ),
      if (_phoneticText(card).isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(
          _phoneticText(card),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: wide ? 17 : 14,
            color: Theme.of(context).textTheme.bodySmall?.color,
            letterSpacing: 0.4,
          ),
        ),
      ],
      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _SpeakButton(
            label: '英',
            selected: accent == 'uk',
            onTap: () => onSpeak('uk'),
          ),
          const SizedBox(width: 8),
          _SpeakButton(
            label: '美',
            selected: accent == 'us',
            onTap: () => onSpeak('us'),
          ),
        ],
      ),
      const SizedBox(height: 24),
    ];

    if (!revealed) {
      children.addAll([
        Padding(
          padding: EdgeInsets.symmetric(vertical: wide ? 40 : 24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '先回忆读音和核心释义',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  '想好之后再显示答案，印象更深',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onReveal,
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('显示答案'),
                ),
                if (showShortcuts) ...[
                  const SizedBox(height: 8),
                  Text(
                    '按 ${keys.labelFor(keys.reveal)} 也可以',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
      ]);
      return children;
    }

    children.add(const Divider(height: 24));
    children.add(
      InkWell(
        onTap: onToggleDefinition,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              _SectionLabel(text: showEnglishDefinition ? '英文释义' : '中文释义'),
              const SizedBox(width: 6),
              Icon(
                Icons.swap_horiz,
                size: 15,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
    children.add(const SizedBox(height: 8));

    final chinesePanel = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showEnglishDefinition)
            SelectableText(
              card.englishSenses.isNotEmpty
                  ? card.englishSenses.map((sense) => sense.definition).join('\n')
                  : card.word.definition.isEmpty
                  ? '暂无英文释义'
                  : card.word.definition,
              style: TextStyle(fontSize: wide ? 17 : 15, height: 1.6),
            )
          else if (card.chineseSenses.isEmpty)
            SelectableText(
              card.word.translation.isEmpty ? '词库中暂无释义' : card.word.translation,
              style: TextStyle(fontSize: wide ? 18 : 16, height: 1.6),
            )
          else
            for (final sense in card.chineseSenses)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: SelectableText(
                  sense.display,
                  style: TextStyle(fontSize: wide ? 18 : 16, height: 1.6),
                ),
              ),
        ],
      ),
    );
    children.add(chinesePanel);


    if (card.word.note.isNotEmpty) {
      children.add(const SizedBox(height: 18));
      children.add(const _SectionLabel(text: '我的笔记'));
      children.add(const SizedBox(height: 6));
      children.add(
        SelectableText(card.word.note, style: const TextStyle(height: 1.5)),
      );
    }

    children.add(const SizedBox(height: 28));
    children.add(
      _RatingButtons(
        enabled: !busy,
        onRating: onRating,
        keys: keys,
        showShortcuts: showShortcuts,
        vertical: ratingVertical,
      ),
    );
    return children;
  }
}

class _ReviewStatusChip extends StatelessWidget {
  const _ReviewStatusChip({required this.isNew});

  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isNew ? '新词' : '复习',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: primary,
        ),
      ),
    );
  }
}

class _MobileProgress extends StatelessWidget {
  const _MobileProgress({required this.summary});

  final TodaySummary? summary;

  @override
  Widget build(BuildContext context) {
    final reviewed = summary?.reviewedToday ?? 0;
    final remaining = summary?.plannedWords ?? 0;
    final total = reviewed + remaining;
    final value = total == 0 ? 1.0 : reviewed / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '今日已复习 $reviewed · 剩余约 $remaining',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({
    required this.card,
    required this.summary,
    required this.showShortcuts,
    required this.ratingVertical,
    required this.onToggleRatings,
    required this.keys,
  });

  final ReviewCardData card;
  final TodaySummary? summary;
  final bool showShortcuts;
  final bool ratingVertical;
  final VoidCallback onToggleRatings;
  final ReviewKeys keys;

  @override
  Widget build(BuildContext context) {
    final word = card.word;
    final summary = this.summary;
    final planned = summary?.plannedWords ?? 0;
    final reviewed = summary?.reviewedToday ?? 0;
    final progress = planned == 0
        ? 0.0
        : ((reviewed + 1) / (planned + reviewed)).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('本次进度', style: Theme.of(context).textTheme.titleSmall),
                Text(
                  '${(progress * 100).round()}%',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              summary == null ? '—' : '今日已复习 $reviewed 词 · 剩余约 $planned 词',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Divider(height: 28),
            Text('本词数据', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 10),
            _InfoRow(label: '扇贝不认识', value: '${word.shanbayUnknownTotal} 次'),
            _InfoRow(label: 'App 内错误', value: '${word.appWrongCount} 次'),
            _InfoRow(label: '累计复习', value: '${card.state.reviewCount} 次'),
            _InfoRow(
              label: '近期错误率',
              value: card.recentErrorRate == 0
                  ? '—'
                  : '${(card.recentErrorRate * 100).round()}%',
            ),
            _InfoRow(label: '下次复习', value: _formatDue(card.state.dueAt)),
            if (card.isNew) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('首次复习', style: TextStyle(fontSize: 12)),
              ),
            ],
            if (showShortcuts) ...[
              const Divider(height: 28),
              Text('快捷键', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              _ShortcutRow(
                keyLabel: keys.labelFor(keys.reveal),
                action: keys.secondPress == SecondPressAction.none
                    ? '显示答案'
                    : '显示答案；再按 = ${keys.secondPress.label}',
              ),
              _ShortcutRow(keyLabel: keys.labelFor(keys.again), action: '不认识'),
              _ShortcutRow(keyLabel: keys.labelFor(keys.hard), action: '模糊'),
              _ShortcutRow(keyLabel: keys.labelFor(keys.good), action: '认识'),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Text(value, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({required this.keyLabel, required this.action});

  final String keyLabel;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 34),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(keyLabel, style: const TextStyle(fontSize: 11)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              action,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    );
  }
}

class _SpeakButton extends StatelessWidget {
  const _SpeakButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(
        Icons.volume_up_outlined,
        size: 18,
        color: selected ? Theme.of(context).colorScheme.primary : null,
      ),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).dividerColor,
        ),
      ),
    );
  }
}

class _RatingButtons extends StatelessWidget {
  const _RatingButtons({
    required this.enabled,
    required this.onRating,
    required this.keys,
    required this.showShortcuts,
    required this.vertical,
  });

  final bool enabled;
  final ValueChanged<fsrs.Rating> onRating;
  final ReviewKeys keys;
  final bool showShortcuts;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = vertical
            ? constraints.maxWidth
            : (constraints.maxWidth - 16) / 3;
        final buttons = [
          _RatingButton(
            width: width,
            stacked: vertical,
            icon: Icons.close_rounded,
            label: '不认识',
            hint: '完全想不起来',
            shortcut: keys.labelFor(keys.again),
            showShortcut: showShortcuts,
            enabled: enabled,
            color: colors.danger,
            onTap: () => onRating(fsrs.Rating.again),
          ),
          _RatingButton(
            width: width,
            stacked: vertical,
            icon: Icons.help_outline_rounded,
            label: '模糊',
            hint: '只想起一部分',
            shortcut: keys.labelFor(keys.hard),
            showShortcut: showShortcuts,
            enabled: enabled,
            color: colors.warning,
            onTap: () => onRating(fsrs.Rating.hard),
          ),
          _RatingButton(
            width: width,
            stacked: vertical,
            icon: Icons.check_rounded,
            label: '认识',
            hint: '记得很清楚',
            shortcut: keys.labelFor(keys.good),
            showShortcut: showShortcuts,
            enabled: enabled,
            color: colors.success,
            onTap: () => onRating(fsrs.Rating.good),
          ),
        ];
        if (vertical) {
          return Column(
            children: [
              for (final button in buttons.reversed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: button,
                ),
            ],
          );
        }
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: buttons,
        );
      },
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.label,
    required this.hint,
    required this.icon,
    required this.shortcut,
    required this.showShortcut,
    required this.enabled,
    required this.color,
    required this.onTap,
    this.stacked = false,
    this.width = 150,
  });

  final String label;
  final String hint;
  final IconData icon;
  final String shortcut;
  final bool showShortcut;
  final bool enabled;
  final Color color;
  final VoidCallback onTap;
  final bool stacked;
  final double width;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    final badge = Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color.withValues(alpha: enabled ? 0.18 : 0.08),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 16, color: color),
    );
    final labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: color),
    );
    final shortcutWidget = showShortcut
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              shortcut,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          )
        : null;

    return Semantics(
      button: true,
      label: hint,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: radius,
          child: Ink(
            width: width,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: radius,
              color: color.withValues(alpha: enabled ? 0.10 : 0.04),
              border: Border.all(
                color: color.withValues(alpha: enabled ? 0.28 : 0.12),
              ),
            ),
            child: SizedBox(
              height: stacked ? 48 : 78,
              child: stacked
                  // 竖排：一行一个，横向铺开更像按钮。
                  ? Row(
                      children: [
                        badge,
                        const SizedBox(width: 10),
                        Expanded(child: labelWidget),
                        if (shortcutWidget != null) ...[
                          const SizedBox(width: 6),
                          shortcutWidget,
                        ],
                      ],
                    )
                  // 横排：三个并排，图标在上、文字在下，窄屏也不挤。
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        badge,
                        const SizedBox(height: 6),
                        labelWidget,
                        if (shortcutWidget != null) ...[
                          const SizedBox(height: 4),
                          shortcutWidget,
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewFinished extends StatelessWidget {
  const _ReviewFinished({
    required this.paletteId,
    required this.onExtraRound,
    this.onOpenLibrary,
  });

  final String paletteId;
  final Future<void> Function() onExtraRound;
  final VoidCallback? onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FaceIcon(iconId: faceIdForPalette(paletteId), size: 96),
            const SizedBox(height: 16),
            Text(
              '今天的单词复习完成了',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('温故而知新，明天继续保持。'),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => onExtraRound(),
              icon: const Icon(Icons.replay),
              label: const Text('再背一组'),
            ),
            if (onOpenLibrary != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: onOpenLibrary,
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: const Text('去错词库看看'),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              '会接着取下一批单词，不影响今日计划统计',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDue(DateTime dueUtc) {
  final due = dueUtc.toLocal();
  final difference = due.difference(DateTime.now());
  if (difference.isNegative) return '现在';
  if (difference.inMinutes < 1) return '1 分钟内';
  if (difference.inHours < 1) return '${difference.inMinutes} 分钟后';
  if (difference.inDays < 1) return '${difference.inHours} 小时后';
  return '${difference.inDays} 天后（${due.month}月${due.day}日）';
}
