import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/categories.dart';
import '../../core/encoding.dart';
import '../../core/fingerprint.dart';
import '../../core/sha256.dart';
import '../../core/text_norm.dart';
import '../db/app_database.dart';
import '../models/import_models.dart';
import 'csv_parser.dart';
import 'import_parser.dart';
import 'ofx_parser.dart';
import 'row_mapper.dart';
import 'template_mapping.dart';
import 'xlsx_parser.dart';

/// 空串视为 NULL（源文件常以空白代表缺失）。
Value<String?> _optText(String? s) {
  final t = s?.trim() ?? '';
  return Value(t.isEmpty ? null : t);
}

/// 导入引擎：解析 → 映射 → 冲突检测 → 单事务写库 → 批次结算。
/// 依据 layout-import.md §4–§8 与 interaction-flows.md §7。
class ImportService {
  ImportService(this.db);

  final AppDatabase db;
  static const RowMapper _mapper = RowMapper();

  /// 单文件上限：20 MB（layout-import.md §1）。
  static const int maxFileBytes = 20 * 1024 * 1024;

  /// 行数上限：200,000（layout-import.md §1）。
  static const int maxRows = 200000;

  /// 是否需要弹出字段映射步（BUG-11）：通用 CSV 一律进入，
  /// 其余格式仅在必填字段缺失时进入。
  static bool requiresMappingPrompt(
    ImportFormat format,
    FieldMapping mapping,
  ) =>
      format == ImportFormat.csvGeneric || !mapping.isComplete;

  /// 步骤 1–2：解析 + 映射（纯函数，可跨 isolate）。
  static ImportStage buildStage({
    required Uint8List bytes,
    required String fileName,
    FieldMapping? mappingOverride,
    void Function(int read, int ok, int failed, int skipped, int total)?
        onProgress,
  }) {
    if (bytes.length > maxFileBytes) {
      throw const ImportParseException(
        ImportErrorCode.tooLarge,
        '文件超过 20 MB，无法导入',
      );
    }
    final parse = _parseFile(bytes, fileName);
    if (parse.rowTotal > maxRows) {
      throw const ImportParseException(
        ImportErrorCode.tooManyRows,
        '文件行数超过 200,000 行，无法导入',
      );
    }
    final mapping = mappingOverride ?? _autoMapping(parse);
    final mapped = _mapper.mapAll(
      parse.rows,
      mapping,
      fingerprintOf: (t) => buildFingerprint(
        accountKey: accountKeyOf(t),
        occurredAtMs: t.occurredAtMs,
        amountMinor: t.amountMinor,
        counterparty: t.counterparty,
        note: t.note,
      ),
      onProgress: onProgress == null
          ? null
          : (r, o, f, s) => onProgress(r, o, f, s, parse.rowTotal),
    );

    final errors = <ImportRowError>[
      ...parse.rowErrors,
      ...mapped.errors,
    ];
    final duplicates = <ImportRowError>[
      for (final line in mapped.duplicatesInFile)
        ImportRowError(lineNo: line, code: ImportErrorCode.dupInFile),
    ];

    return ImportStage(
      fileName: fileName,
      parse: parse,
      mapping: mapping,
      mapped: mapped,
      errors: errors,
      fileDuplicates: duplicates,
      fileHash: sha256HexBytes(bytes),
      fileSize: bytes.length,
    );
  }

  /// 步骤 1–3：解析 + 映射 + 冲突检测（只读，不改库）。
  Future<ImportAnalysis> analyze({
    required Uint8List bytes,
    required String fileName,
    FieldMapping? mappingOverride,
  }) async {
    final stage = buildStage(
      bytes: bytes,
      fileName: fileName,
      mappingOverride: mappingOverride,
    );
    return completeAnalysis(stage);
  }

  /// 冲突检测（需要数据库）；供同步与 isolate 两条链路复用。
  Future<ImportAnalysis> completeAnalysis(ImportStage stage) async {
    // 冲突检测需要账户落库 id；未落库的账户不可能与历史冲突
    final accountKeyToId = await _existingAccountIds(stage.mapped.transactions);
    final candidates = <ParsedTransaction>[];
    final candidateFps = <String>[];
    for (final t in stage.mapped.transactions) {
      final accountId = accountKeyToId[accountKeyOf(t)];
      if (accountId == null) continue;
      candidates.add(t);
      candidateFps.add(_fingerprintFor(t, accountId));
    }
    final existingFps = await db.txnDao.existingFingerprints(candidateFps);
    final conflictTransactions = <ParsedTransaction>[
      for (var i = 0; i < candidates.length; i++)
        if (existingFps.contains(candidateFps[i])) candidates[i],
    ];

    return ImportAnalysis(
      fileName: stage.fileName,
      fileHash: stage.fileHash,
      fileSize: stage.fileSize,
      parse: stage.parse,
      mapping: stage.mapping,
      mapped: stage.mapped,
      errors: stage.errors,
      fileDuplicates: stage.fileDuplicates,
      conflictTransactions: conflictTransactions,
    );
  }

  /// 步骤 6：按策略单事务写库。任一步失败整批回滚。
  Future<ImportCommitResult> commit(
    ImportAnalysis analysis, {
    ImportStrategy strategy = ImportStrategy.skip,
    void Function(int done, int total)? onProgress,
  }) async {
    if (!analysis.mapping.isComplete) {
      throw StateError('必填字段未完成映射，无法导入');
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final batchId = _newId('batch');
    final batchErrors = <ImportRowError>[
      ...analysis.errors,
      ...analysis.fileDuplicates,
    ];
    var ok = 0;
    // 文件内重复属于「跳过」，不计失败。
    var skipped = analysis.fileDuplicates.length;
    final failed = analysis.errors.length;
    var accountsCreated = 0;
    final touchedAccounts = <String>{};
    final keepSuffix = <String, int>{};

    await db.transaction(() async {
      await db.importDao.createBatch(
        ImportBatchTableCompanion.insert(
          id: batchId,
          fileName: analysis.fileName,
          fileHash: analysis.fileHash,
          fileSize: analysis.fileSize,
          encoding: Value(analysis.parse.encoding),
          format: analysis.parse.format.value,
          rowTotal: analysis.parse.rowTotal,
          rowOk: 0,
          rowSkip: 0,
          rowFail: 0,
          strategy: Value(strategy.value),
          startedAt: now,
          status: ImportBatchStatus.running.value,
        ),
      );

      final categories = await db.categoryDao.listAll();
      final categoriesByName = {for (final c in categories) c.name: c};

      final accountCache = <String, Account>{};
      final existingAccounts = await db.accountDao.listAll(includeArchived: true);
      for (final a in existingAccounts) {
        if (a.numberHash != null) accountCache['num:${a.numberHash}'] = a;
        accountCache['name:${normalizeForFingerprint(a.name)}'] = a;
      }

      for (var i = 0; i < analysis.mapped.transactions.length; i++) {
        final t = analysis.mapped.transactions[i];
        onProgress?.call(i + 1, analysis.mapped.transactions.length);

        final account = await _resolveAccount(
          t,
          accountCache,
          now,
          onCreate: () => accountsCreated++,
        );
        touchedAccounts.add(account.id);

        final fp = _fingerprintFor(t, account.id);
        final existing = await db.txnDao.findByFingerprint(fp);

        if (existing != null) {
          switch (strategy) {
            case ImportStrategy.skip:
              skipped++;
              batchErrors.add(
                ImportRowError(
                  lineNo: t.lineNo,
                  code: ImportErrorCode.dupHistory,
                ),
              );
              continue;
            case ImportStrategy.overwrite:
              await db.txnDao.updateById(
                existing.id,
                TxnTableCompanion(
                  occurredAt: Value(t.occurredAtMs),
                  amountMinor: Value(t.amountMinor),
                  direction: Value(t.direction),
                  type: _optText(t.type),
                  counterparty: _optText(t.counterparty),
                  counterpartyAcct: _optText(t.counterpartyAccount),
                  note: _optText(t.note),
                  balanceAfterMinor: Value(t.balanceAfterMinor),
                  rawTime: _optText(t.rawTime),
                  updatedAt: Value(now),
                ),
              );
              ok++;
              continue;
            case ImportStrategy.keep:
              // 唯一索引要求指纹唯一；保留两份时追加序号后缀（D，见结果说明）
              final n = (keepSuffix[fp] ?? 0) + 1;
              keepSuffix[fp] = n;
              await _insertTxn(
                batchId: batchId,
                accountId: account.id,
                txn: t,
                fingerprint: '$fp#keep$n',
                category: _resolveCategory(t, categoriesByName),
                now: now,
              );
              ok++;
              continue;
          }
        }

        await _insertTxn(
          batchId: batchId,
          accountId: account.id,
          txn: t,
          fingerprint: fp,
          category: _resolveCategory(t, categoriesByName),
          now: now,
        );
        ok++;
      }

      // 余额回填：取该账户时间最大的一条 CNY balance_after（data-model.md §4.4）。
      // 外币流水不参与本币账户余额回填（BUG-09）。
      for (final accountId in touchedAccounts) {
        final latest = await db.txnDao.latestWithBalance(
          accountId,
          currency: 'CNY',
        );
        if (latest?.balanceAfterMinor != null) {
          await db.accountDao.updateBalance(
            accountId,
            latest!.balanceAfterMinor!,
            now,
          );
        }
      }

      if (batchErrors.isNotEmpty) {
        await db.importDao.insertErrors(
          batchErrors
              .map(
                (e) => ImportErrorTableCompanion.insert(
                  id: _newId('err'),
                  batchId: batchId,
                  lineNo: e.lineNo,
                  code: e.code,
                  detail: Value(e.detail),
                ),
              )
              .toList(),
        );
      }

      final statusValue = _batchStatus(ok: ok, skipped: skipped, failed: failed);
      await db.importDao.finishBatch(
        batchId,
        rowOk: ok,
        rowSkip: skipped,
        rowFail: failed,
        statusValue: statusValue,
        finishedAt: DateTime.now().millisecondsSinceEpoch,
        strategy: strategy.value,
      );
    });

    return ImportCommitResult(
      batchId: batchId,
      rowOk: ok,
      rowSkip: skipped,
      rowFail: failed,
      accountsCreated: accountsCreated,
      status: _batchStatus(ok: ok, skipped: skipped, failed: failed),
      errors: batchErrors,
    );
  }

  /// 批次状态：有成功行但有失败 → 部分成功；全失败才是 failed；
  /// 0 新增且全为跳过 → unchanged（无数据变化），不再误报「成功」。
  static ImportBatchStatus _batchStatus({
    required int ok,
    required int skipped,
    required int failed,
  }) {
    if (ok > 0) {
      return failed > 0 ? ImportBatchStatus.partial : ImportBatchStatus.success;
    }
    if (failed > 0) {
      return skipped > 0 ? ImportBatchStatus.partial : ImportBatchStatus.failed;
    }
    if (skipped > 0) return ImportBatchStatus.unchanged;
    return ImportBatchStatus.success;
  }

  /// 解析文件：按扩展名，内容嗅探兜底。
  ParseResult parseFile(Uint8List bytes, String fileName) =>
      _parseFile(bytes, fileName);

  static ParseResult _parseFile(Uint8List bytes, String fileName) {
    try {
      return _parseFileByExtension(bytes, fileName);
    } on UnsupportedEncodingException {
      throw const ImportParseException(
        ImportErrorCode.unsupportedEncoding,
        '文件编码无法识别，请另存为 UTF-8 后重试',
      );
    }
  }

  static ParseResult _parseFileByExtension(Uint8List bytes, String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.xlsx') || lower.endsWith('.xlsm')) {
      return const XlsxParser().parse(bytes, fileName: fileName);
    }
    if (lower.endsWith('.ofx') || lower.endsWith('.qfx')) {
      return const OfxParser().parse(bytes, fileName: fileName);
    }
    if (lower.endsWith('.csv') || lower.endsWith('.txt')) {
      return const CsvParser().parse(bytes, fileName: fileName);
    }
    // 未知扩展名：按内容嗅探
    if (bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B) {
      return const XlsxParser().parse(bytes, fileName: fileName);
    }
    final head = String.fromCharCodes(
      bytes.take(64).where((b) => b < 0x80),
    ).toUpperCase();
    if (head.contains('<OFX')) {
      return const OfxParser().parse(bytes, fileName: fileName);
    }
    return const CsvParser().parse(bytes, fileName: fileName);
  }

  static FieldMapping _autoMapping(ParseResult parse) {
    if (parse.format == ImportFormat.csvStandard) {
      return TemplateMapping.standard(parse.headers);
    }
    return TemplateMapping.heuristic(parse.headers);
  }

  /// 账户键：用于文件内去重与冲突检测预对齐。
  static String accountKeyOf(ParsedTransaction t) {
    final digits = t.accountNumberRaw.replaceAll(RegExp(r'\D'), '');
    if (digits.isNotEmpty) {
      return 'num:${sha256Hex(digits)}';
    }
    if (t.accountName.trim().isNotEmpty) {
      return 'name:${normalizeForFingerprint(t.accountName)}';
    }
    return 'unspecified';
  }

  String _fingerprintFor(ParsedTransaction t, String accountId) =>
      buildFingerprint(
        accountKey: accountId,
        occurredAtMs: t.occurredAtMs,
        amountMinor: t.amountMinor,
        counterparty: t.counterparty,
        note: t.note,
      );

  Future<Map<String, String>> _existingAccountIds(
    List<ParsedTransaction> txns,
  ) async {
    final result = <String, String>{};
    final hashToKey = <String, String>{};
    for (final t in txns) {
      final key = accountKeyOf(t);
      if (key.startsWith('num:')) {
        hashToKey[key.substring(4)] = key;
      }
    }
    for (final entry in hashToKey.entries) {
      final account = await db.accountDao.findByNumberHash(entry.key);
      if (account != null) result[entry.value] = account.id;
    }
    final named = <String, String>{};
    for (final t in txns) {
      final key = accountKeyOf(t);
      if (key.startsWith('name:')) named[key.substring(5)] = key;
    }
    if (named.isNotEmpty) {
      final accounts = await db.accountDao.listAll(includeArchived: true);
      for (final a in accounts) {
        final n = normalizeForFingerprint(a.name);
        final key = named[n];
        if (key != null) result[key] = a.id;
      }
    }
    return result;
  }

  Future<Account> _resolveAccount(
    ParsedTransaction t,
    Map<String, Account> cache,
    int now, {
    required void Function() onCreate,
  }) async {
    final key = accountKeyOf(t);

    // 未指定账户（固定 id）
    if (key == 'unspecified') {
      final existing = cache['name:${normalizeForFingerprint(unspecifiedAccountName)}'];
      if (existing != null) return existing;
      final account = await _createAccount(
        id: unspecifiedAccountId,
        name: unspecifiedAccountName,
        numberMasked: null,
        numberHash: null,
        type: 'debit',
        currency: 'CNY',
        now: now,
      );
      onCreate();
      cache['name:${normalizeForFingerprint(unspecifiedAccountName)}'] = account;
      return account;
    }

    final cached = cache[key];
    if (cached != null) return cached;

    final digits = t.accountNumberRaw.replaceAll(RegExp(r'\D'), '');
    Account? account;
    if (digits.isNotEmpty) {
      final hash = sha256Hex(digits);
      account = await db.accountDao.findByNumberHash(hash);
      if (account == null) {
        final displayName = t.accountName.trim().isNotEmpty
            ? t.accountName.trim()
            : t.accountNumberMasked;
        account = await _createAccount(
          id: _newId('acct'),
          name: displayName.isEmpty ? '未命名账户' : displayName,
          numberMasked: t.accountNumberMasked.isEmpty ? null : t.accountNumberMasked,
          numberHash: hash,
          type: _inferAccountType(t.accountName),
          currency: t.currency,
          now: now,
        );
        onCreate();
      }
      cache[key] = account;
      cache['name:${normalizeForFingerprint(account.name)}'] = account;
      return account;
    }

    // 仅账户名称
    final normalizedName = normalizeForFingerprint(t.accountName);
    final byName = cache['name:$normalizedName'];
    if (byName != null) {
      cache[key] = byName;
      return byName;
    }
    account = await db.accountDao.findByName(t.accountName.trim());
    if (account != null) {
      cache[key] = account;
      return account;
    }
    account = await _createAccount(
      id: _newId('acct'),
      name: t.accountName.trim().isEmpty ? '未命名账户' : t.accountName.trim(),
      numberMasked: null,
      numberHash: null,
      type: _inferAccountType(t.accountName),
      currency: t.currency,
      now: now,
    );
    onCreate();
    cache[key] = account;
    cache['name:$normalizedName'] = account;
    return account;
  }

  String _inferAccountType(String name) {
    if (name.contains('信用') || name.contains('信用卡')) return 'credit';
    if (name.contains('现金')) return 'cash';
    return 'debit';
  }

  Future<Account> _createAccount({
    required String id,
    required String name,
    required String? numberMasked,
    required String? numberHash,
    required String type,
    required String currency,
    required int now,
  }) async {
    final sortOrder = await db.accountDao.listAll(includeArchived: true).then(
          (list) => list.length,
        );
    await db.accountDao.upsert(
      AccountTableCompanion.insert(
        id: id,
        name: name,
        numberMasked: Value(numberMasked),
        numberHash: Value(numberHash),
        type: type,
        currency: Value(currency),
        sortOrder: Value(sortOrder),
        createdAt: now,
        updatedAt: now,
      ),
    );
    return Account(
      id: id,
      name: name,
      numberMasked: numberMasked,
      numberHash: numberHash,
      institution: null,
      type: type,
      currency: currency,
      balanceMinor: 0,
      creditLimitMinor: null,
      availableMinor: null,
      billDay: null,
      repayDay: null,
      colorIndex: 0,
      sortOrder: sortOrder,
      isArchived: 0,
      createdAt: now,
      updatedAt: now,
    );
  }

  String _resolveCategory(
    ParsedTransaction t,
    Map<String, Category> byName,
  ) {
    if (t.categoryName.trim().isNotEmpty) {
      final hit = byName[t.categoryName.trim()];
      if (hit != null) return hit.id;
    }
    final inferred = BuiltinCategoryRules.match(t.counterparty, t.note);
    if (inferred != null) return inferred;
    switch (t.direction) {
      case 'income':
      case 'refund':
        return 'other_income';
      case 'transfer':
        return 'transfer';
      default:
        return 'other_expense';
    }
  }

  Future<void> _insertTxn({
    required String batchId,
    required String accountId,
    required ParsedTransaction txn,
    required String fingerprint,
    required String category,
    required int now,
  }) async {
    await db.txnDao.insertOne(
      TxnTableCompanion.insert(
        id: _newId('txn'),
        accountId: accountId,
        occurredAt: txn.occurredAtMs,
        amountMinor: txn.amountMinor,
        currency: Value(txn.currency),
        direction: txn.direction,
        type: _optText(txn.type),
        counterparty: _optText(txn.counterparty),
        counterpartyAcct: _optText(txn.counterpartyAccount),
        note: _optText(txn.note),
        categoryId: Value(category),
        balanceAfterMinor: Value(txn.balanceAfterMinor),
        source: 'import',
        importBatchId: Value(batchId),
        fingerprint: fingerprint,
        rawTime: _optText(txn.rawTime),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  static final Random _rand = Random();
  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_rand.nextInt(1 << 32)}';
}

/// 分析结果（对应导入预览页）。
class ImportAnalysis {
  const ImportAnalysis({
    required this.fileName,
    required this.fileHash,
    required this.fileSize,
    required this.parse,
    required this.mapping,
    required this.mapped,
    required this.errors,
    required this.fileDuplicates,
    required this.conflictTransactions,
  });

  final String fileName;
  final String fileHash;
  final int fileSize;
  final ParseResult parse;
  final FieldMapping mapping;
  final MappedResult mapped;

  /// 真实失败（不含文件内重复）。
  final List<ImportRowError> errors;

  /// 文件内重复（计入跳过）。
  final List<ImportRowError> fileDuplicates;
  final List<ParsedTransaction> conflictTransactions;

  int get conflictCount => conflictTransactions.length;

  /// 识别到的账户数（按账户键去重）。
  int get accountCount => mapped.transactions
      .map(ImportService.accountKeyOf)
      .toSet()
      .length;

  List<String> get distinctCategories =>
      mapped.transactions
          .map((t) => t.categoryName)
          .where((c) => c.isNotEmpty)
          .toSet()
          .toList();

  bool get canCommit => mapping.isComplete && mapped.transactions.isNotEmpty;
}

class ImportCommitResult {
  const ImportCommitResult({
    required this.batchId,
    required this.rowOk,
    required this.rowSkip,
    required this.rowFail,
    required this.accountsCreated,
    required this.status,
    required this.errors,
  });

  final String batchId;
  final int rowOk;
  final int rowSkip;
  final int rowFail;
  final int accountsCreated;
  final ImportBatchStatus status;
  final List<ImportRowError> errors;
}
