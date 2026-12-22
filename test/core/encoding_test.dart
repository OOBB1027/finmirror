import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/encoding.dart';

import '../support/fixtures.dart';

Uint8List fixture(String name) => fixtureBytes(name);

void main() {
  group('decodeAuto', () {
    test('UTF-8 无 BOM', () {
      final d = decodeAuto(fixture('standard_utf8.csv'));
      expect(d.encoding, 'utf-8');
      expect(d.text, startsWith('交易时间,交易类型'));
    });

    test('UTF-8 BOM', () {
      final d = decodeAuto(fixture('standard_bom.csv'));
      expect(d.encoding, 'utf-8-bom');
      expect(d.text, startsWith('交易时间,交易类型'));
    });

    test('GBK 回退', () {
      final d = decodeAuto(fixture('standard_gbk.csv'));
      expect(d.encoding, 'gbk');
      expect(d.text, startsWith('交易时间,交易类型'));
      expect(d.text, contains('全家便利店'));
      expect(d.text, contains('平安银行储蓄卡'));
    });

    test('空字节', () {
      final d = decodeAuto(Uint8List(0));
      expect(d.encoding, 'utf-8');
      expect(d.text, isEmpty);
    });
  });

  group('lookupGbk', () {
    test('常见汉字查表', () {
      expect(lookupGbk(0xBD, 0xBB), '交'.codeUnitAt(0)); // 交
      expect(lookupGbk(0xBD, 0xF0), '金'.codeUnitAt(0)); // 金
      expect(lookupGbk(0x41, 0x42), isNull);
    });
  });
}
