/// 单词规范化规则。
///
/// 与生成离线词库时使用的规则保持一致：只保留英文字母和数字并转小写。
/// 例如 `Long-Time` 会变成 `longtime`。
String normalizeWord(String value) {
  return value.replaceAll(RegExp('[^A-Za-z0-9]'), '').toLowerCase();
}
