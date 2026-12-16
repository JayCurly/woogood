import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../core/word_audio.dart';

/// 单词发音：统一下载有道发音并缓存到本地；缓存未命中先用系统 TTS 兜底，
/// 同时后台下载，下次点同一个词就是本地即时播放。
class PronunciationService {
  PronunciationService();

  final AudioPlayer _player = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  final _AudioCache _cache = _AudioCache();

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

  /// 提前下载发音文件；不影响调用方，失败也无所谓。
  Future<void> prepare(String word, {String accent = 'uk'}) async {
    final value = word.trim();
    if (value.isEmpty) return;
    await _cache.fetch(value, accent);
  }

  /// 统一使用有道发音地址；优先本地缓存，缓存没有时先 TTS 兜底并后台下载。
  /// [accent] 取 'uk' 或 'us'。
  Future<bool> speak({
    required String word,
    required String url,
    required String accent,
  }) async {
    final value = word.trim();
    if (value.isEmpty) return false;
    final cached = await _cache.cached(value, accent);
    if (cached != null && await _playFile(cached)) return true;
    unawaited(_cache.fetch(value, accent));
    final ttsOk = await _speakWithTts(value, accent);
    if (ttsOk) return true;
    final file = await _cache.fetch(value, accent);
    if (file != null) return _playFile(file);
    return false;
  }

  Future<bool> _playFile(File file) async {
    try {
      await _tts.stop();
      await _player.stop();
      await _player.play(DeviceFileSource(file.path));
      return true;
    } catch (_) {
      return false;
    }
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

class _AudioCache {
  final Map<String, Future<File?>> _inflight = {};

  Future<Directory> _directory() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(
      '${base.path}${Platform.pathSeparator}audio_cache',
    );
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  String _fileName(String word, String accent) {
    final hash = sha1
        .convert(utf8.encode('$accent:${word.toLowerCase()}'))
        .toString();
    return '$hash.mp3';
  }

  Future<File?> cached(String word, String accent) async {
    try {
      final dir = await _directory();
      final file = File(
        '${dir.path}${Platform.pathSeparator}${_fileName(word, accent)}',
      );
      if (await file.exists() && await file.length() > 500) return file;
    } catch (_) {}
    return null;
  }

  Future<File?> fetch(String word, String accent) {
    final key = '$accent:${word.toLowerCase()}';
    final running = _inflight[key];
    if (running != null) return running;
    final future = _download(word, accent).whenComplete(() {
      _inflight.remove(key);
    });
    _inflight[key] = future;
    return future;
  }

  Future<File?> _download(String word, String accent) async {
    try {
      final existing = await cached(word, accent);
      if (existing != null) return existing;
      final url = wordAudioUrl(word, uk: accent == 'uk');
      if (url.isEmpty) return null;
      final response = await http
          .get(Uri.parse(url), headers: const {'User-Agent': 'Wengu/1.0'})
          .timeout(const Duration(seconds: 10));
      final bytes = response.bodyBytes;
      if (response.statusCode != 200 || bytes.length < 500) return null;
      final dir = await _directory();
      final file = File(
        '${dir.path}${Platform.pathSeparator}${_fileName(word, accent)}',
      );
      final temp = File('${file.path}.tmp');
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename(file.path);
      return file;
    } catch (_) {
      return null;
    }
  }
}
