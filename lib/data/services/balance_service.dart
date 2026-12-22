/// 余额与资产派生计算（data-model.md §4.4）。
/// 纯函数，便于单元测试；数据由 DAO 查询后传入。
library;

class AccountSnapshot {
  const AccountSnapshot({
    required this.id,
    required this.type,
    required this.balanceMinor,
    this.currency = 'CNY',
    this.creditLimitMinor,
    this.availableMinor,
    this.isArchived = false,
  });

  final String id;

  /// debit | credit | internet | cash | other
  final String type;
  final int balanceMinor;
  final String currency;
  final int? creditLimitMinor;
  final int? availableMinor;
  final bool isArchived;

  /// 总资产只统计本币账户（BUG-09：外币不折算，避免混币加总）。
  bool get isCny => currency.toUpperCase() == 'CNY';

  bool get isAssetType =>
      type == 'debit' || type == 'internet' || type == 'cash';

  /// 信用卡已用额度 = 额度 - 可用额度（缺失时取 |balance|）。
  int get creditUsedMinor {
    if (type != 'credit') return 0;
    final limit = creditLimitMinor;
    final available = availableMinor;
    if (limit != null && available != null) {
      return (limit - available).clamp(0, limit);
    }
    return balanceMinor.abs();
  }
}

class TxnSnapshot {
  const TxnSnapshot({
    required this.amountMinor,
    required this.direction,
    required this.occurredAtMs,
    this.categoryId,
    this.currency = 'CNY',
    this.deleted = false,
  });

  final int amountMinor;
  final String direction;
  final int occurredAtMs;
  final String? categoryId;

  /// 币种。统计合计只纳入 CNY（BUG-09：外币不做汇率折算）。
  final String currency;
  final bool deleted;

  bool get isCny => currency.toUpperCase() == 'CNY';

  bool get countsInCashFlow =>
      isCny && !deleted && direction != 'transfer';
}

class AssetSummary {
  const AssetSummary({
    required this.totalAssetsMinor,
    required this.totalLiabilitiesMinor,
    this.creditUsedMinor = 0,
  });

  final int totalAssetsMinor;
  final int totalLiabilitiesMinor;
  final int creditUsedMinor;

  int get netWorthMinor => totalAssetsMinor - totalLiabilitiesMinor;
}

class MonthlySummary {
  const MonthlySummary({
    required this.incomeMinor,
    required this.expenseMinor,
    this.lastMonthExpenseMinor,
  });

  final int incomeMinor;
  final int expenseMinor;
  final int? lastMonthExpenseMinor;

  int get netMinor => incomeMinor - expenseMinor;

  /// 环比：(本月支出 - 上月支出) / 上月支出；上月为 0 时返回 null。
  double? get expenseMoM {
    final last = lastMonthExpenseMinor;
    if (last == null || last == 0) return null;
    return (expenseMinor - last) / last;
  }
}

class CategoryShare {
  const CategoryShare({
    required this.categoryId,
    required this.expenseMinor,
    required this.share,
  });

  final String categoryId;
  final int expenseMinor;
  final double share;
}

class BalanceCalculator {
  /// 总资产 = Σ max(0, balance)，仅 debit/internet/cash（data-model.md §4.4）。
  static AssetSummary assets(List<AccountSnapshot> accounts) {
    var totalAssets = 0;
    var liabilities = 0;
    var creditUsed = 0;

    for (final a in accounts) {
      if (a.isArchived) continue;
      if (!a.isCny) continue;
      if (a.isAssetType) {
        if (a.balanceMinor > 0) totalAssets += a.balanceMinor;
      } else {
        // 负债：负余额取绝对值
        if (a.balanceMinor < 0) liabilities += -a.balanceMinor;
      }
      if (a.type == 'credit') {
        creditUsed += a.creditUsedMinor;
      }
    }
    return AssetSummary(
      totalAssetsMinor: totalAssets,
      totalLiabilitiesMinor: liabilities + creditUsed,
      creditUsedMinor: creditUsed,
    );
  }

  /// 某月收支：转账不计入；收入取正、支出取负的绝对值。
  static MonthlySummary monthly(
    List<TxnSnapshot> txns, {
    required int monthStartMs,
    required int monthEndMs,
    int? lastMonthStartMs,
    int? lastMonthEndMs,
  }) {
    var income = 0;
    var expense = 0;
    var lastExpense = 0;

    for (final t in txns) {
      if (!t.countsInCashFlow) continue;
      if (t.occurredAtMs >= monthStartMs && t.occurredAtMs < monthEndMs) {
        if (t.amountMinor > 0) {
          income += t.amountMinor;
        } else if (t.amountMinor < 0) {
          expense += -t.amountMinor;
        }
      } else if (lastMonthStartMs != null &&
          lastMonthEndMs != null &&
          t.occurredAtMs >= lastMonthStartMs &&
          t.occurredAtMs < lastMonthEndMs) {
        if (t.amountMinor < 0) lastExpense += -t.amountMinor;
      }
    }

    // 未提供上月区间时无法判断环比；区间存在时即使没有支出也记为 0，
    // 环比由 expenseMoM 对 0 返回 null。
    final hasLastRange = lastMonthStartMs != null && lastMonthEndMs != null;
    return MonthlySummary(
      incomeMinor: income,
      expenseMinor: expense,
      lastMonthExpenseMinor: hasLastRange ? lastExpense : null,
    );
  }

  /// 分类占比：分类支出 / 总支出，按金额降序。
  static List<CategoryShare> categoryShares(List<TxnSnapshot> txns) {
    final byCategory = <String, int>{};
    var total = 0;
    for (final t in txns) {
      if (!t.countsInCashFlow) continue;
      if (t.amountMinor >= 0) continue;
      final key = t.categoryId ?? 'other_expense';
      byCategory[key] = (byCategory[key] ?? 0) + (-t.amountMinor);
      total += -t.amountMinor;
    }
    final result = byCategory.entries
        .map(
          (e) => CategoryShare(
            categoryId: e.key,
            expenseMinor: e.value,
            share: total == 0 ? 0 : e.value / total,
          ),
        )
        .toList()
      ..sort((a, b) => b.expenseMinor.compareTo(a.expenseMinor));
    return result;
  }

  /// 账户余额回填：取该账户时间最大的一条 balance_after（data-model.md §4.4）。
  /// 返回 null 表示该账户没有余额信息，应保留手工维护值。
  static int? balanceFromLatest({
    required List<TxnSnapshotWithBalance> txns,
  }) {
    TxnSnapshotWithBalance? latest;
    for (final t in txns) {
      if (t.deletedAt != null) continue;
      if (!t.isCny) continue;
      if (t.balanceAfterMinor == null) continue;
      if (latest == null || t.occurredAtMs > latest.occurredAtMs) {
        latest = t;
      }
    }
    return latest?.balanceAfterMinor;
  }
}

class TxnSnapshotWithBalance {
  const TxnSnapshotWithBalance({
    required this.occurredAtMs,
    required this.balanceAfterMinor,
    this.currency = 'CNY',
    this.deletedAt,
  });

  final int occurredAtMs;
  final int? balanceAfterMinor;
  final String currency;
  final int? deletedAt;

  bool get isCny => currency.toUpperCase() == 'CNY';
}
