import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/import/csv_parser.dart' show StandardTemplate;
import 'package:finmirror/data/import/import_parser.dart';
import 'package:finmirror/data/import/ofx_parser.dart';
import 'package:finmirror/data/models/import_models.dart';

import '../support/fixtures.dart';

Uint8List fixture(String name) => fixtureBytes(name);

void main() {
  const parser = OfxParser();

  test('SGML 格式解析两条流水并输出标准列', () {
    final r = parser.parse(fixture('sample.ofx'));
    expect(r.format, ImportFormat.ofx);
    expect(r.headers, StandardTemplate.headers);
    expect(r.rows, hasLength(2));

    final first = r.rows[0];
    expect(first.cells[0], '20261114102300'); // 时区后缀已去除
    expect(first.cells[2], '支出'); // DEBIT
    expect(first.cells[3], '-35.60');
    expect(first.cells[4], '6222021234567890');
    expect(first.cells[6], '全家便利店');
    expect(first.cells[8], '午餐');
    expect(first.cells[10], 'CNY');

    final second = r.rows[1];
    expect(second.cells[2], '收入'); // CREDIT
    expect(second.cells[3], '12000.00');
    expect(second.cells[6], '某某科技有限公司');
  });

  test('XML 格式与结束标签完整', () {
    const lines = <String>[
      '<OFX>',
      '<STMTRS>',
      '<CURDEF>USD</CURDEF>',
      '<BANKACCTFROM><ACCTID>12345678</ACCTID></BANKACCTFROM>',
      '<BANKTRANLIST>',
      '<STMTTRN>',
      '<TRNTYPE>POS</TRNTYPE>',
      '<DTPOSTED>20261113120000</DTPOSTED>',
      '<TRNAMT>-8.80</TRNAMT>',
      '<NAME>咖啡店</NAME>',
      '<MEMO>拿铁</MEMO>',
      '</STMTTRN>',
      '</BANKTRANLIST>',
      '</STMTRS>',
      '</OFX>',
    ];
    final r = parser.parse(Uint8List.fromList(utf8.encode(lines.join('\n'))));
    expect(r.rows, hasLength(1));
    expect(r.rows.first.cells[10], 'USD');
  });

  test('缺少 OFX 头抛 FILE_FORMAT', () {
    expect(
      () => parser.parse(Uint8List.fromList('abc'.codeUnits)),
      throwsA(
        isA<ImportParseException>().having(
          (e) => e.code,
          'code',
          ImportErrorCode.fileFormat,
        ),
      ),
    );
  });
}
