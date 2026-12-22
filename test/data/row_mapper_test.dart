import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/fingerprint.dart';
import 'package:finmirror/data/import/csv_parser.dart' show StandardTemplate;
import 'package:finmirror/data/import/row_mapper.dart';
import 'package:finmirror/data/import/template_mapping.dart';
import 'package:finmirror/data/models/import_models.dart';

final FieldMapping mapping = TemplateMapping.standard(StandardTemplate.headers);

RawRow row(
  int lineNo, {
  String time = '2026-11-14 10:23:00',
  String type = '消费',
  String direction = '支出',
  String amount = '35.60',
  String accountNo = '6222021234567890',
  String accountName = '平安银行储蓄卡',
  String counterparty = '全家便利店',
  String counterpartyAcct = '',
  String note = '午餐',
  String category = '餐饮',
  String currency = 'CNY',
  String balance = '',
}) =>
    RawRow(
      lineNo: lineNo,
      cells: [
        time,
        type,
        direction,
        amount,
        accountNo,
        accountName,
        counterparty,
        counterpartyAcct,
        note,
        category,
        currency,
        balance,
      ].sublist(0, StandardTemplate.headers.length),
    );

String fpOf(ParsedTransaction t) => buildFingerprint(
      accountKey: 'acct-1',
      occurredAtMs: t.occurredAtMs,
      amountMinor: t.amountMinor,
      counterparty: t.counterparty,
      note: t.note,
    );

void main() {
  const mapper = RowMapper();

  group('单行映射', () {
    test('正常行：字段归一、脱敏、方向取符号', () {
      final errors = <ImportRowError>[];
      final t = mapper.map(
        row(2, counterpartyAcct: '6222000011112222'),
        mapping,
        errorsOut: errors,
      )!;
      expect(errors, isEmpty);
      expect(t.direction, 'expense');
      expect(t.amountMinor, -3560);
      expect(t.rawTime, '2026-11-14 10:23:00');
      expect(t.accountNumberMasked, '6222****7890');
      expect(t.accountNumberRaw, '6222021234567890');
      expect(t.counterpartyAccount, '6222****2222');
      expect(t.currency, 'CNY');
    });

    test('方向与金额符号冲突时以方向为准', () {
      final errors = <ImportRowError>[];
      final t = mapper.map(
        row(2, amount: '-35.60', direction: '收入'),
        mapping,
        errorsOut: errors,
      )!;
      expect(t.amountMinor, 3560);
      expect(t.direction, 'income');
    });

    test('缺少方向时按金额符号推断', () {
      final errors = <ImportRowError>[];
      final t = mapper.map(
        row(2, amount: '-12.00', direction: ''),
        mapping,
        errorsOut: errors,
      )!;
      expect(t.direction, 'expense');
      expect(t.amountMinor, -1200);
    });

    test('币种缺失默认 CNY，非 CNY 标记', () {
      final errors = <ImportRowError>[];
      final t = mapper.map(
        row(2, currency: 'USD'),
        mapping,
        errorsOut: errors,
      )!;
      expect(t.isForeign, isTrue);
      final defaults = mapper.map(
        row(3, currency: ''),
        mapping,
        errorsOut: [],
      )!;
      expect(defaults.currency, 'CNY');
      expect(defaults.isForeign, isFalse);
    });
  });

  group('单行校验错误码', () {
    test('缺少交易时间 → MISSING_DATE', () {
      final errors = <ImportRowError>[];
      expect(mapper.map(row(2, time: ''), mapping, errorsOut: errors), isNull);
      expect(errors.single.code, ImportErrorCode.missingDate);
    });

    test('非法时间 → BAD_TIME', () {
      final errors = <ImportRowError>[];
      expect(
        mapper.map(row(2, time: '2026-13-45 99:99'), mapping,
            errorsOut: errors),
        isNull,
      );
      expect(errors.single.code, ImportErrorCode.badTime);
    });

    test('非法金额 → BAD_AMOUNT', () {
      final errors = <ImportRowError>[];
      expect(
        mapper.map(row(2, amount: 'abc'), mapping, errorsOut: errors),
        isNull,
      );
      expect(errors.single.code, ImportErrorCode.badAmount);
    });
  });

  group('批量映射与文件内去重', () {
    test('同指纹只保留首条，其余记 DUP_IN_FILE', () {
      final r = mapper.mapAll(
        [row(2), row(3), row(4, amount: '10.00')],
        mapping,
        fingerprintOf: fpOf,
      );
      expect(r.transactions, hasLength(2));
      expect(r.duplicatesInFile, [3]);
      expect(r.errors, isEmpty);
      expect(r.duplicatesInFile, hasLength(1));
    });

    test('校验错误与成功行并存', () {
      final r = mapper.mapAll(
        [row(2), row(3, amount: 'abc'), row(4, amount: '8.00')],
        mapping,
        fingerprintOf: fpOf,
      );
      expect(r.transactions, hasLength(2));
      expect(r.errors.single.lineNo, 3);
      expect(r.failCount, 1);
    });
  });
}
