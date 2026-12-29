// 内置演示数据（参考 App mockData.ts 的 80 笔流水）种子测试。
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/repository.dart';
import 'package:finmirror/data/seed/demo_seed.dart';

void main() {
  group('内置演示数据种子', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory(), seedDemo: true);
    });

    tearDown(() => db.close());

    test('空库首次打开写入 80 笔流水 + 1 个账户，合计与参考数据一致', () async {
      final accounts = await db.accountDao.listAll();
      expect(accounts.length, 1);
      final acct = accounts.single;
      expect(acct.id, demoAccountId);
      expect(acct.name, '平安储蓄卡');
      expect(acct.type, 'debit');
      expect(acct.currency, 'CNY');
      expect(acct.balanceMinor, 78635);
      expect(demoAccountBalanceMinor, 78635);

      final txns = await db.txnDao.allActive();
      expect(txns.length, 80);
      expect(demoTransactions.length, 80);

      // 合计：收入 134,552.12；支出 235,161.12；净额 -100,609.00
      var income = 0;
      var expense = 0;
      for (final t in txns) {
        if (t.amountMinor > 0) {
          income += t.amountMinor;
        } else {
          expense += -t.amountMinor;
        }
      }
      expect(income, 13455212);
      expect(expense, 23516112);
      expect(income - expense, -10060900);

      // 参考数据没有逐笔余额字段：演示流水不写 balanceAfterMinor（账本不显示「余额」）
      for (final t in txns) {
        expect(t.balanceAfterMinor, isNull, reason: t.id);
      }
      // 时间范围 2026-01-01 ~ 2026-08-15
      txns.sort((a, b) {
        final c = a.occurredAt.compareTo(b.occurredAt);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
      expect(txns.first.id, 'demo-t0108');
      expect(txns.last.id, 'demo-t0807');

      // 指纹唯一且与 buildFingerprint 同口径；分类全部落到系统分类
      final fps = txns.map((t) => t.fingerprint).toSet();
      expect(fps.length, 80);
      final catIds = (await db.categoryDao.listAll()).map((c) => c.id).toSet();
      for (final t in txns) {
        expect(catIds.contains(t.categoryId), isTrue, reason: t.id);
        expect(t.counterparty, isNotNull);
        expect(t.note, isNotNull);
        expect(t.deletedAt, isNull);
      }

      // 方向：收入 9 笔 income（8 笔工资 + 1 笔报销）；转账类 24 笔 transfer；其余 47 笔 expense
      final byDir = <String, int>{};
      for (final t in txns) {
        byDir[t.direction] = (byDir[t.direction] ?? 0) + 1;
      }
      expect(byDir['income'], 9);
      expect(byDir['transfer'], 24);
      expect(byDir['expense'], 47);

      // 种子标记已写入
      expect(await db.settingsDao.get(demoSeedSettingKey), demoSeedVersion);
    });

    test('重复调用不重复写入（幂等）', () async {
      await seedDemoDataIfNeeded(db);
      await seedDemoDataIfNeeded(db);
      expect((await db.txnDao.allActive()).length, 80);
      expect((await db.accountDao.listAll()).length, 1);
    });

    test('仓储层可见：默认筛选取到 80 笔，账本收入/支出与参考数据一致', () async {
      final repo = FmRepository(db);
      final rows = await repo.transactions(const TxnFilter(limit: 300));
      expect(rows.length, 80);
      // 最新一笔是 2026-08-15 午餐外卖 -52.00
      expect(rows.first.counterparty, '午餐外卖');
      expect(rows.first.amountMinor, -5200);
      final summary = await repo.assetSummary();
      expect(summary.totalAssetsMinor, 78635);
    });
  });

  test('已有数据的库不被演示种子覆盖', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    const now = 1780000000000;
    await db.accountDao.upsert(
      AccountTableCompanion.insert(
        id: 'acct-user',
        name: '用户卡',
        type: 'debit',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await seedDemoDataIfNeeded(db);
    final accounts = await db.accountDao.listAll(includeArchived: true);
    expect(accounts.length, 1);
    expect(accounts.single.id, 'acct-user');
    expect((await db.txnDao.allActive()).length, 0);
    expect(await db.settingsDao.get(demoSeedSettingKey), demoSeedVersion);
  });

  test('默认测试库（forTesting）不写演示数据', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    expect((await db.accountDao.listAll()).length, 0);
    expect((await db.txnDao.allActive()).length, 0);
  });
}
