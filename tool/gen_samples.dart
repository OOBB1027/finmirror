import 'dart:io';

import 'package:excel/excel.dart';

/// 生成 XLSX 样例流水（与 CSV/OFX 样例同一账户语义）。
void main() {
  final excel = Excel.createExcel();
  final sheet = excel['Sheet1'];
  const headers = [
    '交易时间', '交易类型', '收支方向', '金额', '账户号', '账户名称',
    '对方户名', '对方账号', '备注', '分类', '币种', '余额',
  ];
  sheet.appendRow([for (final h in headers) TextCellValue(h)]);
  final rows = [
    ['2026-11-21 09:00:00', '工资', '收入', '3000.00', '6222021234567890',
      '平安银行储蓄卡', '某某科技有限公司', '', '11月绩效', '工资', 'CNY', '3000.00'],
    ['2026-11-22 12:00:00', '消费', '支出', '66.00', '6222021234567890',
      '平安银行储蓄卡', '美团外卖', '', '午餐', '餐饮', 'CNY', '2934.00'],
  ];
  for (final r in rows) {
    sheet.appendRow([for (final c in r) TextCellValue(c)]);
  }
  final bytes = excel.save()!;
  final out = File('../../samples/sample_statement.xlsx');
  out.writeAsBytesSync(bytes);
  stdout.write('generated ${out.path} (${bytes.length} bytes)');
}
