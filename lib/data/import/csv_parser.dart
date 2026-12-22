import 'dart:typed_data';

import 'package:csv/csv.dart';

import '../../core/encoding.dart';
import '../models/import_models.dart';
import 'import_parser.dart';

/// CSV 解析：编码嗅探 + 分隔符择优 + 引号转义（layout-import.md §4.3）。
class CsvParser implements ImportParser {
  const CsvParser();

  @override
  ImportFormat get format => ImportFormat.csvGeneric;

  @override
  ParseResult parse(Uint8List bytes, {String? fileName}) {
    if (bytes.isEmpty) {
      throw const ImportParseException(
        ImportErrorCode.fileEmpty,
        '文件大小为0，文件不合法',
      );
    }
    final decoded = decodeAuto(bytes);
    final text = decoded.text;
    if (text.trim().isEmpty) {
      throw const ImportParseException(
        ImportErrorCode.fileEmpty,
        '文件内容为空',
      );
    }

    final delimiter = detectDelimiter(text);
    final codec = Csv(
      fieldDelimiter: delimiter,
      autoDetect: false,
      skipEmptyLines: false,
    );

    List<List<dynamic>> raw;
    try {
      raw = codec.decode(text);
    } on Exception catch (e) {
      throw ImportParseException(
        ImportErrorCode.fileFormat,
        '非法文件格式：$e',
      );
    }

    // 过滤末尾空块
    while (raw.isNotEmpty && raw.last.every((c) => (c ?? '').toString().trim().isEmpty)) {
      raw.removeLast();
    }
    if (raw.isEmpty) {
      throw const ImportParseException(
        ImportErrorCode.fileEmpty,
        '文件内容为空',
      );
    }

    final headers = raw.first
        .map((c) => (c ?? '').toString().replaceAll('﻿', '').trim())
        .toList();

    final rows = <RawRow>[];
    final errors = <ImportRowError>[];
    for (var i = 1; i < raw.length; i++) {
      final lineNo = i + 1; // 表头为第 1 行
      final cells = raw[i].map((c) => (c ?? '').toString()).toList();
      // 补齐/截断到表头长度
      while (cells.length < headers.length) {
        cells.add('');
      }
      if (cells.length > headers.length) {
        cells.removeRange(headers.length, cells.length);
      }
      final row = RawRow(lineNo: lineNo, cells: cells);
      if (row.isEmpty) {
        errors.add(
          ImportRowError(lineNo: lineNo, code: ImportErrorCode.emptyRow),
        );
        continue;
      }
      rows.add(row);
    }

    final isStandard =
        StandardTemplate.headersMatch(headers) && delimiter == ',';
    return ParseResult(
      format: isStandard ? ImportFormat.csvStandard : ImportFormat.csvGeneric,
      encoding: decoded.encoding,
      headers: headers,
      rows: rows,
      rowErrors: errors,
      delimiter: delimiter,
    );
  }
}

/// 分隔符检测：首行中 `,`、`;`、`\t` 出现次数最多者（引号内不计）。
String detectDelimiter(String text) {
  var inQuotes = false;
  final counts = {',': 0, ';': 0, '\t': 0};
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (ch == '"') {
      if (inQuotes && i + 1 < text.length && text[i + 1] == '"') {
        i++;
        continue;
      }
      inQuotes = !inQuotes;
      continue;
    }
    if (ch == '\n' || ch == '\r') {
      if (!inQuotes) break;
      continue;
    }
    if (!inQuotes && counts.containsKey(ch)) {
      counts[ch] = counts[ch]! + 1;
    }
  }
  var best = ',';
  var bestCount = -1;
  for (final e in counts.entries) {
    if (e.value > bestCount) {
      bestCount = e.value;
      best = e.key;
    }
  }
  return best;
}

/// 标准模板表头（layout-import.md §4.1），大小写与全半角容错。
class StandardTemplate {
  static const List<String> headers = [
    '交易时间',
    '交易类型',
    '收支方向',
    '金额',
    '账户号',
    '账户名称',
    '对方户名',
    '对方账号',
    '备注',
    '分类',
    '币种',
  ];

  /// 表头是否覆盖标准模板的必填列（时间/金额）与主要列。
  static bool headersMatch(List<String> actual) {
    final normalizedActual =
        actual.map((h) => normalizeHeader(h)).where((h) => h.isNotEmpty).toSet();
    final normalizedExpected =
        headers.map((h) => normalizeHeader(h)).toSet();
    // 至少命中 8 列且必含交易时间、金额
    final hit = normalizedExpected.intersection(normalizedActual).length;
    return hit >= 8 &&
        normalizedActual.contains(normalizeHeader('交易时间')) &&
        normalizedActual.contains(normalizeHeader('金额'));
  }

  /// 表头归一：去空白、全角转半角、小写。
  static String normalizeHeader(String raw) {
    final buf = StringBuffer();
    for (final r in raw.trim().runes) {
      var c = r;
      if (c >= 0xFF01 && c <= 0xFF5E) c -= 0xFEE0;
      if (c == 0x3000 || c == 0x20 || c == 0x09) continue;
      buf.writeCharCode(c);
    }
    return buf.toString().toLowerCase();
  }
}
