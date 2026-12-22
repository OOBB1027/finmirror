import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/sha256.dart';

void main() {
  group('纯 Dart SHA-256', () {
    test('已知向量：空串', () {
      expect(
        sha256Hex(''),
        'e3b0c44298fc1c149afbf4c8996fb924'
        '27ae41e4649b934ca495991b7852b855',
      );
    });

    test('已知向量：abc', () {
      expect(
        sha256Hex('abc'),
        'ba7816bf8f01cfea414140de5dae2223'
        'b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('中文 UTF-8 字节哈希结果稳定', () {
      final bytes = Uint8List.fromList(utf8.encode('交易时间'));
      expect(sha256HexBytes(bytes), sha256Hex('交易时间'));
      expect(sha256Hex('交易时间').length, 64);
    });
  });
}
