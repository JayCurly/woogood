import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// 单词发音：优先播放扇贝真人音，失败时回退到系统 TTS。
class PronunciationService {
  PronunciationService();

  final AudioPlayer _player = AudioPlayer();
  final FlutterTts _tts = FlutterTts();

  bool _ttsConfigured = false;
  String _configuredLanguage = '';

  /// [url] 为空或播放失败时，用系统语音朗读 [word]。
  /// [accent] 取 'uk' 或 'us'。
  Future<void> speak({
    required String word,
    required String url,
    required String accent,
  }) async {
    if (url.isNotEmpty) {
      try {
        await _player.stop();
        await _player.setSourceUrl(url);
        await _player.resume();
        return;
      } catch (_) {
        // 网络不可用或链接失效，继续走 TTS。
      }
    }
    await _speakWithTts(word, accent);
  }

  Future<void> _speakWithTts(String word, String accent) async {
    final language = accent == 'uk' ? 'en-GB' : 'en-US';
    try {
      if (!_ttsConfigured || _configuredLanguage != language) {
        await _tts.setLanguage(language);
        await _tts.setSpeechRate(0.42);
        await _tts.setPitch(1.0);
        _configuredLanguage = language;
        _ttsConfigured = true;
      }
      await _tts.stop();
      await _tts.speak(word);
    } catch (_) {
      // 系统没有可用语音引擎时静默失败，不影响复习流程。
    }
  }

  /// 朗读整段文字，并用 [onProgress] 回报 0–1 的进度。
  Future<void> speakText(
    String text, {
    String accent = 'us',
    void Function(double value)? onProgress,
  }) async {
    final language = accent == 'uk' ? 'en-GB' : 'en-US';
    try {
      await _player.stop();
      await _tts.stop();
      await _tts.setLanguage(language);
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
      await _tts.speak(text);
    } catch (_) {
      // 没有可用语音引擎时交给调用方提示。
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
