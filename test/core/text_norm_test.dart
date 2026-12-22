import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/fingerprint.dart';
import 'package:finmirror/core/text_norm.dart';

void main() {
  group('normalizeForFingerprint', () {
    test('去空白、大小写、全半角归一', () {
      expect(normalizeForFingerprint(' 全家 便利店　ABC '), '全家便利店abc');
      expect(normalizeForFingerprint('ＦＵＬＬ１２３'), 'full123');
      expect(normalizeForFingerprint(null), '');
    });
  });

  group('maskCardNumber', () {
    test('长卡号前 4 后 4', () {
      expect(maskCardNumber('6222021234567890'), '6222****7890');
      expect(maskCardNumber('6222 0212 3456 7890'), '6222****7890');
    });

    test('短号与空值', () {
      expect(maskCardNumber('1234567'), '*******');
      expect(maskCardNumber(''), '');
      expect(maskCardNumber(null), '');
    });
  });

  group('truncateNote', () {
    test('超过 200 字截断', () {
      final long = '备' * 250;
      expect(truncateNote(long).runes.length, 200);
      expect(truncateNote('短备注'), '短备注');
    });
  });

  group('redactDetail', () {
    test('千分位金额逐位掩码，不残留明文数字', () {
      final detail = redactDetail('金额格式无法识别：1,234.56abc');
      expect(RegExp(r'\d').hasMatch(detail), isFalse);
      expect(detail, startsWith('金额格式无法识别：'));
      // 掩码保位：千分位与小数分隔符结构保留，数字逐位替换。
      expect(detail, contains('*'));
    });

    test('短日期分量与全角数字一并掩码', () {
      expect(
        RegExp(r'\d').hasMatch(redactDetail('交易时间无法识别：2026/13/01 10:00')),
        isFalse,
      );
      expect(
        RegExp(r'\d').hasMatch(redactDetail('金额格式无法识别：１２３，４５')),
        isFalse,
      );
    });

    test('对照样本与超长截断', () {
      expect(redactDetail('****.99abc'), '****.**abc');
      expect(redactDetail('****-**-** **:**:**'), '****-**-** **:**:**');
      expect(redactDetail('9' * 400).runes.length, 200);
    });
  });

  group('buildFingerprint', () {
    String fp({
      String account = 'acct-1',
      int ms = 1763106180000,
      int amount = -3560,
      String? counterparty = '全家便利店',
      String? note = '午餐',
    }) =>
        buildFingerprint(
          accountKey: account,
          occurredAtMs: ms,
          amountMinor: amount,
          counterparty: counterparty,
          note: note,
        );

    test('同分钟内的秒级差异不改变指纹', () {
      final base = DateTime(2026, 11, 14, 10, 23).toUtc().millisecondsSinceEpoch;
      expect(fp(ms: base), fp(ms: base + 59000));
    });

    test('跨分钟改变指纹', () {
      final base = DateTime(2026, 11, 14, 10, 23).toUtc().millisecondsSinceEpoch;
      expect(fp(ms: base), isNot(fp(ms: base + 60000)));
    });

    test('空白/全半角差异不改变指纹', () {
      expect(
        fp(counterparty: '全家 便利店', note: '午餐'),
        fp(counterparty: '全家便利店', note: '午餐'),
      );
    });

    test('账户/金额改变指纹', () {
      expect(fp(account: 'acct-2'), isNot(fp()));
      expect(fp(amount: -3561), isNot(fp()));
      expect(fp().length, 64);
    });
  });
}
