import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/categories.dart';
import '../models/import_models.dart';
import '../seed/demo_seed.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// 本地 SQLite 数据库（drift）。
/// 表结构与 data-model.md §4.2 对齐；schemaVersion 对应 PRAGMA user_version。
@DriftDatabase(
  tables: [
    AccountTable,
    CategoryTable,
    TxnTable,
    ImportBatchTable,
    ImportErrorTable,
    CategoryRuleTable,
    AppSettingsTable,
  ],
  daos: [
    AccountDao,
    CategoryDao,
    TxnDao,
    ImportDao,
    SettingsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : seedDemo = true, super(driftDatabase(name: 'finmirror'));

  /// 测试用：传入内存执行器；默认不写内置演示数据（[seedDemo] 可显式开启）。
  AppDatabase.forTesting(super.executor, {this.seedDemo = false});

  /// 打开时若本地库为空，写入内置演示数据（参考 App mockData.ts，见 demo_seed.dart）。
  final bool seedDemo;

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedSystemCategories();
        },
        onUpgrade: (m, from, to) async {
          // v2：交易表加 对方银行 / 流水号 / 银联指令号（2026-12-31）。
          if (from < 2) {
            await m.addColumn(txnTable, txnTable.counterpartyBank);
            await m.addColumn(txnTable, txnTable.serialNo);
            await m.addColumn(txnTable, txnTable.unionpayNo);
          }
        },
        beforeOpen: (details) async {
          // 完整性（data-model.md §9）
          await customStatement('PRAGMA foreign_keys = ON');
          if (seedDemo) {
            await seedDemoDataIfNeeded(this);
          }
        },
      );

  Future<void> _seedSystemCategories() async {
    await batch((b) {
      b.insertAll(
        categoryTable,
        systemCategories.map(
          (c) => CategoryTableCompanion.insert(
            id: c.id,
            name: c.name,
            kind: c.kind,
            icon: c.icon,
            colorIndex: c.colorIndex,
            sortOrder: Value(c.sortOrder),
            isSystem: const Value(1),
          ),
        ),
      );
    });
  }
}

@DriftAccessor(tables: [AccountTable])
class AccountDao extends DatabaseAccessor<AppDatabase> with _$AccountDaoMixin {
  AccountDao(super.db);

  Future<List<Account>> listAll({bool includeArchived = false}) {
    final q = select(accountTable)
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]);
    if (!includeArchived) {
      q.where((t) => t.isArchived.equals(0));
    }
    return q.get();
  }

  Future<Account?> findByNumberHash(String hash) => (select(accountTable)
        ..where((t) => t.numberHash.equals(hash)))
      .getSingleOrNull();

  Future<Account?> findById(String id) => (select(accountTable)
        ..where((t) => t.id.equals(id)))
      .getSingleOrNull();

  Future<Account?> findByName(String name) => (select(accountTable)
        ..where((t) => t.name.equals(name)))
      .getSingleOrNull();

  Future<void> upsert(AccountTableCompanion companion) =>
      into(accountTable).insertOnConflictUpdate(companion);

  Future<void> updateBalance(String id, int balanceMinor, int now) =>
      (update(accountTable)..where((t) => t.id.equals(id))).write(
        AccountTableCompanion(
          balanceMinor: Value(balanceMinor),
          updatedAt: Value(now),
        ),
      );

  Future<void> setArchived(String id, bool archived, int now) =>
      (update(accountTable)..where((t) => t.id.equals(id))).write(
        AccountTableCompanion(
          isArchived: Value(archived ? 1 : 0),
          updatedAt: Value(now),
        ),
      );
}

@DriftAccessor(tables: [CategoryTable])
class CategoryDao
    extends DatabaseAccessor<AppDatabase> with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Future<List<Category>> listAll() => (select(categoryTable)
        ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
      .get();

  Future<Category?> findByName(String name) => (select(categoryTable)
        ..where((t) => t.name.equals(name)))
      .getSingleOrNull();

  Future<Category?> findById(String id) => (select(categoryTable)
        ..where((t) => t.id.equals(id)))
      .getSingleOrNull();

  Future<void> upsert(CategoryTableCompanion companion) =>
      into(categoryTable).insertOnConflictUpdate(companion);
}

@DriftAccessor(tables: [TxnTable])
class TxnDao extends DatabaseAccessor<AppDatabase> with _$TxnDaoMixin {
  TxnDao(super.db);

  /// 分批查询已存在的指纹（避免 SQL 参数过多）。
  Future<Set<String>> existingFingerprints(Iterable<String> fingerprints) async {
    final result = <String>{};
    final list = fingerprints.toList();
    const chunk = 800;
    for (var i = 0; i < list.length; i += chunk) {
      final end = (i + chunk > list.length) ? list.length : i + chunk;
      final part = list.sublist(i, end);
      final rows = await (select(txnTable)
            ..where((t) => t.fingerprint.isIn(part)))
          .get();
      result.addAll(rows.map((r) => r.fingerprint));
    }
    return result;
  }

  Future<Txn?> findByFingerprint(String fingerprint) => (select(txnTable)
        ..where((t) => t.fingerprint.equals(fingerprint)))
      .getSingleOrNull();

  Future<void> insertOne(TxnTableCompanion companion) =>
      into(txnTable).insert(companion);

  Future<void> updateById(String id, TxnTableCompanion companion) =>
      (update(txnTable)..where((t) => t.id.equals(id))).write(companion);

  /// 按批次软删（批量撤销，data-model.md §4.3）。
  Future<int> softDeleteBatch(String batchId, int now) =>
      (update(txnTable)..where((t) => t.importBatchId.equals(batchId))).write(
        TxnTableCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );

  Future<List<Txn>> range({
    required int fromMs,
    required int toMs,
    String? accountId,
    int limit = 500,
  }) {
    final q = select(txnTable)
      ..where((t) =>
          t.deletedAt.isNull() &
          t.occurredAt.isBiggerOrEqualValue(fromMs) &
          t.occurredAt.isSmallerThanValue(toMs));
    if (accountId != null) {
      q.where((t) => t.accountId.equals(accountId));
    }
    q
      ..orderBy([(t) => OrderingTerm(expression: t.occurredAt, mode: OrderingMode.desc)])
      ..limit(limit);
    return q.get();
  }

  /// 该账户指定币种、时间最大且带余额的一条流水（余额回填用）。
  /// 本币账户余额只由 CNY 流水回填，外币流水不参与（BUG-09）。
  Future<Txn?> latestWithBalance(
    String accountId, {
    String? currency,
  }) =>
      (select(txnTable)
        ..where((t) {
          var w = t.accountId.equals(accountId) &
              t.balanceAfterMinor.isNotNull() &
              t.deletedAt.isNull();
          if (currency != null) w = w & t.currency.equals(currency);
          return w;
        })
        ..orderBy([
          (t) => OrderingTerm(expression: t.occurredAt, mode: OrderingMode.desc),
        ])
        ..limit(1))
      .getSingleOrNull();

  Future<List<Txn>> allActive() => (select(txnTable)
        ..where((t) => t.deletedAt.isNull()))
      .get();

  Future<int> countActive() async {
    final expr = countAll();
    final row = await (selectOnly(txnTable)
          ..addColumns([expr])
          ..where(txnTable.deletedAt.isNull()))
      .getSingle();
    return row.read(expr) ?? 0;
  }
}

@DriftAccessor(tables: [ImportBatchTable, ImportErrorTable, TxnTable])
class ImportDao extends DatabaseAccessor<AppDatabase> with _$ImportDaoMixin {
  ImportDao(super.db);

  Future<void> createBatch(ImportBatchTableCompanion companion) =>
      into(importBatchTable).insert(companion);

  Future<void> finishBatch(
    String id, {
    required int rowOk,
    required int rowSkip,
    required int rowFail,
    required ImportBatchStatus statusValue,
    required int finishedAt,
    String? strategy,
  }) =>
      (update(importBatchTable)..where((t) => t.id.equals(id))).write(
        ImportBatchTableCompanion(
          rowOk: Value(rowOk),
          rowSkip: Value(rowSkip),
          rowFail: Value(rowFail),
          status: Value(statusValue.value),
          finishedAt: Value(finishedAt),
          strategy: strategy == null
              ? const Value<String>.absent()
              : Value(strategy),
        ),
      );

  Future<void> insertErrors(List<ImportErrorTableCompanion> errors) async {
    if (errors.isEmpty) return;
    await batch((b) => b.insertAll(importErrorTable, errors));
  }

  Future<List<ImportBatch>> recentBatches({int limit = 20}) =>
      (select(importBatchTable)
            ..orderBy([
              (t) => OrderingTerm(expression: t.startedAt, mode: OrderingMode.desc),
            ])
            ..limit(limit))
          .get();

  Future<List<ImportError>> errorsOfBatch(String batchId) =>
      (select(importErrorTable)..where((t) => t.batchId.equals(batchId))).get();

  Future<ImportBatch?> batchById(String id) => (select(importBatchTable)
        ..where((t) => t.id.equals(id)))
      .getSingleOrNull();
}

@DriftAccessor(tables: [AppSettingsTable])
class SettingsDao
    extends DatabaseAccessor<AppDatabase> with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Future<String?> get(String key) async {
    final row = await (select(appSettingsTable)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> set(String key, String value, int now) =>
      into(appSettingsTable).insertOnConflictUpdate(
        AppSettingsTableCompanion.insert(
          key: key,
          value: value,
          updatedAt: now,
        ),
      );

  Future<Map<String, String>> all() async {
    final rows = await select(appSettingsTable).get();
    return {for (final r in rows) r.key: r.value};
  }
}
