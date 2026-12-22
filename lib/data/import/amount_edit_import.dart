import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/categories.dart';
import '../../core/fingerprint.dart';
import '../../core/sha256.dart';
import '../../core/text_norm.dart';
import '../db/app_database.dart';
import '../models/import_models.dart';
import 'import_service.dart';

/// 金额编辑异常码（SCENARIOS-SPEC §四 结果页「失败N+原因行」）。
/// 与 ImportErrorCode 共用展示通道，但语义是「改金额导入」专属。
abstract final class AmountEditErrorCode {
  static const ambiguousMatch = 'AMBIGUOUS_MATCH';
  static const messages = {ambiguousMatch: '同一日期+对方匹配到多笔，无法唯一改金额'};
}

/// 改金额导入结果（§四：新增N / 更新N / 失败N）。
class AmountEditCommitResult {
  const AmountEditCommitResult({
    required this.batchId,
    required this.inserted,
    required this.updated,
    required this.failed,
    required this.accountsCreated,
    required this.status,
    required this.errors,
  });

  final String batchId;

  /// 未匹配 → 新流水插入条数。
  final int inserted;

  /// 按(日期+对方)匹配到既有流水 → 改金额（含余额级联）条数。
  final int updated;

  /// 解析失败 + 歧义匹配条数。
  final int failed;
  final int accountsCreated;
  final ImportBatchStatus status;
  final List<ImportRowError> errors;
}

/// 改金额导入引擎（SCENARIOS-SPEC §四），复用现有 CSV/XLSX/OFX 解析与
/// 字段映射链路（[ImportService.buildStage]），仅替换写库策略：
/// - 按（本地日期 + 对方户名，同账户）匹配既有流水 →
///   `FmRepository.editTxnAmount` 语义改金额并重算余额级联；
///   注：规格字面写「按(日期+金额+对方)指纹匹配」，但现有指纹本身含金额
///   （core/fingerprint.dart），改过金额的表行永远匹配不上旧行，字面语义
///   无法实现「匹配→改金额」。故匹配键取（日期+对方），金额列即被修正的
///   目标值 —— 这是有意的契约偏差，已在 devB-report 说明。
/// - 未匹配 → 作为新流水插入（source=import，挂批次），按时间插入余额链
///   并平移其后各笔；
/// - 失败行（解析错误 / 歧义匹配）计入失败N 并落 import_error 明细。
/// 口令门禁在页面层（import_center）先过 `requestAmountEditUnlock`，
/// 本引擎只负责「解锁之后」的匹配与级联写入。
class AmountEditImport {
  AmountEditImport(this.db);

  final AppDatabase db;

  /// 一键完成：解析→映射→匹配→级联写入→批次结算。
  Future<AmountEditCommitResult> commit({
    required Uint8List bytes,
    required String fileName,
    FieldMapping? mappingOverride,
  }) async {
    final stage = ImportService.buildStage(
      bytes: bytes,
      fileName: fileName,
      mappingOverride: mappingOverride,
    );
    if (!stage.mapping.isComplete) {
      throw StateError('必填字段未完成映射，无法改金额导入');
    }
    return commitStage(stage);
  }

  /// 已解析阶段的落库（页面层若走过映射弹窗，直接传 stage 复用）。
  Future<AmountEditCommitResult> commitStage(ImportStage stage) async {
    if (!stage.mapping.isComplete) {
      throw StateError('必填字段未完成映射，无法改金额导入');
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final batchId = _newId('batch');
    final errors = <ImportRowError>[
      ...stage.errors,
      ...stage.fileDuplicates, // 文件内重复仍计入异常明细，不计失败。
    ];
    var inserted = 0;
    var updated = 0;
    // 失败 = 真实解析错误（不含文件内重复）+ 歧义匹配。
    var failed = stage.errors.length;
    var accountsCreated = 0;
    final touchedAccounts = <String>{};

    await db.transaction(() async {
      await db.importDao.createBatch(
        ImportBatchTableCompanion.insert(
          id: batchId,
          fileName: stage.fileName,
          fileHash: stage.fileHash,
          fileSize: stage.fileSize,
          encoding: Value(stage.parse.encoding),
          format: stage.parse.format.value,
          rowTotal: stage.parse.rowTotal,
          rowOk: 0,
          rowSkip: 0,
          rowFail: 0,
          strategy: const Value('amount_edit'),
          startedAt: now,
          status: ImportBatchStatus.running.value,
        ),
      );

      final categories = await db.categoryDao.listAll();
      final categoriesByName = {for (final c in categories) c.name: c};
      final accountCache = <String, Account>{};
      final existingAccounts =
          await db.accountDao.listAll(includeArchived: true);
      for (final a in existingAccounts) {
        if (a.numberHash != null) accountCache['num:${a.numberHash}'] = a;
        accountCache['name:${normalizeForFingerprint(a.name)}'] = a;
      }

      for (final t in stage.mapped.transactions) {
        final account = await _resolveAccount(
          t,
          accountCache,
          now,
          onCreate: () => accountsCreated++,
        );
        touchedAccounts.add(account.id);

        final matches = await _matchByDayAndCounterparty(account.id, t);
        if (matches.length == 1) {
          final existing = matches.single;
          // 改金额走 editTxnAmount 同一语义（余额链级联 + 账户回填）；
          // 日期不改（匹配即同日），避免级联集合与新日期错位。
          await _applyAmountEdit(
            existing,
            newAmountMinor: t.amountMinor,
            direction: t.direction,
            now: now,
          );
          updated++;
          continue;
        }
        if (matches.length > 1) {
          failed++;
          errors.add(ImportRowError(
            lineNo: t.lineNo,
            code: AmountEditErrorCode.ambiguousMatch,
            detail: AmountEditErrorCode.messages[
                AmountEditErrorCode.ambiguousMatch],
          ));
          continue;
        }
        // 未匹配 → 新流水插入，挂批次，可整批撤销。
        await _insertIntoChain(
          batchId: batchId,
          account: account,
          txn: t,
          category: _resolveCategory(t, categoriesByName),
          now: now,
        );
        inserted++;
      }

      // 余额回填（与 ImportService.commit 一致）：账户余额 = 该账户时间
      // 最大且带余额一笔的 balance_after（CNY）。无条件执行，保证
      // 「改到无余额链的旧行」也能对平账户总额。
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

      if (errors.isNotEmpty) {
        await db.importDao.insertErrors(
          errors
              .map((e) => ImportErrorTableCompanion.insert(
                    id: _newId('err'),
                    batchId: batchId,
                    lineNo: e.lineNo,
                    code: e.code,
                    detail: Value(e.detail),
                  ))
              .toList(),
        );
      }

      final ok = inserted + updated;
      final status = _batchStatus(ok: ok, failed: failed);
      await db.importDao.finishBatch(
        batchId,
        // 改金额批次：rowOk=新增, rowSkip=更新, rowFail=失败（页面按此渲染）。
        rowOk: inserted,
        rowSkip: updated,
        rowFail: failed,
        statusValue: status,
        finishedAt: DateTime.now().millisecondsSinceEpoch,
        strategy: 'amount_edit',
      );
    });

    final okTotal = inserted + updated;
    return AmountEditCommitResult(
      batchId: batchId,
      inserted: inserted,
      updated: updated,
      failed: failed,
      accountsCreated: accountsCreated,
      status: _batchStatus(ok: okTotal, failed: failed),
      errors: errors,
    );
  }

  static ImportBatchStatus _batchStatus({
    required int ok,
    required int failed,
  }) {
    if (ok > 0) {
      return failed > 0 ? ImportBatchStatus.partial : ImportBatchStatus.success;
    }
    return failed > 0 ? ImportBatchStatus.failed : ImportBatchStatus.unchanged;
  }

  /// 匹配：同账户、未删除、occurredAt 落在该行本地日期内、
  /// 对方户名归一化相等（core/text_norm.dart）。
  Future<List<Txn>> _matchByDayAndCounterparty(
    String accountId,
    ParsedTransaction t,
  ) async {
    final local = DateTime.fromMillisecondsSinceEpoch(t.occurredAtMs);
    final dayStart = DateTime(local.year, local.month, local.day)
        .millisecondsSinceEpoch;
    final dayEnd = dayStart + const Duration(days: 1).inMilliseconds;
    final rows = await (db.select(db.txnTable)
          ..where((x) =>
              x.accountId.equals(accountId) &
              x.deletedAt.isNull() &
              x.occurredAt.isBiggerOrEqualValue(dayStart) &
              x.occurredAt.isSmallerThanValue(dayEnd)))
        .get();
    final target = normalizeForFingerprint(t.counterparty);
    return rows
        .where((x) => normalizeForFingerprint(x.counterparty) == target)
        .toList();
  }

  /// 改一笔既有流水的金额/方向，并平移其后余额链 + 账户回填。
  /// 与 FmRepository.editTxnAmount 同语义；此处直连 db 以便与批次写入
  /// 共享同一事务（嵌套 savepoint 已验证可行，但避免跨类耦合）。
  Future<void> _applyAmountEdit(
    Txn old, {
    required int newAmountMinor,
    required String direction,
    required int now,
  }) async {
    final delta = newAmountMinor - old.amountMinor;
    final oldBalAfter = old.balanceAfterMinor;

    await (db.update(db.txnTable)
          ..where((x) => x.id.equals(old.id)))
        .write(TxnTableCompanion(
      amountMinor: Value(newAmountMinor),
      direction: Value(direction),
      balanceAfterMinor: oldBalAfter == null
          ? const Value.absent()
          : Value(oldBalAfter + delta),
      updatedAt: Value(now),
    ));

    if (oldBalAfter != null && delta != 0) {
      final later = await (db.select(db.txnTable)
            ..where((x) =>
                x.accountId.equals(old.accountId) &
                x.deletedAt.isNull() &
                x.id.equals(old.id).not() &
                (x.occurredAt.isBiggerThanValue(old.occurredAt) |
                    (x.occurredAt.equals(old.occurredAt) &
                        x.id.isBiggerThanValue(old.id)))))
          .get();
      for (final t in later) {
        final b = t.balanceAfterMinor;
        if (b == null) continue;
        await (db.update(db.txnTable)..where((x) => x.id.equals(t.id)))
            .write(TxnTableCompanion(
          balanceAfterMinor: Value(b + delta),
          updatedAt: Value(now),
        ));
      }
    }
  }

  /// 未匹配行按时间插入余额链：新行 balance_after = 前一笔 + 金额，
  /// 其后各笔平移金额；无前置余额链时新行不带余额（不参与回填）。
  Future<void> _insertIntoChain({
    required String batchId,
    required Account account,
    required ParsedTransaction txn,
    required String category,
    required int now,
  }) async {
    final id = _newId('txn');
    final prev = await (db.select(db.txnTable)
          ..where((x) =>
              x.accountId.equals(account.id) &
              x.deletedAt.isNull() &
              x.occurredAt.isSmallerThanValue(txn.occurredAtMs) &
              x.balanceAfterMinor.isNotNull())
          ..orderBy([(x) => OrderingTerm(expression: x.occurredAt, mode: OrderingMode.desc),
            (x) => OrderingTerm(expression: x.id, mode: OrderingMode.desc)])
          ..limit(1))
        .getSingleOrNull();

    final int? newBal =
        prev == null ? null : (prev.balanceAfterMinor ?? 0) + txn.amountMinor;

    if (newBal != null) {
      final later = await (db.select(db.txnTable)
            ..where((x) =>
                x.accountId.equals(account.id) &
                x.deletedAt.isNull() &
                x.occurredAt.isBiggerThanValue(txn.occurredAtMs) &
                x.balanceAfterMinor.isNotNull()))
          .get();
      for (final t in later) {
        await (db.update(db.txnTable)..where((x) => x.id.equals(t.id)))
            .write(TxnTableCompanion(
          balanceAfterMinor: Value(t.balanceAfterMinor! + txn.amountMinor),
          updatedAt: Value(now),
        ));
      }
    }

    final fp = buildFingerprint(
      accountKey: account.id,
      occurredAtMs: txn.occurredAtMs,
      amountMinor: txn.amountMinor,
      counterparty: txn.counterparty,
      note: txn.note,
    );
    await db.txnDao.insertOne(TxnTableCompanion.insert(
      id: id,
      accountId: account.id,
      occurredAt: txn.occurredAtMs,
      amountMinor: txn.amountMinor,
      currency: Value(txn.currency),
      direction: txn.direction,
      type: _optText(txn.type),
      counterparty: _optText(txn.counterparty),
      counterpartyAcct: _optText(txn.counterpartyAccount),
      note: _optText(txn.note),
      categoryId: Value(category),
      balanceAfterMinor: Value(newBal),
      source: 'import',
      importBatchId: Value(batchId),
      fingerprint: fp,
      rawTime: _optText(txn.rawTime),
      createdAt: now,
      updatedAt: now,
    ));
  }

  /// 分类落位与 ImportService 同规则（名称命中 → 内置规则 → 按方向兜底）。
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

  /// 账户解析与 ImportService 同规则：卡号哈希 → 账户名 → 未指定账户。
  Future<Account> _resolveAccount(
    ParsedTransaction t,
    Map<String, Account> cache,
    int now, {
    required void Function() onCreate,
  }) async {
    final key = ImportService.accountKeyOf(t);

    if (key == 'unspecified') {
      final cacheKey = 'name:${normalizeForFingerprint(unspecifiedAccountName)}';
      final existing = cache[cacheKey];
      if (existing != null) return existing;
      final created = await _createAccount(
        id: unspecifiedAccountId,
        name: unspecifiedAccountName,
        numberMasked: null,
        numberHash: null,
        type: 'debit',
        currency: 'CNY',
        now: now,
      );
      onCreate();
      cache[cacheKey] = created;
      return created;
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
          numberMasked:
              t.accountNumberMasked.isEmpty ? null : t.accountNumberMasked,
          numberHash: hash,
          type: t.accountName.contains('信用') ? 'credit' : 'debit',
          currency: t.currency,
          now: now,
        );
        onCreate();
      }
      cache[key] = account;
      cache['name:${normalizeForFingerprint(account.name)}'] = account;
      return account;
    }

    final normalizedName = normalizeForFingerprint(t.accountName);
    final byName = cache['name:$normalizedName'];
    if (byName != null) {
      cache[key] = byName;
      return byName;
    }
    final found = await db.accountDao.findByName(t.accountName.trim());
    if (found != null) {
      cache[key] = found;
      return found;
    }
    final created = await _createAccount(
      id: _newId('acct'),
      name: t.accountName.trim().isEmpty ? '未命名账户' : t.accountName.trim(),
      numberMasked: null,
      numberHash: null,
      type: t.accountName.contains('信用') ? 'credit' : 'debit',
      currency: t.currency,
      now: now,
    );
    onCreate();
    cache[key] = created;
    cache['name:$normalizedName'] = created;
    return created;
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
    await db.accountDao.upsert(AccountTableCompanion.insert(
      id: id,
      name: name,
      numberMasked: Value(numberMasked),
      numberHash: Value(numberHash),
      type: type,
      currency: Value(currency),
      sortOrder: Value(sortOrder),
      createdAt: now,
      updatedAt: now,
    ));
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

  static Value<String?> _optText(String? s) {
    final t = s?.trim() ?? '';
    return Value(t.isEmpty ? null : t);
  }

  static final Random _rand = Random();
  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_rand.nextInt(1 << 32)}';
}
