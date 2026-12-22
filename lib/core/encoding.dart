import 'dart:convert';
import 'dart:typed_data';

import 'gbk_table.dart';

/// 编码嗅探与解码（layout-import.md §4.3：UTF-8 BOM / UTF-8 / GB18030 自动检测）。
class DecodedText {
  const DecodedText({required this.text, required this.encoding});

  final String text;
  final String encoding;
}

/// 编码无法识别（非 UTF-8 且 GBK 解码结果不可信）。
class UnsupportedEncodingException implements Exception {
  const UnsupportedEncodingException([this.message = '文件编码无法识别']);

  final String message;

  @override
  String toString() => message;
}

/// 自动嗅探并解码。优先 UTF-8（含 BOM），失败回退 GBK/GB18030。
/// GBK 兜底并非"万能解码"：解码后若替换字符或控制字符比例过高，
/// 说明字节流不是可信文本，抛出 [UnsupportedEncodingException]。
DecodedText decodeAuto(Uint8List bytes) {
  if (bytes.isEmpty) {
    return const DecodedText(text: '', encoding: 'utf-8');
  }

  // UTF-8 BOM（声明为 UTF-8 时不再回退 GBK）
  if (bytes.length >= 3 &&
      bytes[0] == 0xEF &&
      bytes[1] == 0xBB &&
      bytes[2] == 0xBF) {
    try {
      return DecodedText(
        text: utf8.decode(bytes.sublist(3)),
        encoding: 'utf-8-bom',
      );
    } on FormatException {
      throw const UnsupportedEncodingException();
    }
  }

  // 先尝试严格 UTF-8
  try {
    final text = utf8.decode(bytes);
    return DecodedText(text: text, encoding: 'utf-8');
  } on FormatException {
    // 落入 GBK
  }

  final text = decodeGbk(bytes);
  if (!_looksLikeText(text)) {
    throw const UnsupportedEncodingException();
  }
  return DecodedText(
    text: text,
    encoding: bytes.any((b) => b >= 0x81) ? 'gbk' : 'utf-8',
  );
}

/// 文本可信度：替换字符与 C0 控制字符（\t\r\n 除外）占比均需 < 2%。
bool _looksLikeText(String text) {
  if (text.isEmpty) return true;
  var replacement = 0;
  var control = 0;
  var total = 0;
  for (final unit in text.runes) {
    total++;
    if (unit == 0xFFFD) replacement++;
    if (unit < 0x20 && unit != 0x09 && unit != 0x0A && unit != 0x0D) {
      control++;
    }
  }
  return replacement / total < 0.02 && control / total < 0.02;
}

/// GBK/GB18030 解码：双字节查表；四字节序列暂以替换字符占位。
String decodeGbk(Uint8List bytes) {
  final buf = StringBuffer();
  var i = 0;
  while (i < bytes.length) {
    final b = bytes[i];
    if (b < 0x80) {
      buf.writeCharCode(b);
      i++;
      continue;
    }
    // GB18030 四字节段（lead 0x81–0xFE, 0x30–0x39, 0x81–0xFE, 0x30–0x39）
    if (i + 3 < bytes.length &&
        b >= 0x81 &&
        b <= 0xFE &&
        bytes[i + 1] >= 0x30 &&
        bytes[i + 1] <= 0x39 &&
        bytes[i + 2] >= 0x81 &&
        bytes[i + 2] <= 0xFE &&
        bytes[i + 3] >= 0x30 &&
        bytes[i + 3] <= 0x39) {
      buf.writeCharCode(0xFFFD);
      i += 4;
      continue;
    }
    if (i + 1 < bytes.length) {
      final lead = b;
      final trail = bytes[i + 1];
      final cp = lookupGbk(lead, trail);
      if (cp != null) {
        buf.writeCharCode(cp);
        i += 2;
        continue;
      }
    }
    buf.writeCharCode(0xFFFD);
    i++;
  }
  return buf.toString();
}

/// 查 GBK 双字节码点；无映射返回 null。
int? lookupGbk(int lead, int trail) {
  if (lead < 0x81 || lead > 0xFE) return null;
  if (trail == 0x7F) return null;
  if (trail < 0x40 || trail > 0xFE) return null;
  final leadIndex = lead - 0x81;
  // trail 合法区间为 0x40–0x7E 与 0x80–0xFE（0x7F 不参与编码），
  // 码表按此顺序连续排列，故后半段起点为 63（0x40–0x7E 共 63 个）。
  final trailIndex = trail <= 0x7E ? trail - 0x40 : trail - 0x41;
  final offset = (leadIndex * 190 + trailIndex) * 4;
  if (offset < 0 || offset + 4 > gbkTwoByteTable.length) return null;
  final hex = gbkTwoByteTable.substring(offset, offset + 4);
  final cp = int.parse(hex, radix: 16);
  return cp == 0 ? null : cp;
}
