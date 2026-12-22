import 'dart:math';

/// 本地主键生成：前缀 + 微秒时间戳 + 随机数（离线环境无需 UUID 依赖）。
final Random _idRandom = Random();

String newLocalId(String prefix) =>
    '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_idRandom.nextInt(1 << 32)}';
