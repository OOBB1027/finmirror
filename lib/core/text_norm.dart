/// 文本归一：用于指纹与去重（layout-import.md §5）。
/// 规则：去空白、全半角统一、大小写不敏感。
library;

/// 归一化文本。
String normalizeForFingerprint(String? raw) {
  if (raw == null) return '';
  final buf = StringBuffer();
  for (final unit in raw.runes) {
    var r = unit;
    // 全角 ASCII（U+FF01–U+FF5E）→ 半角
    if (r >= 0xFF01 && r <= 0xFF5E) {
      r = r - 0xFEE0;
    }
    // 全角空格
    if (r == 0x3000) continue;
    // 任何空白字符丢弃
    if (r == 0x20 || r == 0x09 || r == 0x0A || r == 0x0D) continue;
    buf.writeCharCode(r);
  }
  return buf.toString().toLowerCase();
}

/// 卡号脱敏：前 4 **** 后 4；少于 8 位全掩（data-model.md §7）。
String maskCardNumber(String? raw) {
  if (raw == null) return '';
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 8) {
    return digits.isEmpty ? '' : '*' * digits.length;
  }
  return '${digits.substring(0, 4)}****${digits.substring(digits.length - 4)}';
}

/// 备注截断 200 字（data-model.md §6）。
String truncateNote(String? raw, {int max = 200}) {
  if (raw == null) return '';
  final trimmed = raw.trim();
  if (trimmed.runes.length <= max) return trimmed;
  return String.fromCharCodes(trimmed.runes.take(max));
}

/// 错误明细脱敏：逐位掩码全部数字字符（含全角数字），再按 200 字截断。
/// 逐位而非按连续段掩码，避免千分位金额、短日期分量（月/日/时）等片段漏出明文。
String redactDetail(String raw, {int max = 200}) {
  final masked = raw.replaceAll(RegExp(r'\p{Nd}', unicode: true), '*');
  return truncateNote(masked, max: max);
}
