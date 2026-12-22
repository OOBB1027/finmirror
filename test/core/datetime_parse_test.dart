import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/datetime_parse.dart';

int localMs(int y, int m, int d, [int h = 0, int mi = 0, int s = 0]) =>
    DateTime(y, m, d, h, mi, s).toUtc().millisecondsSinceEpoch;

void main() {
  group('parseOccurredAtMs 支持格式', () {
    test('yyyy-MM-dd HH:mm:ss', () {
      expect(
        parseOccurredAtMs('2026-11-14 10:23:00'),
        localMs(2026, 11, 14, 10, 23),
      );
    });

    test('yyyy/MM/dd HH:mm', () {
      expect(
        parseOccurredAtMs('2026/11/13 19:05'),
        localMs(2026, 11, 13, 19, 5),
      );
    });

    test('紧凑数字 yyyyMMddHHmmss / yyyyMMdd', () {
      expect(
        parseOccurredAtMs('20261112101500'),
        localMs(2026, 11, 12, 10, 15),
      );
      expect(parseOccurredAtMs('20261112'), localMs(2026, 11, 12));
    });

    test('中文日期', () {
      expect(parseOccurredAtMs('2026年11月12日'), localMs(2026, 11, 12));
      expect(
        parseOccurredAtMs('2026年11月12日 08:30'),
        localMs(2026, 11, 12, 8, 30),
      );
    });

    test('ISO 8601 带时区', () {
      expect(
        parseOccurredAtMs('2026-11-14T02:23:00Z'),
        DateTime.utc(2026, 11, 14, 2, 23).millisecondsSinceEpoch,
      );
    });
  });

  group('parseOccurredAtMs 非法输入', () {
    test('空串与随机文本', () {
      expect(parseOccurredAtMs(''), isNull);
      expect(parseOccurredAtMs('abc'), isNull);
    });

    test('非法日期（2 月 30 日）', () {
      expect(parseOccurredAtMs('2026-02-30 10:00:00'), isNull);
    });

    test('超出 1970–2100 范围', () {
      expect(parseOccurredAtMs('1969-12-31'), isNull);
      expect(parseOccurredAtMs('2100-01-01'), isNull);
    });

    test('非法时分秒', () {
      expect(parseOccurredAtMs('2026-11-14 25:00:00'), isNull);
    });
  });
}
