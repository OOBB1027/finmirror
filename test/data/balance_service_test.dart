import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/services/balance_service.dart';

void main() {
  group('总资产 / 总负债（data-model.md §4.4）', () {
    test('资产类账户只计正余额，负债含负余额与信用卡已用额度', () {
      final summary = BalanceCalculator.assets(const [
        AccountSnapshot(id: 'a1', type: 'debit', balanceMinor: 100000),
        AccountSnapshot(id: 'a2', type: 'internet', balanceMinor: -5000),
        AccountSnapshot(id: 'a3', type: 'cash', balanceMinor: 2000),
        AccountSnapshot(
          id: 'c1',
          type: 'credit',
          balanceMinor: 0,
          creditLimitMinor: 500000,
          availableMinor: 450000,
        ),
      ]);
      expect(summary.totalAssetsMinor, 102000);
      expect(summary.creditUsedMinor, 50000);
      expect(summary.totalLiabilitiesMinor, 50000);
      expect(summary.netWorthMinor, 52000);
    });

    test('归档账户不参与统计', () {
      final summary = BalanceCalculator.assets(const [
        AccountSnapshot(id: 'a1', type: 'debit', balanceMinor: 1000),
        AccountSnapshot(
          id: 'a2',
          type: 'debit',
          balanceMinor: 5000,
          isArchived: true,
        ),
      ]);
      expect(summary.totalAssetsMinor, 1000);
    });

    test('信用卡已用额度缺失时取余额绝对值', () {
      const snap = AccountSnapshot(
        id: 'c1',
        type: 'credit',
        balanceMinor: -30000,
      );
      expect(snap.creditUsedMinor, 30000);
    });

    test('可用额度不为负下限', () {
      final summary = BalanceCalculator.assets(const [
        AccountSnapshot(
          id: 'c1',
          type: 'credit',
          balanceMinor: 0,
          creditLimitMinor: 100000,
          availableMinor: 100000,
        ),
      ]);
      expect(summary.creditUsedMinor, 0);
    });
  });

  group('月度收支', () {
    final novStart = DateTime(2026, 11, 1).toUtc().millisecondsSinceEpoch;
    final decStart = DateTime(2026, 12, 1).toUtc().millisecondsSinceEpoch;
    final octStart = DateTime(2026, 10, 1).toUtc().millisecondsSinceEpoch;

    TxnSnapshot t(int amount, int ms, {String dir = 'expense', bool del = false}) =>
        TxnSnapshot(
          amountMinor: amount,
          direction: dir,
          occurredAtMs: ms,
          deleted: del,
        );

    test('收入/支出求和，转账与已删除不计', () {
      final s = BalanceCalculator.monthly(
        [
          t(1200000, novStart + 86400000, dir: 'income'),
          t(-3560, novStart + 172800000),
          t(-500000, novStart + 259200000, dir: 'transfer'),
          t(-1200, novStart + 345600000, del: true),
        ],
        monthStartMs: novStart,
        monthEndMs: decStart,
        lastMonthStartMs: octStart,
        lastMonthEndMs: novStart,
      );
      expect(s.incomeMinor, 1200000);
      expect(s.expenseMinor, 3560);
      expect(s.netMinor, 1196440);
      expect(s.lastMonthExpenseMinor, 0);
      expect(s.expenseMoM, isNull);
    });

    test('环比计算', () {
      final s = BalanceCalculator.monthly(
        [t(-12000, octStart + 1000), t(-10000, novStart + 1000)],
        monthStartMs: novStart,
        monthEndMs: decStart,
        lastMonthStartMs: octStart,
        lastMonthEndMs: novStart,
      );
      expect(s.expenseMinor, 10000);
      expect(s.lastMonthExpenseMinor, 12000);
      expect(s.expenseMoM, closeTo(-1 / 6, 1e-9));
    });
  });

  group('分类占比', () {
    test('仅统计支出，按金额降序且占比之和为 1', () {
      final shares = BalanceCalculator.categoryShares(const [
        TxnSnapshot(
          amountMinor: -1000,
          direction: 'expense',
          occurredAtMs: 1,
          categoryId: 'food',
        ),
        TxnSnapshot(
          amountMinor: -3000,
          direction: 'expense',
          occurredAtMs: 2,
          categoryId: 'shopping',
        ),
        TxnSnapshot(
          amountMinor: -2000,
          direction: 'expense',
          occurredAtMs: 3,
        ),
        TxnSnapshot(
          amountMinor: 5000,
          direction: 'income',
          occurredAtMs: 4,
          categoryId: 'salary',
        ),
        TxnSnapshot(
          amountMinor: -700,
          direction: 'transfer',
          occurredAtMs: 5,
          categoryId: 'transfer',
        ),
      ]);
      expect(shares.map((e) => e.categoryId), ['shopping', 'other_expense', 'food']);
      expect(shares.first.share, closeTo(0.5, 1e-9));
      expect(
        shares.fold<double>(0, (sum, e) => sum + e.share),
        closeTo(1.0, 1e-9),
      );
    });
  });

  group('余额回填', () {
    test('取未删除且带余额的最新一条', () {
      final balance = BalanceCalculator.balanceFromLatest(
        txns: const [
          TxnSnapshotWithBalance(occurredAtMs: 100, balanceAfterMinor: 5000),
          TxnSnapshotWithBalance(occurredAtMs: 200, balanceAfterMinor: 4000),
          TxnSnapshotWithBalance(occurredAtMs: 300, balanceAfterMinor: 9000, deletedAt: 1),
          TxnSnapshotWithBalance(occurredAtMs: 400, balanceAfterMinor: null),
        ],
      );
      expect(balance, 4000);
    });

    test('无余额信息返回 null', () {
      expect(
        BalanceCalculator.balanceFromLatest(
          txns: const [
            TxnSnapshotWithBalance(occurredAtMs: 1, balanceAfterMinor: null),
          ],
        ),
        isNull,
      );
    });
  });
}
