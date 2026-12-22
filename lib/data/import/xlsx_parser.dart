import 'dart:typed_data';

import 'package:excel/excel.dart';

import '../models/import_models.dart';
import 'import_parser.dart';

/// Excel(.xlsx) 解析：取首个工作表，首行为表头。
/// 依据 issue FM-7 扩展；字段语义与 CSV 标准模板一致。
class XlsxParser implements ImportParser {
  const XlsxParser();

  @override
  ImportFormat get format => ImportFormat.xlsx;

  @override
  ParseResult parse(Uint8List bytes, {String? fileName}) {
    if (bytes.isEmpty) {
      throw const ImportParseException(
        ImportErrorCode.fileEmpty,
        '文件大小为0，文件不合法',
      );
    }

    Excel excel;
    try {
      excel = Excel.decodeBytes(bytes);
    } on Exception catch (e) {
      throw ImportParseException(
        ImportErrorCode.fileFormat,
        '非法文件格式：$e',
      );
    }

    if (excel.tables.isEmpty) {
      throw const ImportParseException(
        ImportErrorCode.fileEmpty,
        '文件中没有工作表',
      );
    }

    final sheetName = excel.tables.keys.first;
    final sheet = excel.tables[sheetName]!;
    final rawRows = sheet.rows;

    // 找到首个非空行作为表头
    var headerIndex = -1;
    for (var i = 0; i < rawRows.length; i++) {
      if (_rowText(rawRows[i]).any((c) => c.trim().isNotEmpty)) {
        headerIndex = i;
        break;
      }
    }
    if (headerIndex < 0) {
      throw const ImportParseException(
        ImportErrorCode.fileEmpty,
        '工作表内容为空',
      );
    }

    final headers = _rowText(rawRows[headerIndex])
        .map((c) => c.replaceAll('﻿', '').trim())
        .toList();
    while (headers.isNotEmpty && headers.last.isEmpty) {
      headers.removeLast();
    }

    final rows = <RawRow>[];
    final errors = <ImportRowError>[];
    for (var i = headerIndex + 1; i < rawRows.length; i++) {
      final lineNo = i + 1;
      final cells = _rowText(rawRows[i]);
      while (cells.length < headers.length) {
        cells.add('');
      }
      if (cells.length > headers.length) {
        cells.removeRange(headers.length, cells.length);
      }
      final row = RawRow(lineNo: lineNo, cells: cells);
      if (row.isEmpty) {
        // Excel 版本常带大量空白行，不计入异常
        continue;
      }
      rows.add(row);
    }

    return ParseResult(
      format: ImportFormat.xlsx,
      encoding: 'xlsx',
      headers: headers,
      rows: rows,
      rowErrors: errors,
      sheetName: sheetName,
    );
  }

  List<String> _rowText(List<Data?> row) {
    return row.map((cell) {
      final value = cell?.value;
      if (value == null) return '';
      return value.toString();
    }).toList();
  }
}
