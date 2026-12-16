import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../core/word_audio.dart';

/// 单词发音：优先播放词典真人音，失败时回退到系统 TTS。
///
/// 安卓上会优先挑 Google 语音服务；找不到时用系统默认引擎，
/// 并检查 en-US / en-GB 是否可用，避免「有 TTS 组件却不出声」。
class PronunciationService {
  PronunciationService();

  final AudioPlayer _player = AudioPlayer();
  final FlutterTts _tts = FlutterTts();

  bool _ttsConfigured = false;
  String _configuredLanguage = '';
  bool _engineChecked = false;

  void _resetTts() {
    _ttsConfigured = false;
    _configuredLanguage = '';
  }

  Future<void> _ensureEngine() async {
    if (_engineChecked) return;
    _engineChecked = true;
    try {
      final engines = await _tts.getEngines;
      if (engines is! List || engines.isEmpty) return;
      String? preferred;
      for (final engine in engines) {
        if (engine is! Map) continue;
        final name = (engine['name'] ?? '').toString();
        final label = (engine['label'] ?? '').toString().toLowerCase();
        if (name.isEmpty) continue;
        if (name.toLowerCase().contains('google') || label.contains('google')) {
          preferred = name;
          break;
        }
      }
      if (preferred == null) {
        final first = engines.first;
        if (first is Map) {
          final name = (first['name'] ?? '').toString();
          if (name.isNotEmpty) preferred = name;
        }
      }
      if (preferred != null) await _tts.setEngine(preferred);
    } catch (_) {
      _engineChecked = false;
    }
  }

  /// 设置语言；首选不可用时自动换另一种口音。
  Future<bool> _configure(String language) async {
    await _ensureEngine();
    try {
      var target = language;
      if (!await _languageAvailable(target)) {
        final alternative = target == 'en-GB' ? 'en-US' : 'en-GB';
        if (await _languageAvailable(alternative)) target = alternative;
      }
      final result = await _tts.setLanguage(target);
      if (result == 0 || result == false) return false;
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.0);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _languageAvailable(String language) async {
    try {
      final result = await _tts.isLanguageAvailable(language);
      return result == true || result == 1;
    } catch (_) {
      return false;
    }
  }

  /// [url] 为空或播放失败时回退：先重试自动生成的词典音频，再走系统 TTS。
  /// [accent] 取 'uk' 或 'us'。
  Future<bool> speak({
    required String word,
    required String url,
    required String accent,
  }) async {
    final effectiveUrl = url.trim().isNotEmpty
        ? url.trim()
        : wordAudioUrl(word, uk: accent == 'uk');
    if (effectiveUrl.isNotEmpty) {
      try {
        await _tts.stop();
        await _player.stop();
        await _player.setSourceUrl(effectiveUrl);
        await _player.resume();
        return true;
      } catch (_) {
        // 网络不可用或链接失效，继续走 TTS。
      }
    }
    return _speakWithTts(word, accent);
  }

  Future<bool> _speakWithTts(String word, String accent) async {
    final language = accent == 'uk' ? 'en-GB' : 'en-US';
    try {
      if (!_ttsConfigured || _configuredLanguage != language) {
        if (!await _configure(language)) {
          _resetTts();
          return false;
        }
        _configuredLanguage = language;
        _ttsConfigured = true;
      }
      await _tts.stop();
      final result = await _tts.speak(word);
      return result == 1 || result == true;
    } catch (_) {
      _resetTts();
      return false;
    }
  }

  /// 朗读整段文字，并用 [onProgress] 回报 0–1 的进度。
  /// 返回 false 表示系统里没有可用的英文语音。
  Future<bool> speakText(
    String text, {
    String accent = 'us',
    void Function(double value)? onProgress,
  }) async {
    final language = accent == 'uk' ? 'en-GB' : 'en-US';
    try {
      await _player.stop();
      await _tts.stop();
      if (!await _configure(language)) {
        _resetTts();
        return false;
      }
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      if (onProgress != null) {
        _tts.setProgressHandler((value, start, end, word) {
          if (value.isNotEmpty) {
            onProgress((end / value.length).clamp(0.0, 1.0));
          }
        });
      }
      final result = await _tts.speak(text);
      return result == 1 || result == true;
    } catch (_) {
      _resetTts();
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await stop();
    try {
      await _player.dispose();
    } catch (_) {}
  }
}
