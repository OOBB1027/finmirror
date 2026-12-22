import 'package:drift/drift.dart';

import '../core/fingerprint.dart';
import '../core/periods.dart';
import 'db/app_database.dart';
import 'services/balance_service.dart';

/// 页面层只读查询入口。
/// 只做 SELECT / 设置写入，不改动 FM-7 数据层的导入与去重语义。

/// 流水筛选条件（流水明细页）。
class TxnFilter {
  const TxnFilter({
    this.accountId,
    this.month,
    this.direction,
    this.categoryId,
    this.categoryIds = const <String>{},
    this.keyword,
    this.fromMs,
    this.toMs,
    this.onlyUncategorized = false,
    this.limit = 200,
    this.offset = 0,
  });

  /// null = 全部账户。
  final String? accountId;
  final MonthRange? month;

  /// income | expense | transfer | refund；null = 不过滤。
  final String? direction;
  final String? categoryId;
  final Set<String> categoryIds;
  final String? keyword;

  /// 自定义日期区间（本地时区日界线转 UTC 毫秒），优先于 month。
  final int? fromMs;
  final int? toMs;
  final bool onlyUncategorized;
  final int limit;
  final int offset;

  TxnFilter copyWith({
    String? accountId,
    bool clearAccount = false,
    MonthRange? month,
    bool clearMonth = false,
    String? direction,
    bool clearDirection = false,
    String? categoryId,
    bool clearCategory = false,
    Set<String>? categoryIds,
    String? keyword,
    bool clearKeyword = false,
    int? fromMs,
    bool clearFrom = false,
    int? toMs,
    bool clearTo = false,
    bool? onlyUncategorized,
    int? limit,
    int? offset,
  }) {
    return TxnFilter(
      accountId: clearAccount ? null : (accountId ?? this.accountId),
      month: clearMonth ? null : (month ?? this.month),
      direction: clearDirection ? null : (direction ?? this.direction),
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      categoryIds: categoryIds ?? this.categoryIds,
      keyword: clearKeyword ? null : (keyword ?? this.keyword),
      fromMs: clearFrom ? null : (fromMs ?? this.fromMs),
      toMs: clearTo ? null : (toMs ?? this.toMs),
      onlyUncategorized: onlyUncategorized ?? this.onlyUncategorized,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
    );
  }

  bool get hasFilter =>
      accountId != null ||
      direction != null ||
      categoryId != null ||
      categoryIds.isNotEmpty ||
      fromMs != null ||
      toMs != null ||
      (month != null) ||
      (keyword != null && keyword!.trim().isNotEmpty) ||
      onlyUncategorized;

  @override
  bool operator ==(Object other) =>
      other is TxnFilter &&
      other.accountId == accountId &&
      other.month == month &&
      other.direction == direction &&
      other.categoryId == categoryId &&
      other.categoryIds.length == categoryIds.length &&
      other.categoryIds.containsAll(categoryIds) &&
      other.keyword == keyword &&
      other.fromMs == fromMs &&
      other.toMs == toMs &&
      other.onlyUncategorized == onlyUncategorized &&
      other.limit == limit &&
      other.offset == offset;

  @override
  int get hashCode => Object.hash(
        accountId,
        month,
        direction,
        categoryId,
        categoryIds.length,
        keyword,
        fromMs,
        toMs,
        onlyUncategorized,
        limit,
        offset,
      );
}

/// 分类占比（统计页）。
class CategoryStat {
  const CategoryStat({
    required this.categoryId,
    required this.name,
    required this.colorIndex,
    required this.icon,
    required this.amountMinor,
    required this.count,
    required this.share,
  });

  final String categoryId;
  final String name;
  final int colorIndex;
  final String icon;
  final int amountMinor;
  final int count;
  final double share;
}

/// 某月指标（趋势图 + 汇总卡）。
class MonthStat {
  const MonthStat({
    required this.month,
    required this.incomeMinor,
    required this.expenseMinor,
  });

  final MonthRange month;
  final int incomeMinor;
  final int expenseMinor;

  int get netMinor => incomeMinor - expenseMinor;
}

/// 账户统计（首页明细/资产页）。
class AccountGroupStats {
  const AccountGroupStats({
    required this.totalMinor,
    required this.profitMinor,
    required this.lastProfitMs,
  });

  final int totalMinor;
  final int profitMinor;
  final int? lastProfitMs;
}

class FmRepository {
  FmRepository(this.db);

  final AppDatabase db;

  Future<List<Account>> accounts({bool includeArchived = false}) =>
      db.accountDao.listAll(includeArchived: includeArchived);

  Future<List<Category>> categories() => db.categoryDao.listAll();

  Future<Map<String, Category>> categoryMap() async {
    final list = await categories();
    return {for (final c in list) c.id: c};
  }

  Future<List<Txn>> transactions(TxnFilter filter) {
    final q = db.select(db.txnTable)
      ..where((t) => t.deletedAt.isNull());

    final month = filter.month;
    if (month != null) {
      q.where(
        (t) =>
            t.occurredAt.isBiggerOrEqualValue(month.startMs) &
            t.occurredAt.isSmallerThanValue(month.endMs),
      );
    }
    if (filter.fromMs != null) {
      final from = filter.fromMs!;
      q.where((t) => t.occurredAt.isBiggerOrEqualValue(from));
    }
    if (filter.toMs != null) {
      final to = filter.toMs!;
      q.where((t) => t.occurredAt.isSmallerThanValue(to));
    }
    if (filter.accountId != null) {
      final id = filter.accountId!;
      q.where((t) => t.accountId.equals(id));
    }
    if (filter.direction != null) {
      final dir = filter.direction!;
      q.where((t) => t.direction.equals(dir));
    }
    if (filter.categoryId != null) {
      final id = filter.categoryId!;
      q.where((t) => t.categoryId.equals(id));
    }
    if (filter.categoryIds.isNotEmpty) {
      final ids = filter.categoryIds.toList();
      q.where((t) => t.categoryId.isIn(ids));
    }
    if (filter.onlyUncategorized) {
      q.where((t) => t.categoryId.isNull());
    }
    final keyword = filter.keyword?.trim();
    if (keyword != null && keyword.isNotEmpty) {
      final pattern = '%$keyword%';
      q.where(
        (t) =>
            t.counterparty.like(pattern) |
            t.note.like(pattern) |
            t.type.like(pattern),
      );
    }

    q
      ..orderBy([
        (t) => OrderingTerm(expression: t.occurredAt, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
      ])
      ..limit(filter.limit, offset: filter.offset);
    return q.get();
  }

  /// 全部有效流水（统计聚合用；月份范围在 Dart 侧裁剪）。
  Future<List<Txn>> allActiveTxns() => db.txnDao.allActive();

  Future<List<Txn>> txnsInRange({required int fromMs, required int toMs}) =>
      db.txnDao.range(fromMs: fromMs, toMs: toMs, limit: 100000);

  /// 该月流水（含转账/退款，供统计派生）。
  Future<List<Txn>> txnsOfMonth(MonthRange month) =>
      txnsInRange(fromMs: month.startMs, toMs: month.endMs);

  Future<MonthlySummary> monthlySummary(MonthRange month) async {
    final current = await txnsOfMonth(month);
    final prevMonth = month.previous;
    final previous = await txnsOfMonth(prevMonth);
    return BalanceCalculator.monthly(
      [
        for (final t in current)
          TxnSnapshot(
            amountMinor: t.amountMinor,
            direction: t.direction,
            occurredAtMs: t.occurredAt,
            categoryId: t.categoryId,
            currency: t.currency,
          ),
        for (final t in previous)
          TxnSnapshot(
            amountMinor: t.amountMinor,
            direction: t.direction,
            occurredAtMs: t.occurredAt,
            categoryId: t.categoryId,
            currency: t.currency,
          ),
      ],
      monthStartMs: month.startMs,
      monthEndMs: month.endMs,
      lastMonthStartMs: prevMonth.startMs,
      lastMonthEndMs: prevMonth.endMs,
    );
  }

  /// 按分类聚合支出（仅支出方向，转账不计）。
  Future<List<CategoryStat>> categoryStats(MonthRange month) async {
    final txns = await txnsOfMonth(month);
    final shares = BalanceCalculator.categoryShares([
      for (final t in txns)
        TxnSnapshot(
          amountMinor: t.amountMinor,
          direction: t.direction,
          occurredAtMs: t.occurredAt,
          categoryId: t.categoryId,
          currency: t.currency,
        ),
    ]);
    final cats = await categoryMap();
    final counts = <String, int>{};
    for (final t in txns) {
      if (!_isCny(t)) continue;
      if (t.direction == 'transfer' || t.amountMinor >= 0) continue;
      final key = t.categoryId ?? 'other_expense';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return [
      for (final s in shares)
        CategoryStat(
          categoryId: s.categoryId,
          name: cats[s.categoryId]?.name ?? '其他支出',
          colorIndex: cats[s.categoryId]?.colorIndex ?? 12,
          icon: cats[s.categoryId]?.icon ?? 'more_horiz',
          amountMinor: s.expenseMinor,
          count: counts[s.categoryId] ?? 0,
          share: s.share,
        ),
    ];
  }

  /// 近 n 个月收支趋势（升序）。
  Future<List<MonthStat>> monthTrend(MonthRange current, {int months = 6}) async {
    final ranges = recentMonths(current, months);
    final from = ranges.first.startMs;
    final to = ranges.last.endMs;
    final txns = await txnsInRange(fromMs: from, toMs: to);
    return [
      for (final r in ranges)
        _statOf(r, txns),
    ];
  }

  MonthStat _statOf(MonthRange range, List<Txn> txns) {
    var income = 0;
    var expense = 0;
    for (final t in txns) {
      if (!_isCny(t)) continue;
      if (t.direction == 'transfer') continue;
      if (!inRange(t.occurredAt, range.startMs, range.endMs)) continue;
      if (t.amountMinor > 0) {
        income += t.amountMinor;
      } else if (t.amountMinor < 0) {
        expense += -t.amountMinor;
      }
    }
    return MonthStat(month: range, incomeMinor: income, expenseMinor: expense);
  }

  /// 统计合计只纳入 CNY 流水（BUG-09：外币不做汇率折算）。
  bool _isCny(Txn t) => t.currency.toUpperCase() == 'CNY';

  Future<AssetSummary> assetSummary() async {
    final list = await accounts();
    return BalanceCalculator.assets([
      for (final a in list)
        AccountSnapshot(
          id: a.id,
          type: a.type,
          balanceMinor: a.balanceMinor,
          currency: a.currency,
          creditLimitMinor: a.creditLimitMinor,
          availableMinor: a.availableMinor,
          isArchived: a.isArchived == 1,
        ),
    ]);
  }

  /// 本月某分类的收支绝对值。
  Future<int> monthCategoryTotal(
    MonthRange month,
    String categoryId, {
    bool income = false,
  }) async {
    final txns = await txnsOfMonth(month);
    var total = 0;
    for (final t in txns) {
      if (!_isCny(t)) continue;
      if (t.categoryId != categoryId) continue;
      if (income ? t.amountMinor > 0 : t.amountMinor < 0) {
        total += t.amountMinor.abs();
      }
    }
    return total;
  }

  /// 某分类在区间内的收入、支出绝对值。
  Future<(int incomeMinor, int expenseMinor)> categoryTotalsInRange(
    String categoryId, {
    required int fromMs,
    required int toMs,
  }) async {
    final txns = await txnsInRange(fromMs: fromMs, toMs: toMs);
    var income = 0;
    var expense = 0;
    for (final t in txns) {
      if (!_isCny(t)) continue;
      if (t.categoryId != categoryId) continue;
      if (t.amountMinor > 0) {
        income += t.amountMinor;
      } else if (t.amountMinor < 0) {
        expense += -t.amountMinor;
      }
    }
    return (income, expense);
  }

  /// 最近一条某分类流水的时间。
  Future<int?> lastCategoryTxnMs(String categoryId) async {
    final rows = await (db.select(db.txnTable)
          ..where((t) => t.deletedAt.isNull() & t.categoryId.equals(categoryId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.occurredAt, mode: OrderingMode.desc),
          ])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : rows.first.occurredAt;
  }

  /// 未分类流水笔数（首页待办）。
  Future<int> uncategorizedCount() async {
    final q = db.select(db.txnTable)
      ..where((t) => t.deletedAt.isNull() & t.categoryId.isNull());
    final rows = await q.get();
    return rows.length;
  }

  Future<List<ImportBatch>> importBatches({int limit = 20}) =>
      db.importDao.recentBatches(limit: limit);

  Future<ImportBatch?> importBatch(String id) => db.importDao.batchById(id);

  Future<List<ImportError>> importErrors(String batchId) =>
      db.importDao.errorsOfBatch(batchId);

  Future<Map<String, String>> settings() => db.settingsDao.all();

  Future<void> setSetting(String key, String value) =>
      db.settingsDao.set(key, value, DateTime.now().millisecondsSinceEpoch);

  Future<Account?> accountById(String id) async {
    final rows = await (db.select(db.accountTable)
          ..where((t) => t.id.equals(id)))
        .get();
    return rows.isEmpty ? null : rows.first;
  }

  /// 新增/编辑账户（页面层表单写入）。
  Future<void> upsertAccount(AccountTableCompanion companion) =>
      db.accountDao.upsert(companion);

  /// 解绑 / 恢复账户（软删除，流水保留）。
  Future<void> setArchived(String id, bool archived, int now) =>
      db.accountDao.setArchived(id, archived, now);

  /// 按卡号哈希查重。
  Future<Account?> accountByNumberHash(String hash) =>
      db.accountDao.findByNumberHash(hash);

  Future<Txn?> txnById(String id) async {
    final rows = await (db.select(db.txnTable)
          ..where((t) => t.id.equals(id)))
        .get();
    return rows.isEmpty ? null : rows.first;
  }

  /// 改金额（口令门禁后调用，SCENARIOS-SPEC §三）：
  /// 更新流水金额/方向（可选改日期）。余额链保持逐笔一致的做法：
  /// 先撤销该笔旧金额对「旧位置之后」各笔的影响，再按新位置重新计入新金额
  /// ——未改日期时这两步合并为「其后各笔平移差值」，与基线测试锁定的语义
  /// 完全一致；改日期时该笔自身按新前驱重锚定。
  /// 账户余额取该账户带余额的最新一笔（balance_service 语义）。
  Future<int> editTxnAmount(
    String txnId, {
    required int newAmountMinor,
    String? direction,
    int? occurredAt,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return db.transaction(() async {
      final rows = await (db.select(db.txnTable)
            ..where((t) => t.id.equals(txnId)))
          .get();
      if (rows.isEmpty) return 0;
      final old = rows.first;
      final delta = newAmountMinor - old.amountMinor;
      final oldBalAfter = old.balanceAfterMinor;
      // 「其后」判定用改后时间：日期同时被改时，级联集合随新位置重算
      // （未改日期时 effectiveAt == old.occurredAt，语义与锁定的基线一致）。
      final effectiveAt = occurredAt ?? old.occurredAt;
      final dateChanged = occurredAt != null && occurredAt != old.occurredAt;

      // 该笔自身：金额/方向/（可选）日期更新；余额链修复见下。
      await (db.update(db.txnTable)..where((t) => t.id.equals(txnId))).write(
        TxnTableCompanion(
          amountMinor: Value(newAmountMinor),
          direction:
              direction == null ? const Value.absent() : Value(direction),
          occurredAt: occurredAt == null
              ? const Value.absent()
              : Value(occurredAt),
          updatedAt: Value(now),
        ),
      );

      if (oldBalAfter != null) {
        // 1) 撤销：旧位置之后的各笔减去旧金额（该笔旧贡献清零）。
        final afterOld = await (db.select(db.txnTable)
              ..where((t) =>
                  t.accountId.equals(old.accountId) &
                  t.deletedAt.isNull() &
                  t.id.equals(txnId).not() &
                  (t.occurredAt.isBiggerThanValue(old.occurredAt) |
                      (t.occurredAt.equals(old.occurredAt) &
                          t.id.isBiggerThanValue(old.id)))))
            .get();
        for (final t in afterOld) {
          final b = t.balanceAfterMinor;
          if (b == null) continue;
          await (db.update(db.txnTable)..where((t2) => t2.id.equals(t.id)))
              .write(TxnTableCompanion(
            balanceAfterMinor: Value(b - old.amountMinor),
            updatedAt: Value(now),
          ));
        }

        // 2) 该笔自身：日期变更时按新位置前一笔重锚定；
        //    否则维持「旧余额 + delta」（与锁定基线一致）。
        Txn? prevNew;
        if (dateChanged) {
          prevNew = await (db.select(db.txnTable)
                ..where((t) =>
                    t.accountId.equals(old.accountId) &
                    t.deletedAt.isNull() &
                    t.id.equals(txnId).not() &
                    t.balanceAfterMinor.isNotNull() &
                    (t.occurredAt.isSmallerThanValue(effectiveAt) |
                        (t.occurredAt.equals(effectiveAt) &
                            t.id.isSmallerThanValue(old.id))))
                ..orderBy([
                  (t) => OrderingTerm(
                      expression: t.occurredAt, mode: OrderingMode.desc),
                  (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
                ])
                ..limit(1))
              .getSingleOrNull();
        }
        final newSelf = prevNew == null
            ? oldBalAfter + delta
            : prevNew.balanceAfterMinor! + newAmountMinor;
        await (db.update(db.txnTable)..where((t) => t.id.equals(txnId))).write(
          TxnTableCompanion(
            balanceAfterMinor: Value(newSelf),
            updatedAt: Value(now),
          ),
        );

        // 3) 计入：新位置之后的各笔加上新金额（未改日期时 1+3 合并为
        //    「其后各笔平移差值」，与锁定的级联基线一致）。
        final afterNew = await (db.select(db.txnTable)
              ..where((t) =>
                  t.accountId.equals(old.accountId) &
                  t.deletedAt.isNull() &
                  t.id.equals(txnId).not() &
                  t.balanceAfterMinor.isNotNull() &
                  (t.occurredAt.isBiggerThanValue(effectiveAt) |
                      (t.occurredAt.equals(effectiveAt) &
                          t.id.isBiggerThanValue(old.id)))))
            .get();
        for (final t in afterNew) {
          await (db.update(db.txnTable)..where((t2) => t2.id.equals(t.id)))
              .write(TxnTableCompanion(
            balanceAfterMinor: Value(t.balanceAfterMinor! + newAmountMinor),
            updatedAt: Value(now),
          ));
        }

        // 账户余额 = 该账户带余额、时间最大一笔的 balance_after
        // （balance_service / 导入回填同语义）。
        final latest = await db.txnDao.latestWithBalance(
          old.accountId,
          currency: 'CNY',
        );
        if (latest?.balanceAfterMinor != null) {
          await db.accountDao.updateBalance(
              old.accountId, latest!.balanceAfterMinor!, now);
        }
      }
      return delta;
    });
  }

  /// 手工记账（口令门禁后调用）：插入一笔 source=manual 流水并按时间
  /// 插入余额链：balance_after = 前一笔余额 + 新金额（无前置链时用账户
  /// 当前余额，即「当前余额 + 金额」基线语义），其后各笔平移新金额，
  /// 账户余额取带余额的最新一笔。
  Future<Txn> insertManualTxn({
    required String accountId,
    required int occurredAt,
    required int amountMinor,
    required String direction,
    String? counterparty,
    String? note,
    String? categoryId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return db.transaction(() async {
      final acc = await db.accountDao.findById(accountId);
      final base = acc?.balanceMinor ?? 0;

      // 前一笔（时间更早、带余额）决定本笔余额；无前置链时退化为
      // 「当前余额 + 金额」（基线测试锁定的语义）。
      final newId = 'txn-manual-$now';
      final prev = await (db.select(db.txnTable)
            ..where((t) =>
                t.accountId.equals(accountId) &
                t.deletedAt.isNull() &
                t.balanceAfterMinor.isNotNull() &
                (t.occurredAt.isSmallerThanValue(occurredAt) |
                    (t.occurredAt.equals(occurredAt) &
                        t.id.isSmallerThanValue(newId))))
            ..orderBy([
              (t) =>
                  OrderingTerm(expression: t.occurredAt, mode: OrderingMode.desc),
              (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
            ])
            ..limit(1))
          .getSingleOrNull();
      final later = await (db.select(db.txnTable)
            ..where((t) =>
                t.accountId.equals(accountId) &
                t.deletedAt.isNull() &
                t.balanceAfterMinor.isNotNull() &
                t.occurredAt.isBiggerThanValue(occurredAt)))
          .get();

      // 本笔余额：有前驱 → 前驱 + 金额；无链（无任何带余额流水）→ 账户
      // 当前余额 + 金额（基线语义）；有后继但无前驱 → 无法定位，留空不入链。
      final int? after;
      if (prev != null) {
        after = prev.balanceAfterMinor! + amountMinor;
      } else if (later.isEmpty) {
        after = base + amountMinor;
      } else {
        after = null;
      }

      // 其后各笔平移本笔金额（保持逐笔链一致）。
      if (after != null && amountMinor != 0) {
        for (final t in later) {
          await (db.update(db.txnTable)..where((t2) => t2.id.equals(t.id)))
              .write(TxnTableCompanion(
            balanceAfterMinor: Value(t.balanceAfterMinor! + amountMinor),
            updatedAt: Value(now),
          ));
        }
      }
      final fp = buildFingerprint(
        accountKey: accountId,
        occurredAtMs: occurredAt,
        amountMinor: amountMinor,
        counterparty: counterparty,
        note: note,
      );
      final companion = TxnTableCompanion.insert(
        id: newId,
        accountId: accountId,
        occurredAt: occurredAt,
        amountMinor: amountMinor,
        direction: direction,
        counterparty: Value(counterparty),
        note: Value(note),
        categoryId: Value(categoryId),
        balanceAfterMinor: Value(after),
        source: 'manual',
        fingerprint: fp,
        createdAt: now,
        updatedAt: now,
      );
      await db.txnDao.insertOne(companion);
      // 账户余额 = 带余额的最新一笔（无链时退化为基线值）。
      if (after != null) {
        final latest = await db.txnDao.latestWithBalance(accountId,
            currency: 'CNY');
        await db.accountDao.updateBalance(
            accountId, latest?.balanceAfterMinor ?? after, now);
      }
      final row = await (db.select(db.txnTable)
            ..where((t) => t.id.equals(newId)))
          .getSingle();
      return row;
    });
  }

  /// 详情内编辑备注 / 分类。
  Future<void> updateTxnCategoryAndNote(
    String id, {
    String? note,
    String? categoryId,
    bool clearCategory = false,
    Set<String>? categoryIds,
  }) async {
    await (db.update(db.txnTable)..where((t) => t.id.equals(id))).write(
      TxnTableCompanion(
        note: note == null ? const Value.absent() : Value(note),
        categoryId: clearCategory
            ? const Value(null)
            : (categoryId == null ? const Value.absent() : Value(categoryId)),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  /// 记住商户：写入用户分类规则。
  Future<void> insertCategoryRule({
    required String id,
    required String pattern,
    required String categoryId,
    required int now,
  }) async {
    await db.into(db.categoryRuleTable).insert(
          CategoryRuleTableCompanion.insert(
            id: id,
            matchField: 'counterparty',
            pattern: pattern,
            categoryId: categoryId,
            source: 'user',
            createdAt: now,
          ),
        );
  }

  /// 撤销导入批次（软删该批次流水）。
  Future<int> undoBatch(String batchId) =>
      db.txnDao.softDeleteBatch(batchId, DateTime.now().millisecondsSinceEpoch);

  /// 本地数据概况（设置页）。
  Future<LocalDataStats> localDataStats() async {
    final accounts = await db.accountDao.listAll(includeArchived: true);
    final txns = await db.txnDao.countActive();
    final batches = await db.importDao.recentBatches(limit: 1000);
    return LocalDataStats(
      accounts: accounts.length,
      transactions: txns,
      batches: batches.length,
    );
  }

  /// 清空本地数据（流水 + 批次 + 账户 + 规则），保留系统分类与设置。
  Future<void> clearAllData() async {
    await db.transaction(() async {
      await db.delete(db.txnTable).go();
      await db.delete(db.importErrorTable).go();
      await db.delete(db.importBatchTable).go();
      await db.delete(db.accountTable).go();
      await db.delete(db.categoryRuleTable).go();
    });
  }

}

/// 本地数据量。
class LocalDataStats {
  const LocalDataStats({
    required this.accounts,
    required this.transactions,
    required this.batches,
  });

  final int accounts;
  final int transactions;
  final int batches;
}
