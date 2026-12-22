import 'dart:typed_data';

/// 纯 Dart 实现的 SHA-256（RFC 6234），用于交易指纹。
/// 不引入额外依赖包：工程依赖清单只允许 riverpod/drift/fl_chart/file_picker/csv/excel/intl。
String sha256Hex(String input) => sha256HexBytes(_utf8Encode(input));

/// 对任意字节序列求 SHA-256（文件指纹用）。
String sha256HexBytes(List<int> bytes) {
  final digest = _sha256(bytes);
  final out = StringBuffer();
  for (final b in digest) {
    out.write(b.toRadixString(16).padLeft(2, '0'));
  }
  return out.toString();
}

/// UTF-8 编码（等价于 utf8.encode，单独实现以避免 dart:convert 之外的假设）。
List<int> _utf8Encode(String s) {
  final out = <int>[];
  final runes = s.runes;
  for (final r in runes) {
    if (r < 0x80) {
      out.add(r);
    } else if (r < 0x800) {
      out.add(0xC0 | (r >> 6));
      out.add(0x80 | (r & 0x3F));
    } else if (r < 0x10000) {
      out.add(0xE0 | (r >> 12));
      out.add(0x80 | ((r >> 6) & 0x3F));
      out.add(0x80 | (r & 0x3F));
    } else {
      out.add(0xF0 | (r >> 18));
      out.add(0x80 | ((r >> 12) & 0x3F));
      out.add(0x80 | ((r >> 6) & 0x3F));
      out.add(0x80 | (r & 0x3F));
    }
  }
  return out;
}

const _k = <int>[
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
  0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
  0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
  0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
  0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
  0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
  0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
  0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
  0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
  0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
  0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

Uint8List _sha256(List<int> message) {
  int ror(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xFFFFFFFF;

  var h = <int>[
    0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
    0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
  ];

  final msg = Uint8List.fromList(message);
  final bitLen = msg.length * 8;
  final paddedLen = ((msg.length + 9 + 63) ~/ 64) * 64;
  final padded = Uint8List(paddedLen)..setRange(0, msg.length, msg);
  padded[msg.length] = 0x80;
  for (var i = 0; i < 8; i++) {
    padded[paddedLen - 1 - i] = (bitLen >> (8 * i)) & 0xFF;
  }

  final w = List<int>.filled(64, 0);
  for (var chunk = 0; chunk < paddedLen; chunk += 64) {
    for (var i = 0; i < 16; i++) {
      final j = chunk + i * 4;
      w[i] = ((padded[j] << 24) |
              (padded[j + 1] << 16) |
              (padded[j + 2] << 8) |
              padded[j + 3]) &
          0xFFFFFFFF;
    }
    for (var i = 16; i < 64; i++) {
      final s0 = ror(w[i - 15], 7) ^ ror(w[i - 15], 18) ^ (w[i - 15] >> 3);
      final s1 = ror(w[i - 2], 17) ^ ror(w[i - 2], 19) ^ (w[i - 2] >> 10);
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xFFFFFFFF;
    }

    final a0 = h[0], b0 = h[1], c0 = h[2], d0 = h[3];
    final e0 = h[4], f0 = h[5], g0 = h[6], h0 = h[7];
    var a = a0, b = b0, c = c0, d = d0, e = e0, f = f0, g = g0, hh = h0;

    for (var i = 0; i < 64; i++) {
      final s1 = ror(e, 6) ^ ror(e, 11) ^ ror(e, 25);
      final ch = (e & f) ^ ((~e & 0xFFFFFFFF) & g);
      final t1 = (hh + s1 + ch + _k[i] + w[i]) & 0xFFFFFFFF;
      final s0 = ror(a, 2) ^ ror(a, 13) ^ ror(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final t2 = (s0 + maj) & 0xFFFFFFFF;
      hh = g;
      g = f;
      f = e;
      e = (d + t1) & 0xFFFFFFFF;
      d = c;
      c = b;
      b = a;
      a = (t1 + t2) & 0xFFFFFFFF;
    }

    h = <int>[
      (h[0] + a) & 0xFFFFFFFF,
      (h[1] + b) & 0xFFFFFFFF,
      (h[2] + c) & 0xFFFFFFFF,
      (h[3] + d) & 0xFFFFFFFF,
      (h[4] + e) & 0xFFFFFFFF,
      (h[5] + f) & 0xFFFFFFFF,
      (h[6] + g) & 0xFFFFFFFF,
      (h[7] + hh) & 0xFFFFFFFF,
    ];
  }

  final out = Uint8List(32);
  for (var i = 0; i < 8; i++) {
    out[i * 4] = (h[i] >> 24) & 0xFF;
    out[i * 4 + 1] = (h[i] >> 16) & 0xFF;
    out[i * 4 + 2] = (h[i] >> 8) & 0xFF;
    out[i * 4 + 3] = h[i] & 0xFF;
  }
  return out;
}
