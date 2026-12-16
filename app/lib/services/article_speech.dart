import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum ArticleSpeechStatus { idle, playing, paused, completed, failed }

/// 外刊整篇朗读：按句/段切块顺序朗读，支持暂停/继续，进度不依赖引擎回调。
class ArticleSpeechController extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  Timer? _progressTimer;
  List<String> _chunks = const [];
  int _chunkIndex = 0;
  int _completedChars = 0;
  int _totalChars = 0;
  int _rangeEnd = 0;
  int _runId = 0;
  DateTime _chunkStartedAt = DateTime.now();
  ArticleSpeechStatus _status = ArticleSpeechStatus.idle;
  double _progress = 0;
  String? _error;
  bool _ttsReady = false;
  bool _disposed = false;

  ArticleSpeechStatus get status => _status;
  double get progress => _progress;
  String? get error => _error;
  bool get isActive =>
      _status == ArticleSpeechStatus.playing ||
      _status == ArticleSpeechStatus.paused;

  /// 把正文切成适合 TTS 的小块，避免长文本被系统引擎提前截断。
  static List<String> splitSpeechChunks(String text) {
    final normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.isEmpty) return const [];
    final sentences = <String>[];
    var start = 0;
    for (final match in RegExp(r'[.!?]+(?=\s|$)').allMatches(normalized)) {
      final sentence = normalized.substring(start, match.end).trim();
      if (sentence.isNotEmpty) sentences.add(sentence);
      start = match.end;
    }
    final tail = normalized.substring(start).trim();
    if (tail.isNotEmpty) sentences.add(tail);

    final chunks = <String>[];
    var buffer = '';
    void flush() {
      if (buffer.trim().isNotEmpty) chunks.add(buffer.trim());
      buffer = '';
    }

    for (final sentence in sentences) {
      if (sentence.length > 200) {
        flush();
        var rest = sentence;
        while (rest.length > 180) {
          var cut = rest.lastIndexOf(' ', 180);
          if (cut <= 0) cut = 180;
          chunks.add(rest.substring(0, cut).trim());
          rest = rest.substring(cut).trim();
        }
        if (rest.isNotEmpty) buffer = rest;
      } else {
        if (buffer.length + sentence.length > 200 && buffer.isNotEmpty) {
          flush();
        }
        if (buffer.isNotEmpty) buffer += ' ';
        buffer += sentence;
      }
    }
    flush();
    return chunks;
  }

  Future<bool> _prepareTts() async {
    try {
      final engines = await _tts.getEngines;
      if (engines is List && engines.isNotEmpty) {
        String? preferred;
        for (final engine in engines) {
          if (engine is! Map) continue;
          final name = (engine['name'] ?? '').toString();
          final label = (engine['label'] ?? '').toString().toLowerCase();
          if (name.isNotEmpty &&
              (name.toLowerCase().contains('google') ||
                  label.contains('google'))) {
            preferred = name;
            break;
          }
        }
        preferred ??= (engines.first is Map)
            ? ((engines.first as Map)['name'] ?? '').toString()
            : null;
        if (preferred != null && preferred.isNotEmpty) {
          await _tts.setEngine(preferred);
        }
      }
      var language = await _tts.setLanguage('en-US');
      if (language == 0 || language == false) {
        language = await _tts.setLanguage('en-GB');
      }
      if (language == 0 || language == false) return false;
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      _tts.setProgressHandler((value, start, end, word) {
        if (_status != ArticleSpeechStatus.playing) return;
        if (_chunkIndex >= _chunks.length) return;
        if (end <= _rangeEnd) return;
        _rangeEnd = end;
        final chunkLength = _chunks[_chunkIndex].length;
        final offset = _rangeEnd.clamp(0, chunkLength);
        final total = _totalChars <= 0 ? 1 : _totalChars;
        _progress = ((_completedChars + offset) / total).clamp(0.0, 1.0);
      });
      _tts.setErrorHandler((message) {
        if (_status == ArticleSpeechStatus.playing) {
          _fail('朗读中断了，请确认系统英文语音包可用后重试。');
        }
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> start(String text) async {
    _runId++;
    _stopTimer();
    try {
      await _tts.stop();
    } catch (_) {}

    final chunks = splitSpeechChunks(text);
    _chunks = chunks;
    _totalChars = chunks.fold(0, (sum, chunk) => sum + chunk.length);
    _chunkIndex = 0;
    _completedChars = 0;
    _rangeEnd = 0;
    _progress = 0;
    _error = null;
    if (chunks.isEmpty) {
      _fail('没有可朗读的内容');
      return;
    }
    _status = ArticleSpeechStatus.playing;
    _notify();
    if (!_ttsReady) {
      _ttsReady = await _prepareTts();
      if (!_ttsReady) {
        _fail('朗读启动失败：请在系统设置 → 文字转语音（TTS）中启用 Google 语音并下载英文语音包。');
        return;
      }
    }
    final runId = ++_runId;
    unawaited(_playLoop(runId));
  }

  Future<void> _playLoop(int runId) async {
    while (_chunkIndex < _chunks.length) {
      if (_disposed ||
          runId != _runId ||
          _status != ArticleSpeechStatus.playing) {
        return;
      }
      final chunk = _chunks[_chunkIndex];
      _rangeEnd = 0;
      _chunkStartedAt = DateTime.now();
      _startProgressTimer(runId, chunk);
      dynamic result;
      try {
        final timeoutSeconds = 25 + (chunk.length ~/ 4);
        result = await _tts
            .speak(chunk)
            .timeout(Duration(seconds: timeoutSeconds));
      } catch (_) {
        _stopTimer();
        if (runId != _runId || _status != ArticleSpeechStatus.playing) {
          return;
        }
        _fail('朗读中断了，请稍后再试。');
        return;
      }
      _stopTimer();
      if (runId != _runId || _status != ArticleSpeechStatus.playing) return;
      if (result != 1 && result != true) {
        _fail('朗读失败：请在系统设置 → 文字转语音（TTS）中确认英文语音可用。');
        return;
      }
      _completedChars += chunk.length;
      _chunkIndex++;
      _rangeEnd = 0;
      _progress = _totalChars <= 0
          ? 1
          : (_completedChars / _totalChars).clamp(0.0, 1.0);
      _notify();
    }
    if (_disposed || runId != _runId) return;
    if (_status == ArticleSpeechStatus.playing) {
      _status = ArticleSpeechStatus.completed;
      _progress = 1;
      _notify();
    }
  }

  void _startProgressTimer(int runId, String chunk) {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (_disposed ||
          runId != _runId ||
          _status != ArticleSpeechStatus.playing) {
        return;
      }
      final total = _totalChars <= 0 ? 1 : _totalChars;
      if (_rangeEnd > 0) {
        final offset = _rangeEnd.clamp(0, chunk.length);
        _progress = ((_completedChars + offset) / total).clamp(0.0, 1.0);
      } else {
        final elapsed = DateTime.now().difference(_chunkStartedAt).inMilliseconds;
        final expectedMs = (chunk.length / 13.0 * 1000).clamp(600.0, 120000.0);
        final fraction = (elapsed / expectedMs).clamp(0.0, 0.96);
        _progress = ((_completedChars + chunk.length * fraction) / total)
            .clamp(0.0, 0.99);
      }
      _notify();
    });
  }

  void _stopTimer() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _fail(String message) {
    _runId++;
    _stopTimer();
    _status = ArticleSpeechStatus.failed;
    _error = message;
    try {
      unawaited(_tts.stop());
    } catch (_) {}
    _notify();
  }

  Future<void> pause() async {
    if (_status != ArticleSpeechStatus.playing) return;
    _runId++;
    _stopTimer();
    _status = ArticleSpeechStatus.paused;
    _notify();
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Future<void> resume() async {
    if (_status != ArticleSpeechStatus.paused) return;
    _status = ArticleSpeechStatus.playing;
    _error = null;
    _notify();
    final runId = ++_runId;
    unawaited(_playLoop(runId));
  }

  Future<void> stop() async {
    final wasActive =
        _status == ArticleSpeechStatus.playing ||
        _status == ArticleSpeechStatus.paused;
    _runId++;
    _stopTimer();
    _status = ArticleSpeechStatus.idle;
    _progress = 0;
    _error = null;
    _chunkIndex = 0;
    _completedChars = 0;
    _notify();
    if (wasActive) {
      try {
        await _tts.stop();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _runId++;
    _stopTimer();
    unawaited(_tts.stop());
    super.dispose();
  }
}
