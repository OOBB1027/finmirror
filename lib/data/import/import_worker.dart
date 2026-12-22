import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import '../models/import_models.dart';
import 'import_parser.dart';
import 'import_service.dart';

/// 解析进度：已读取行 / 有效行 / 异常行 / 跳过行 / 总行数。
class ImportProgress {
  const ImportProgress({
    required this.read,
    required this.ok,
    required this.failed,
    required this.skipped,
    required this.total,
  });

  final int read;
  final int ok;
  final int failed;
  final int skipped;
  final int total;
}

/// 后台解析任务（BUG-12）：在独立 isolate 中解析 + 映射，可取消。
///
/// 结果以 JSON 字符串跨 isolate 传递，避免把用户自定义对象放进消息
/// （Dart 只允许可发送的基础类型）。
class ImportParseJob {
  ImportParseJob._(this._receive, this._onProgress);

  final ReceivePort _receive;
  final void Function(ImportProgress progress)? _onProgress;
  final Completer<ImportStage?> _completer = Completer<ImportStage?>();
  Isolate? _isolate;
  bool _cancelled = false;

  /// 返回 null 表示用户取消。
  Future<ImportStage?> get result => _completer.future;

  static Future<ImportParseJob> start({
    required Uint8List bytes,
    required String fileName,
    FieldMapping? mappingOverride,
    void Function(ImportProgress progress)? onProgress,
  }) async {
    final receive = ReceivePort();
    final errorPort = ReceivePort();
    final job = ImportParseJob._(receive, onProgress);

    receive.listen((message) {
      if (job._cancelled || job._completer.isCompleted) return;
      if (message is Map && message['type'] == 'progress') {
        job._onProgress?.call(
          ImportProgress(
            read: message['read'] as int,
            ok: message['ok'] as int,
            failed: message['failed'] as int,
            skipped: message['skipped'] as int,
            total: message['total'] as int,
          ),
        );
        return;
      }
      if (message is Map && message['type'] == 'done') {
        try {
          final decoded = jsonDecode(message['stage'] as String);
          final stage = _decodeStage(
            (decoded as Map).cast<String, Object?>(),
          );
          job._completer.complete(stage);
        } catch (error) {
          job._completer.completeError(error);
        } finally {
          job._dispose();
        }
        return;
      }
      if (message is Map && message['type'] == 'error') {
        job._completer.completeError(
          ImportParseException(
            message['code'] as String,
            message['message'] as String,
          ),
        );
        job._dispose();
      }
    });
    errorPort.listen((message) {
      if (job._cancelled || job._completer.isCompleted) return;
      final detail = message is List && message.isNotEmpty
          ? '${message.first}'
          : '后台解析异常';
      job._completer.completeError(
        ImportParseException(ImportErrorCode.fileFormat, detail),
      );
      job._dispose();
    });

    final mappingJson = mappingOverride == null
        ? null
        : {
            for (final entry in mappingOverride.columnIndexes.entries)
              entry.key.key: entry.value,
          };

    job._isolate = await Isolate.spawn(
      _entry,
      <String, Object?>{
        'bytes': TransferableTypedData.fromList([bytes]),
        'fileName': fileName,
        'mapping': mappingJson,
        'reply': receive.sendPort,
        'error': errorPort.sendPort,
      },
      onError: errorPort.sendPort,
      errorsAreFatal: true,
      debugName: 'finmirror-import-parse',
    );
    return job;
  }

  /// 取消：立即终止 isolate 并释放端口；[result] 以 null 完成。
  void cancel() {
    if (_cancelled || _completer.isCompleted) return;
    _cancelled = true;
    _isolate?.kill(priority: Isolate.immediate);
    _dispose();
    _completer.complete(null);
  }

  void _dispose() {
    _isolate = null;
    _receive.close();
  }
}

void _entry(Map<String, Object?> request) {
  final reply = request['reply'] as SendPort;
  try {
    final data = request['bytes'] as TransferableTypedData;
    final bytes = data.materialize().asUint8List();
    final fileName = request['fileName'] as String;
    final mappingJson = request['mapping'] as Map?;
    final mapping = mappingJson == null
        ? null
        : FieldMapping({
            for (final field in SystemField.values)
              field: mappingJson[field.key] as int?,
          });

    final stage = ImportService.buildStage(
      bytes: bytes,
      fileName: fileName,
      mappingOverride: mapping,
      onProgress: (read, ok, failed, skipped, total) {
        reply.send(<String, Object?>{
          'type': 'progress',
          'read': read,
          'ok': ok,
          'failed': failed,
          'skipped': skipped,
          'total': total,
        });
      },
    );
    reply.send(<String, Object?>{
      'type': 'done',
      'stage': jsonEncode(_encodeStage(stage)),
    });
  } on ImportParseException catch (e) {
    reply.send(<String, Object?>{
      'type': 'error',
      'code': e.code,
      'message': e.message,
    });
  } catch (e) {
    reply.send(<String, Object?>{
      'type': 'error',
      'code': ImportErrorCode.fileFormat,
      'message': '文件解析失败：$e',
    });
  }
}

Map<String, Object?> _encodeStage(ImportStage stage) {
  return {
    'fileName': stage.fileName,
    'fileHash': stage.fileHash,
    'fileSize': stage.fileSize,
    'parse': _encodeParse(stage.parse),
    'mapping': {
      for (final e in stage.mapping.columnIndexes.entries) e.key.key: e.value,
    },
    'mapped': _encodeMapped(stage.mapped),
    'errors': _encodeErrors(stage.errors),
    'fileDuplicates': _encodeErrors(stage.fileDuplicates),
  };
}

ImportStage _decodeStage(Map<String, Object?> json) {
  return ImportStage(
    fileName: json['fileName'] as String,
    fileHash: json['fileHash'] as String,
    fileSize: json['fileSize'] as int,
    parse: _decodeParse(json['parse'] as Map<String, Object?>),
    mapping: FieldMapping({
      for (final field in SystemField.values)
        field: (json['mapping'] as Map<String, Object?>)[field.key] as int?,
    }),
    mapped: _decodeMapped(json['mapped'] as Map<String, Object?>),
    errors: _decodeErrors(json['errors'] as List<Object?>),
    fileDuplicates: _decodeErrors(json['fileDuplicates'] as List<Object?>),
  );
}

Map<String, Object?> _encodeParse(ParseResult parse) => {
      'format': parse.format.value,
      'encoding': parse.encoding,
      'headers': parse.headers,
      'delimiter': parse.delimiter,
      'sheetName': parse.sheetName,
      'rows': [
        for (final row in parse.rows)
          {'lineNo': row.lineNo, 'cells': row.cells},
      ],
      'rowErrors': _encodeErrors(parse.rowErrors),
    };

ParseResult _decodeParse(Map<String, Object?> json) => ParseResult(
      format: ImportFormat.fromValue(json['format'] as String?),
      encoding: json['encoding'] as String,
      headers: (json['headers'] as List<Object?>).cast<String>(),
      delimiter: json['delimiter'] as String?,
      sheetName: json['sheetName'] as String?,
      rows: [
        for (final row in (json['rows'] as List<Object?>).cast<Map<String, Object?>>())
          RawRow(
            lineNo: row['lineNo'] as int,
            cells: (row['cells'] as List<Object?>).cast<String>(),
          ),
      ],
      rowErrors: _decodeErrors(json['rowErrors'] as List<Object?>),
    );

Map<String, Object?> _encodeMapped(MappedResult mapped) => {
      'transactions': [
        for (final t in mapped.transactions)
          {
            'lineNo': t.lineNo,
            'occurredAtMs': t.occurredAtMs,
            'rawTime': t.rawTime,
            'amountMinor': t.amountMinor,
            'direction': t.direction,
            'type': t.type,
            'counterparty': t.counterparty,
            'counterpartyAccount': t.counterpartyAccount,
            'note': t.note,
            'categoryName': t.categoryName,
            'currency': t.currency,
            'accountName': t.accountName,
            'accountNumberMasked': t.accountNumberMasked,
            'accountNumberRaw': t.accountNumberRaw,
            'balanceAfterMinor': t.balanceAfterMinor,
          },
      ],
      'errors': _encodeErrors(mapped.errors),
      'duplicatesInFile': mapped.duplicatesInFile,
    };

MappedResult _decodeMapped(Map<String, Object?> json) => MappedResult(
      transactions: [
        for (final t in (json['transactions'] as List<Object?>)
            .cast<Map<String, Object?>>())
          ParsedTransaction(
            lineNo: t['lineNo'] as int,
            occurredAtMs: t['occurredAtMs'] as int,
            rawTime: t['rawTime'] as String,
            amountMinor: t['amountMinor'] as int,
            direction: t['direction'] as String,
            type: t['type'] as String,
            counterparty: t['counterparty'] as String,
            counterpartyAccount: t['counterpartyAccount'] as String,
            note: t['note'] as String,
            categoryName: t['categoryName'] as String,
            currency: t['currency'] as String,
            accountName: t['accountName'] as String,
            accountNumberMasked: t['accountNumberMasked'] as String,
            accountNumberRaw: t['accountNumberRaw'] as String,
            balanceAfterMinor: t['balanceAfterMinor'] as int?,
          ),
      ],
      errors: _decodeErrors(json['errors'] as List<Object?>),
      duplicatesInFile:
          (json['duplicatesInFile'] as List<Object?>).cast<int>(),
    );

List<Map<String, Object?>> _encodeErrors(List<ImportRowError> errors) => [
      for (final e in errors)
        {'lineNo': e.lineNo, 'code': e.code, 'detail': e.detail},
    ];

List<ImportRowError> _decodeErrors(List<Object?> json) => [
      for (final e in json.cast<Map<String, Object?>>())
        ImportRowError(
          lineNo: e['lineNo'] as int,
          code: e['code'] as String,
          detail: e['detail'] as String?,
        ),
    ];
