import 'dart:typed_data';

import '../../core/encoding.dart';
import '../models/import_models.dart';
import 'csv_parser.dart' show StandardTemplate;
import 'import_parser.dart';

/// OFX/QFX 解析：兼容 OFX 1.x（SGML，结束标签可省略）与 2.x（XML）。
/// 输出统一列名（与标准模板一致），后续走同一套映射与校验。
class OfxParser implements ImportParser {
  const OfxParser();

  @override
  ImportFormat get format => ImportFormat.ofx;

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
    if (!text.toUpperCase().contains('<OFX')) {
      throw const ImportParseException(
        ImportErrorCode.fileFormat,
        '非法文件格式：缺少 OFX 头',
      );
    }

    // 账户与币种在报表级（STMTTRN 之外）
    final accountId = _firstTag(text, 'ACCTID') ?? '';
    final bankId = _firstTag(text, 'BANKID') ?? '';
    final acctType = _firstTag(text, 'ACCTTYPE') ?? '';
    final currency = _firstTagUpper(text, 'CURDEF') ?? 'CNY';
    final accountName = [
      if (bankId.isNotEmpty) bankId,
      if (acctType.isNotEmpty) acctType,
    ].join(' ');

    final transactions = _extractBlocks(text);

    final rows = <RawRow>[];
    for (var i = 0; i < transactions.length; i++) {
      final block = transactions[i];
      final rawDate = _tag(block, 'DTPOSTED') ?? '';
      final amount = _tag(block, 'TRNAMT') ?? '';
      final trnType = _tag(block, 'TRNTYPE') ?? '';
      final name = _tag(block, 'NAME') ?? '';
      final memo = _tag(block, 'MEMO') ?? '';
      final checkNum = _tag(block, 'CHECKNUM') ?? '';

      rows.add(
        RawRow(
          lineNo: i + 2,
          cells: [
            rawDate,
            trnType,
            _directionFromOfxType(trnType),
            amount,
            accountId,
            accountName,
            name.isNotEmpty ? name : memo,
            '',
            memo,
            '',
            currency,
          ],
        ),
      );
      // 保留支票号到备注尾部，避免信息丢失
      if (checkNum.isNotEmpty) {
        final cells = rows.last.cells;
        cells[8] = cells[8].isEmpty ? '支票号 $checkNum' : '${cells[8]} 支票号 $checkNum';
      }
    }

    return ParseResult(
      format: ImportFormat.ofx,
      encoding: decoded.encoding,
      headers: List<String>.from(StandardTemplate.headers),
      rows: rows,
      delimiter: null,
      sheetName: null,
    );
  }

  /// SGML 允许省略结束标签：以 `<STMTTRN>` 起，以下一个 `<STMTTRN>` 或
  /// `</BANKTRANLIST>` 为止。
  List<String> _extractBlocks(String text) {
    final blocks = <String>[];
    final upper = text.toUpperCase();
    var cursor = 0;
    while (true) {
      final start = upper.indexOf('<STMTTRN>', cursor);
      if (start < 0) break;
      var end = upper.indexOf('<STMTTRN>', start + 9);
      final closeTag = upper.indexOf('</STMTTRN>', start + 9);
      if (closeTag >= 0 && (end < 0 || closeTag < end)) {
        end = closeTag;
      }
      if (end < 0) {
        final bankEnd = upper.indexOf('</BANKTRANLIST>', start + 9);
        end = bankEnd >= 0 ? bankEnd : upper.length;
      }
      blocks.add(text.substring(start + 9, end));
      cursor = end + 1;
    }
    return blocks;
  }

  String? _firstTag(String text, String tag) => _tag(text, tag);

  /// 大小写不敏感取标签值（SGML 值到下一个 `<` 为止；XML 到 `</TAG>`）。
  String? _tag(String text, String tag) {
    final reg = RegExp('<$tag[^>]*>', caseSensitive: false);
    final m = reg.firstMatch(text);
    if (m == null) return null;
    final rest = text.substring(m.end);
    final closeReg = RegExp('</$tag>', caseSensitive: false);
    final close = closeReg.firstMatch(rest);
    var value = rest;
    if (close != null) {
      value = rest.substring(0, close.start);
    } else {
      final nextTag = rest.indexOf('<');
      if (nextTag >= 0) value = rest.substring(0, nextTag);
    }
    value = value.trim();
    return value.isEmpty ? null : _cleanValue(value);
  }

  String? _firstTagUpper(String text, String tag) => _tag(text, tag);

  String _cleanValue(String v) {
    // OFX 日期可能带时区后缀：20261114102300[+8:CST]
    final bracket = v.indexOf('[');
    if (bracket > 0) return v.substring(0, bracket).trim();
    return v;
  }

  String _directionFromOfxType(String trnType) {
    final t = trnType.toUpperCase();
    const income = {'CREDIT', 'DEP', 'DIRECTDEP', 'INT', 'DIV', 'SRC'};
    const expense = {
      'DEBIT', 'PAYMENT', 'CHECK', 'FEE', 'ATM', 'POS', 'XFER', 'OTHER',
    };
    if (income.contains(t)) return '收入';
    if (expense.contains(t)) return '支出';
    return '';
  }
}
