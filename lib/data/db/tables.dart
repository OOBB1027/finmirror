import 'package:drift/drift.dart';

/// SQLite 表定义，严格对齐 docs/reverse/data-model.md §4.2 的 DDL。
/// 金额列一律 INTEGER 分；时间列一律 UTC 毫秒。

@DataClassName('Account')
@TableIndex(name: 'idx_account_type', columns: {#type})
class AccountTable extends Table {
  @override
  String get tableName => 'account';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get numberMasked => text().nullable().named('number_masked')();
  TextColumn get numberHash => text().nullable().named('number_hash')();
  TextColumn get institution => text().nullable()();

  /// debit | credit | internet | cash | other
  TextColumn get type => text()();
  TextColumn get currency =>
      text().withDefault(const Constant('CNY'))();
  IntColumn get balanceMinor =>
      integer().withDefault(const Constant(0)).named('balance_minor')();
  IntColumn get creditLimitMinor =>
      integer().nullable().named('credit_limit_minor')();
  IntColumn get availableMinor =>
      integer().nullable().named('available_minor')();
  IntColumn get billDay => integer().nullable().named('bill_day')();
  IntColumn get repayDay => integer().nullable().named('repay_day')();
  IntColumn get colorIndex =>
      integer().withDefault(const Constant(0)).named('color_index')();
  IntColumn get sortOrder =>
      integer().withDefault(const Constant(0)).named('sort_order')();
  IntColumn get isArchived =>
      integer().withDefault(const Constant(0)).named('is_archived')();
  IntColumn get createdAt => integer().named('created_at')();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Category')
@TableIndex(name: 'uq_category_name', columns: {#name}, unique: true)
class CategoryTable extends Table {
  @override
  String get tableName => 'category';

  TextColumn get id => text()();
  TextColumn get name => text()();

  /// expense | income | both
  TextColumn get kind => text()();
  TextColumn get icon => text()();
  IntColumn get colorIndex => integer().named('color_index')();
  IntColumn get sortOrder =>
      integer().withDefault(const Constant(0)).named('sort_order')();
  IntColumn get isSystem =>
      integer().withDefault(const Constant(1)).named('is_system')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Txn')
@TableIndex(name: 'uq_txn_fingerprint', columns: {#fingerprint}, unique: true)
@TableIndex(name: 'idx_txn_time', columns: {#occurredAt})
@TableIndex(name: 'idx_txn_account_time', columns: {#accountId, #occurredAt})
@TableIndex(name: 'idx_txn_category_time', columns: {#categoryId, #occurredAt})
class TxnTable extends Table {
  @override
  String get tableName => 'txn';

  TextColumn get id => text()();
  TextColumn get accountId =>
      text().references(AccountTable, #id).named('account_id')();
  IntColumn get occurredAt => integer().named('occurred_at')();

  /// 有符号：收入 > 0，支出 < 0
  IntColumn get amountMinor => integer().named('amount_minor')();
  TextColumn get currency => text().withDefault(const Constant('CNY'))();

  /// income | expense | transfer | refund
  TextColumn get direction => text()();
  TextColumn get type => text().nullable()();
  TextColumn get counterparty => text().nullable()();
  TextColumn get counterpartyAcct =>
      text().nullable().named('counterparty_acct')();

  /// 对方银行（如「平安银行」「交通银行」）；v2 起单独存，不再从户名字串拆。
  TextColumn get counterpartyBank =>
      text().nullable().named('counterparty_bank')();

  /// 流水号（银行流水号 / 交易流水号）。
  TextColumn get serialNo => text().nullable().named('serial_no')();

  /// 银联指令号（转账详情页用）。
  TextColumn get unionpayNo => text().nullable().named('unionpay_no')();
  TextColumn get note => text().nullable()();
  TextColumn get categoryId =>
      text().nullable().references(CategoryTable, #id).named('category_id')();
  IntColumn get balanceAfterMinor =>
      integer().nullable().named('balance_after_minor')();

  /// import | manual
  TextColumn get source => text()();
  TextColumn get importBatchId => text()
      .nullable()
      .references(ImportBatchTable, #id)
      .named('import_batch_id')();
  TextColumn get fingerprint => text()();
  TextColumn get rawTime => text().nullable().named('raw_time')();
  IntColumn get createdAt => integer().named('created_at')();
  IntColumn get updatedAt => integer().named('updated_at')();
  IntColumn get deletedAt => integer().nullable().named('deleted_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ImportBatch')
class ImportBatchTable extends Table {
  @override
  String get tableName => 'import_batch';

  TextColumn get id => text()();
  TextColumn get fileName => text().named('file_name')();
  TextColumn get fileHash => text().named('file_hash')();
  IntColumn get fileSize => integer().named('file_size')();
  TextColumn get encoding => text().nullable()();

  /// csv_standard | csv_generic | json | xlsx | ofx | unknown
  TextColumn get format => text()();
  IntColumn get rowTotal => integer().named('row_total')();
  IntColumn get rowOk => integer().named('row_ok')();
  IntColumn get rowSkip => integer().named('row_skip')();
  IntColumn get rowFail => integer().named('row_fail')();

  /// skip | keep | overwrite
  TextColumn get strategy => text().nullable()();
  IntColumn get startedAt => integer().named('started_at')();
  IntColumn get finishedAt => integer().nullable().named('finished_at')();

  /// running | success | partial | failed | cancelled
  TextColumn get status => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ImportError')
@TableIndex(name: 'idx_import_error_batch', columns: {#batchId})
class ImportErrorTable extends Table {
  @override
  String get tableName => 'import_error';

  TextColumn get id => text()();
  TextColumn get batchId =>
      text().references(ImportBatchTable, #id).named('batch_id')();
  IntColumn get lineNo => integer().named('line_no')();
  TextColumn get code => text()();
  TextColumn get detail => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryRule')
@TableIndex(name: 'idx_rule_priority', columns: {#priority})
class CategoryRuleTable extends Table {
  @override
  String get tableName => 'category_rule';

  TextColumn get id => text()();

  /// counterparty | note
  TextColumn get matchField => text().named('match_field')();
  TextColumn get pattern => text()();
  TextColumn get categoryId =>
      text().references(CategoryTable, #id).named('category_id')();
  IntColumn get priority => integer().withDefault(const Constant(0))();

  /// builtin | user
  TextColumn get source => text()();
  IntColumn get hitCount =>
      integer().withDefault(const Constant(0)).named('hit_count')();
  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AppSetting')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column> get primaryKey => {key};
}
