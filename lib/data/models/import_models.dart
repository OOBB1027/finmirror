/// 导入域模型：解析结果、字段映射、冲突策略。
/// 依据 layout-import.md §4–§5 与 interaction-flows.md §7。
library;

/// 导入文件格式。data-model.md 原值为 csv_standard|csv_generic|json，
/// 本任务扩展 xlsx/ofx（issue FM-7 范围），json 预留不实现。
enum ImportFormat {
  csvStandard('csv_standard'),
  csvGeneric('csv_generic'),
  xlsx('xlsx'),
  ofx('ofx'),
  unknown('unknown');

  const ImportFormat(this.value);
  final String value;

  static ImportFormat fromValue(String? v) {
    for (final f in ImportFormat.values) {
      if (f.value == v) return f;
    }
    return ImportFormat.unknown;
  }
}

/// 冲突策略（layout-import.md §3.6 / §5）。
enum ImportStrategy {
  skip('skip'),
  keep('keep'),
  overwrite('overwrite');

  const ImportStrategy(this.value);
  final String value;

  static ImportStrategy fromValue(String? v) {
    for (final s in ImportStrategy.values) {
      if (s.value == v) return s;
    }
    return ImportStrategy.skip;
  }
}

/// 批次状态。unchanged = 全部行因冲突跳过、0 新增（无数据变化）。
enum ImportBatchStatus {
  running('running'),
  success('success'),
  unchanged('unchanged'),
  partial('partial'),
  failed('failed'),
  cancelled('cancelled');

  const ImportBatchStatus(this.value);
  final String value;

  static ImportBatchStatus fromValue(String? v) {
    for (final s in ImportBatchStatus.values) {
      if (s.value == v) return s;
    }
    return ImportBatchStatus.failed;
  }
}

/// 导入异常码（layout-import.md §3.4 文案表 + 扩展）。
class ImportErrorCode {
  static const missingDate = 'MISSING_DATE';
  static const badTime = 'BAD_TIME';
  static const badAmount = 'BAD_AMOUNT';
  static const emptyRow = 'EMPTY_ROW';
  static const dupInFile = 'DUP_IN_FILE';
  static const dupHistory = 'DUP_HISTORY';
  static const unknownAccount = 'UNKNOWN_ACCOUNT';
  static const badDirection = 'BAD_DIRECTION';
  static const missingColumn = 'MISSING_COLUMN';
  static const fileFormat = 'FILE_FORMAT';
  static const fileEmpty = 'FILE_EMPTY';
  static const unsupportedEncoding = 'UNSUPPORTED_ENCODING';
  static const tooLarge = 'TOO_LARGE';
  static const tooManyRows = 'TOO_MANY_ROWS';

  /// 原因码 → 中文文案（对齐 §3.4）。
  static const Map<String, String> messages = {
    missingDate: '缺少交易时间',
    badTime: '交易时间超出范围',
    badAmount: '金额格式无法识别',
    emptyRow: '空行',
    dupInFile: '文件内重复',
    dupHistory: '历史记录中已存在',
    unknownAccount: '账户信息缺失',
    badDirection: '收支方向无法识别',
    missingColumn: '缺少必填列',
    fileFormat: '非法文件格式',
    fileEmpty: '文件大小为0，文件不合法',
    unsupportedEncoding: '文件编码无法识别，请另存为 UTF-8 后重试',
    tooLarge: '文件超过 20 MB，无法导入',
    tooManyRows: '文件行数超过 200,000 行，无法导入',
  };
}

/// 单行解析错误。
class ImportRowError {
  const ImportRowError({
    required this.lineNo,
    required this.code,
    this.detail,
  });

  final int lineNo;
  final String code;
  final String? detail;

  String get message => detail ?? ImportErrorCode.messages[code] ?? code;
}

/// 解析器输出：表头 + 原始行，不做业务字段转换。
class ParseResult {
  const ParseResult({
    required this.format,
    required this.encoding,
    required this.headers,
    required this.rows,
    this.rowErrors = const [],
    this.delimiter,
    this.sheetName,
  });

  final ImportFormat format;
  final String encoding;
  final List<String> headers;

  /// 行号（从 1 开始，含表头行计 1）→ 原始单元格。
  final List<RawRow> rows;
  final List<ImportRowError> rowErrors;
  final String? delimiter;
  final String? sheetName;

  int get rowTotal => rows.length + rowErrors.length;
}

/// 原始数据行。cells 与 headers 等长（缺失补空）。
class RawRow {
  const RawRow({required this.lineNo, required this.cells});

  final int lineNo;
  final List<String> cells;

  bool get isEmpty => cells.every((c) => c.trim().isEmpty);
}

/// 系统字段（映射目标）。
enum SystemField {
  occurredAt('occurredAt', '交易时间', true),
  amount('amount', '金额', true),
  direction('direction', '收支方向', false),
  type('type', '交易类型', false),
  accountNumber('accountNumber', '账户号', false),
  accountName('accountName', '账户名称', false),
  counterparty('counterparty', '对方户名', false),
  counterpartyAccount('counterpartyAccount', '对方账号', false),
  note('note', '备注', false),
  category('category', '分类', false),
  currency('currency', '币种', false),
  balanceAfter('balanceAfter', '余额', false);

  const SystemField(this.key, this.label, this.required);
  final String key;
  final String label;
  final bool required;
}

/// 字段映射结果：系统字段 → 文件列索引（null 表示不导入）。
class FieldMapping {
  const FieldMapping(this.columnIndexes);

  final Map<SystemField, int?> columnIndexes;

  int? indexOf(SystemField f) => columnIndexes[f];

  bool get isComplete =>
      SystemField.values.where((f) => f.required).every(
            (f) => columnIndexes[f] != null,
          );

  List<SystemField> get missingRequired => SystemField.values
      .where((f) => f.required && columnIndexes[f] == null)
      .toList();

  FieldMapping copyWith(SystemField field, int? index) {
    final next = Map<SystemField, int?>.from(columnIndexes);
    next[field] = index;
    return FieldMapping(next);
  }
}

/// 解析后的业务交易（尚未落库）。
class ParsedTransaction {
  const ParsedTransaction({
    required this.lineNo,
    required this.occurredAtMs,
    required this.rawTime,
    required this.amountMinor,
    required this.direction,
    required this.type,
    required this.counterparty,
    required this.counterpartyAccount,
    required this.note,
    required this.categoryName,
    required this.currency,
    required this.accountName,
    required this.accountNumberMasked,
    required this.accountNumberRaw,
    this.balanceAfterMinor,
  });

  final int lineNo;
  final int occurredAtMs;
  final String rawTime;
  final int amountMinor;
  final String direction;
  final String type;
  final String counterparty;
  final String counterpartyAccount;
  final String note;
  final String categoryName;
  final String currency;
  final String accountName;
  final String accountNumberMasked;

  /// 原始（未脱敏）号码，仅在内存中用于哈希，不落库。
  final String accountNumberRaw;
  final int? balanceAfterMinor;

  bool get isForeign => currency.toUpperCase() != 'CNY';
}

/// 映射 + 校验后的整体解析产物。
class MappedResult {
  const MappedResult({
    required this.transactions,
    required this.errors,
    required this.duplicatesInFile,
  });

  final List<ParsedTransaction> transactions;
  final List<ImportRowError> errors;

  /// 文件内重复的行号（已剔除，仅记录）。
  final List<int> duplicatesInFile;

  int get okCount => transactions.length;
  int get failCount => errors.length;
  int get skipCount => duplicatesInFile.length;
}

/// 纯解析阶段产物（无数据库访问，可跨 isolate 传递）。
class ImportStage {
  const ImportStage({
    required this.fileName,
    required this.parse,
    required this.mapping,
    required this.mapped,
    required this.errors,
    required this.fileDuplicates,
    required this.fileHash,
    required this.fileSize,
  });

  final String fileName;
  final ParseResult parse;
  final FieldMapping mapping;
  final MappedResult mapped;

  /// 真实失败（解析器错误 + 行校验错误），不含文件内重复。
  final List<ImportRowError> errors;

  /// 文件内重复（计入跳过，不计入失败）。
  final List<ImportRowError> fileDuplicates;
  final String fileHash;
  final int fileSize;
}
