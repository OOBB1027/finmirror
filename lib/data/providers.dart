import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/periods.dart';
import 'db/app_database.dart';
import 'import/import_service.dart';
import 'repository.dart';
import 'services/balance_service.dart';

/// 数据库单例（应用生命周期内复用）。
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// 导入引擎。
final importServiceProvider = Provider<ImportService>((ref) {
  return ImportService(ref.watch(databaseProvider));
});

/// 页面只读查询入口。
final repositoryProvider = Provider<FmRepository>((ref) {
  return FmRepository(ref.watch(databaseProvider));
});

/// 账户列表（含归档可选）。
final accountsProvider = FutureProvider<List<Account>>((ref) {
  return ref.watch(repositoryProvider).accounts();
});

final archivedAccountsProvider = FutureProvider<List<Account>>((ref) {
  return ref.watch(repositoryProvider).accounts(includeArchived: true);
});

/// 单个账户。
final accountProvider = FutureProvider.family<Account?, String>((ref, id) {
  return ref.watch(repositoryProvider).accountById(id);
});

final categoriesProvider = FutureProvider<List<Category>>((ref) {
  return ref.watch(repositoryProvider).categories();
});

final categoryMapProvider = FutureProvider<Map<String, Category>>((ref) {
  return ref.watch(repositoryProvider).categoryMap();
});

/// 资产/负债派生。
final assetSummaryProvider = FutureProvider<AssetSummary>((ref) {
  return ref.watch(repositoryProvider).assetSummary();
});

/// 流水（按筛选条件）。
final transactionsProvider =
    FutureProvider.family<List<Txn>, TxnFilter>((ref, filter) {
  return ref.watch(repositoryProvider).transactions(filter);
});

/// 某月汇总（含环比）。
final monthlySummaryProvider =
    FutureProvider.family<MonthlySummary, MonthRange>((ref, month) {
  return ref.watch(repositoryProvider).monthlySummary(month);
});

/// 近 6 个月趋势。
final monthTrendProvider =
    FutureProvider.family<List<MonthStat>, MonthRange>((ref, month) {
  return ref.watch(repositoryProvider).monthTrend(month);
});

/// 近 n 个月趋势（统计页 6/12 切换）。
final monthTrendNProvider =
    FutureProvider.family<List<MonthStat>, (MonthRange, int)>((ref, args) {
  return ref.watch(repositoryProvider).monthTrend(args.$1, months: args.$2);
});

/// 某月分类占比。
final categoryStatsProvider =
    FutureProvider.family<List<CategoryStat>, MonthRange>((ref, month) {
  return ref.watch(repositoryProvider).categoryStats(month);
});

/// 昨日投资收益（首页「昨日收益」）。
final yesterdayProfitProvider = FutureProvider<int>((ref) {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day - 1);
  final end = DateTime(now.year, now.month, now.day);
  return ref
      .watch(repositoryProvider)
      .categoryTotalsInRange(
        'investment',
        fromMs: start.millisecondsSinceEpoch,
        toMs: end.millisecondsSinceEpoch,
      )
      .then((record) => record.$1);
});

/// 本月理财收支（首页理财楼层）。
final investmentMonthProvider =
    FutureProvider.family<(int, int), MonthRange>((ref, month) {
  return ref.watch(repositoryProvider).categoryTotalsInRange(
        'investment',
        fromMs: month.startMs,
        toMs: month.endMs,
      );
});

/// 未分类流水笔数（首页待办）。
final uncategorizedCountProvider = FutureProvider<int>((ref) {
  return ref.watch(repositoryProvider).uncategorizedCount();
});

/// 导入批次历史。
final importBatchesProvider = FutureProvider<List<ImportBatch>>((ref) {
  return ref.watch(repositoryProvider).importBatches();
});

/// 本地设置（键值）。
final settingsProvider = FutureProvider<Map<String, String>>((ref) {
  return ref.watch(repositoryProvider).settings();
});

/// 本地数据量（设置页）。
final localDataStatsProvider = FutureProvider<LocalDataStats>((ref) {
  return ref.watch(repositoryProvider).localDataStats();
});

/// 导入/数据变更后统一刷新入口。
void invalidateData(WidgetRef ref) {
  ref.invalidate(accountsProvider);
  ref.invalidate(archivedAccountsProvider);
  ref.invalidate(assetSummaryProvider);
  ref.invalidate(uncategorizedCountProvider);
  ref.invalidate(importBatchesProvider);
  ref.invalidate(transactionsProvider);
  ref.invalidate(monthlySummaryProvider);
  ref.invalidate(monthTrendProvider);
  ref.invalidate(monthTrendNProvider);
  ref.invalidate(categoryStatsProvider);
  ref.invalidate(localDataStatsProvider);
  ref.invalidate(settingsProvider);
}
