import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/import/csv_parser.dart';
import 'package:finmirror/data/import/import_parser.dart';
import 'package:finmirror/data/models/import_models.dart';

import '../support/fixtures.dart';

Uint8List fixture(String name) => fixtureBytes(name);

void main() {
  const parser = CsvParser();

  group('标准模板 CSV', () {
    test('UTF-8：识别为标准模板并解析 5 行', () {
      final r = parser.parse(fixture('standard_utf8.csv'));
      expect(r.format, ImportFormat.csvStandard);
      expect(r.encoding, 'utf-8');
      expect(r.delimiter, ',');
      expect(r.headers, hasLength(11));
      expect(r.headers.first, '交易时间');
      expect(r.rows, hasLength(5));
      expect(r.rows.first.lineNo, 2);
      expect(r.rows.first.cells[1], '消费');
      expect(r.rows.first.cells[10], 'CNY');
    });

    test('GBK 编码自动识别', () {
      final r = parser.parse(fixture('standard_gbk.csv'));
      expect(r.format, ImportFormat.csvStandard);
      expect(r.encoding, 'gbk');
      expect(r.headers.first, '交易时间');
      expect(r.rows.first.cells[6], '全家便利店');
    });

    test('UTF-8 BOM 去除', () {
      final r = parser.parse(fixture('standard_bom.csv'));
      expect(r.encoding, 'utf-8-bom');
      expect(r.headers.first, '交易时间');
    });
  });

  group('通用 CSV', () {
    test('分号分隔识别为 csv_generic', () {
      final r = parser.parse(fixture('semicolon.csv'));
      expect(r.delimiter, ';');
      expect(r.format, ImportFormat.csvGeneric);
      expect(r.headers, hasLength(11));
      expect(r.rows.first.cells.first, '2026-11-14 10:23:00');
    });

    test('空行补空列并按表头长度截断', () {
      final r = parser.parse(
        Uint8List.fromList(utf8.encode('时间,金额\n\n2026-11-14 10:23,12,多余\n')),
      );
      expect(r.format, ImportFormat.csvGeneric);
      expect(r.rows, hasLength(1));
      expect(r.rows.first.cells, ['2026-11-14 10:23', '12']);
      expect(r.rowErrors, hasLength(1));
      expect(r.rowErrors.first.code, ImportErrorCode.emptyRow);
    });
  });

  group('非法输入', () {
    test('空文件抛 FILE_EMPTY', () {
      expect(
        () => parser.parse(Uint8List(0)),
        throwsA(
          isA<ImportParseException>().having(
            (e) => e.code,
            'code',
            ImportErrorCode.fileEmpty,
          ),
        ),
      );
    });

    test('仅空白内容抛 FILE_EMPTY', () {
      expect(
        () => parser.parse(Uint8List.fromList('  \n\n'.codeUnits)),
        throwsA(isA<ImportParseException>()),
      );
    });
  });

  group('表头匹配', () {
    test('至少 8 列且含交易时间/金额才算标准模板', () {
      expect(
        StandardTemplate.headersMatch(StandardTemplate.headers),
        isTrue,
      );
      expect(
        StandardTemplate.headersMatch(['交易时间', '金额']),
        isFalse,
      );
    });

    test('表头空白与全角容错', () {
      expect(StandardTemplate.normalizeHeader(' 交易 时间 '), '交易时间');
      expect(StandardTemplate.normalizeHeader('ＡＭＯＵＮＴ'), 'amount');
    });
  });
}
