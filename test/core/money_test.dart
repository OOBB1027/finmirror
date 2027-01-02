import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/money.dart';

void main() {
  group('parseAmountToMinor', () {
    test('常见格式按分解析', () {
      expect(parseAmountToMinor('35.60'), 3560);
      expect(parseAmountToMinor('12000.00'), 1200000);
      expect(parseAmountToMinor('12'), 1200);
      expect(parseAmountToMinor(' 12 '), 1200);
    });

    test('币种符号、千分位、单位', () {
      expect(parseAmountToMinor('¥1,234.56'), 123456);
      expect(parseAmountToMinor('￥128.50'), 12850);
      expect(parseAmountToMinor('35.60元'), 3560);
      expect(parseAmountToMinor('RMB 1,000'), 100000);
    });

    test('负号与括号负数', () {
      expect(parseAmountToMinor('-12.30'), -1230);
      expect(parseAmountToMinor('(35.60)'), -3560);
      expect(parseAmountToMinor('－8.8'), -880);
    });

    test('超过两位小数四舍五入到分', () {
      expect(parseAmountToMinor('1.234'), 123);
      expect(parseAmountToMinor('1.235'), 124);
    });

    test('非法输入返回 null', () {
      expect(parseAmountToMinor('abc'), isNull);
      expect(parseAmountToMinor(''), isNull);
      expect(parseAmountToMinor('1.2.3'), isNull);
      expect(parseAmountToMinor('¥'), isNull);
    });
  });

  group('方向归一', () {
    test('中英文方向词', () {
      expect(parseDirection('收入'), 'income');
      expect(parseDirection('支出'), 'expense');
      expect(parseDirection('借'), 'income');
      expect(parseDirection('贷'), 'expense');
      expect(parseDirection('CREDIT'), 'income');
      expect(parseDirection('debit'), 'expense');
      expect(parseDirection('退款'), 'refund');
      expect(parseDirection('转账'), 'transfer');
    });

    test('缺失方向时按金额正负推断', () {
      expect(parseDirection(null, amountMinor: -100), 'expense');
      expect(parseDirection('', amountMinor: 100), 'income');
      expect(inferDirection(-1), 'expense');
      expect(inferDirection(0), 'income');
    });

    test('方向优先于金额符号', () {
      expect(applyDirectionSign(3560, 'expense'), -3560);
      expect(applyDirectionSign(-3560, 'income'), 3560);
      expect(applyDirectionSign(-3560, 'transfer'), -3560);
      // v5 新方向 repay（真实还款）：与转账同属恒出款。
      expect(applyDirectionSign(3560, 'repay'), -3560);
      expect(applyDirectionSign(-3560, 'repay'), -3560);
    });
  });

  group('展示格式', () {
    test('千分位与负号', () {
      expect(formatMinor(123456), '¥1,234.56');
      expect(formatMinor(-123456), '-¥1,234.56');
      expect(formatMinor(12), '¥0.12');
      expect(formatMinor(123456, withSymbol: false), '1,234.56');
    });

    test('图表缩写', () {
      expect(formatCompact(1234500), '123.45万');
      expect(formatCompact(50000), '¥500.00');
    });

    test('隐藏占位固定 6 点', () {
      expect(amountHiddenPlaceholder.length, 6);
    });
  });
}
