import 'dart:typed_data';

import '../models/import_models.dart';

/// 解析器接口：把文件字节转为表头 + 原始行。
/// 实现：CsvParser / XlsxParser / OfxParser。
abstract class ImportParser {
  ImportFormat get format;

  ParseResult parse(Uint8List bytes, {String? fileName});
}

/// 解析器抛出的可展示错误（对齐 layout-import.md §3.3 文案）。
class ImportParseException implements Exception {
  const ImportParseException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => message;
}
