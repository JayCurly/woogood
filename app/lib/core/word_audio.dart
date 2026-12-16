/// 单词发音地址：使用有道词典的公开朗读接口，无需 Key。
///
/// 播放失败时上层会自动回退到系统 TTS。
String wordAudioUrl(String word, {required bool uk}) {
  final value = word.trim();
  if (value.isEmpty) return '';
  final encoded = Uri.encodeQueryComponent(value);
  return 'https://dict.youdao.com/dictvoice?audio=$encoded&type=${uk ? 1 : 2}';
}
