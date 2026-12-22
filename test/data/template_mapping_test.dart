import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/import/csv_parser.dart' show StandardTemplate;
import 'package:finmirror/data/import/template_mapping.dart';
import 'package:finmirror/data/models/import_models.dart';

void main() {
  group('标准模板映射', () {
    test('全部字段一一对应且必填完整', () {
      final m = TemplateMapping.standard(StandardTemplate.headers);
      expect(m.isComplete, isTrue);
      expect(m.indexOf(SystemField.occurredAt), 0);
      expect(m.indexOf(SystemField.amount), 3);
      expect(m.indexOf(SystemField.accountNumber), 4);
      expect(m.indexOf(SystemField.counterparty), 6);
      expect(m.indexOf(SystemField.currency), 10);
      expect(m.indexOf(SystemField.balanceAfter), isNull);
    });

    test('缺列时标记必填缺失', () {
      final m = TemplateMapping.standard(['交易时间', '备注']);
      expect(m.isComplete, isFalse);
      expect(m.missingRequired, contains(SystemField.amount));
    });
  });

  group('通用表头启发式映射', () {
    test('中英文列名命中', () {
      final m = TemplateMapping.heuristic([
        '交易日期',
        '发生额',
        '借贷标志',
        '对方户名',
        '摘要',
        '账户号',
        '币种',
      ]);
      expect(m.isComplete, isTrue);
      expect(m.indexOf(SystemField.occurredAt), 0);
      expect(m.indexOf(SystemField.amount), 1);
      expect(m.indexOf(SystemField.direction), 2);
      expect(m.indexOf(SystemField.counterparty), 3);
      expect(m.indexOf(SystemField.note), 4);
      expect(m.indexOf(SystemField.accountNumber), 5);
      expect(m.indexOf(SystemField.currency), 6);
    });

    test('「对方账号」不会抢占账户号', () {
      final m = TemplateMapping.heuristic([
        '交易时间',
        '金额',
        '对方账号',
        '账户名称',
      ]);
      expect(m.indexOf(SystemField.accountNumber), isNull);
      expect(m.indexOf(SystemField.accountName), 3);
      expect(m.indexOf(SystemField.counterpartyAccount), 2);
    });

    test('英文列名', () {
      final m = TemplateMapping.heuristic([
        'date',
        'amount',
        'counterparty',
        'memo',
      ]);
      expect(m.indexOf(SystemField.occurredAt), 0);
      expect(m.indexOf(SystemField.amount), 1);
      expect(m.indexOf(SystemField.counterparty), 2);
      expect(m.indexOf(SystemField.note), 3);
    });

    test('人工覆盖映射可补齐必填项', () {
      final m = TemplateMapping.heuristic(['日期', '金额']).copyWith(
        SystemField.amount,
        1,
      );
      expect(m.isComplete, isTrue);
      expect(m.missingRequired, isEmpty);
    });
  });
}
