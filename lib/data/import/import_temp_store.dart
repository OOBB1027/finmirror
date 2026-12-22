import 'dart:io';
import 'dart:typed_data';

/// 导入临时副本：解析期间把原文件落到系统临时目录，
/// 取消或流程结束后必须删除（layout-import.md §3.3，BUG-12）。
class ImportTempCopy {
  File? _file;

  File? get file => _file;

  Future<File> create(Uint8List bytes, String fileName) async {
    final dir = await Directory.systemTemp.createTemp('finmirror_import_');
    final safeName = fileName.replaceAll(RegExp(r'[^\w.\-]'), '_');
    final file = File('${dir.path}${Platform.pathSeparator}$safeName');
    await file.writeAsBytes(bytes, flush: true);
    _file = file;
    return file;
  }

  /// 幂等删除；目录随文件一起清理。
  Future<void> dispose() async {
    final file = _file;
    _file = null;
    if (file == null) return;
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {
      // 临时文件删除失败不应阻断导入流程。
    }
    try {
      if (await file.parent.exists()) await file.parent.delete();
    } catch (_) {}
  }
}
