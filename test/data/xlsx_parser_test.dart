import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/import/xlsx_parser.dart';
import 'package:finmirror/data/models/import_models.dart';

/// 用 excel 包生成 xlsx，再由 XlsxParser 读回，验证解析链路。
Uint8List buildWorkbook() {
  final excel = Excel.createExcel();
  final sheet = excel['Sheet1'];
  sheet.appendRow([
    TextCellValue('交易时间'),
    TextCellValue('交易类型'),
    TextCellValue('收支方向'),
    TextCellValue('金额'),
    TextCellValue('账户号'),
    TextCellValue('账户名称'),
    TextCellValue('对方户名'),
    TextCellValue('对方账号'),
    TextCellValue('备注'),
    TextCellValue('分类'),
    TextCellValue('币种'),
  ]);
  sheet.appendRow([
    TextCellValue('2026-11-14 10:23:00'),
    TextCellValue('消费'),
    TextCellValue('支出'),
    TextCellValue('35.60'),
    TextCellValue('6222021234567890'),
    TextCellValue('平安银行储蓄卡'),
    TextCellValue('全家便利店'),
    TextCellValue(''),
    TextCellValue('午餐'),
    TextCellValue('餐饮'),
    TextCellValue('CNY'),
  ]);
  sheet.appendRow([
    TextCellValue('2026-11-14 08:00:00'),
    TextCellValue('工资'),
    TextCellValue('收入'),
    TextCellValue('12000.00'),
    TextCellValue('6222021234567890'),
    TextCellValue('平安银行储蓄卡'),
    TextCellValue('某某科技有限公司'),
    TextCellValue(''),
    TextCellValue('11月工资'),
    TextCellValue('工资'),
    TextCellValue('CNY'),
  ]);
  return Uint8List.fromList(excel.save()!);
}

void main() {
  test('xlsx 往返解析：表头与数据行', () {
    final r = const XlsxParser().parse(buildWorkbook());
    expect(r.format, ImportFormat.xlsx);
    expect(r.encoding, 'xlsx');
    expect(r.sheetName, 'Sheet1');
    expect(r.headers, hasLength(11));
    expect(r.headers.first, '交易时间');
    expect(r.rows, hasLength(2));
    expect(r.rows.first.cells[3], '35.60');
    expect(r.rows.first.cells[10], 'CNY');
    expect(r.rowErrors, isEmpty);
  });

  test('空文件抛 FILE_EMPTY', () {
    expect(
      () => const XlsxParser().parse(Uint8List(0)),
      throwsA(isA<Exception>()),
    );
  });
}
