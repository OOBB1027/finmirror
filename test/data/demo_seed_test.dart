// 内置演示数据 v2（李赛给的平安银行真实流水 + 居家消费）种子测试。
// 2026-12-31：换掉 v1 的 80 笔参考 App mockData。
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/repository.dart';
import 'package:finmirror/data/seed/demo_seed.dart';

int _sum(Iterable<Txn> ts) => ts.fold(0, (a, t) => a + t.amountMinor);

void main() {
  group('内置演示数据种子 v2', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory(), seedDemo: true);
    });

    tearDown(() => db.close());

    test('空库首次打开：余额 5,566.29，工资 21 + 转账 15 + 真实消费 11 + 居家消费', () async {
      final accounts = await db.accountDao.listAll();
      expect(accounts.length, 1);
      final acct = accounts.single;
      expect(acct.id, demoAccountId);
      expect(acct.name, '平安储蓄卡');
      expect(acct.type, 'debit');
      expect(acct.currency, 'CNY');
      // 16,566.29 − 11,000（12-11 17:56 两笔转出）= 5,566.29
      expect(acct.balanceMinor, 556629);
      expect(demoAccountBalanceMinor, 556629);

      final txns = await db.txnDao.allActive();
      expect(txns.length, demoTransactions.length);
      expect(txns.length, lessThan(300), reason: '账本一次取 300 条，种子总量要小于它');
      expect(txns.every((t) => t.id.startsWith('demo-')), isTrue);

      // ── 工资 21 笔：分类 salary、方向 income、合计 406,737.53 ──
      final salary = txns.where((t) => t.categoryId == 'salary').toList();
      expect(salary.length, 21);
      expect(salary.every((t) => t.direction == 'income'), isTrue);
      expect(_sum(salary), 40673753);
      expect(salary.every((t) => t.counterparty == '智新控制系统有限公司'), isTrue);
      expect(salary.every((t) => t.counterpartyAcct == '1500 **** **** 4307'), isTrue);
      expect(salary.every((t) => t.counterpartyBank == '平安银行'), isTrue);
      // 2026 年 276,111.50；2025 年 130,626.03
      final salary2026 = salary.where((t) {
        final y = DateTime.fromMillisecondsSinceEpoch(t.occurredAt).year;
        return y == 2026;
      }).toList();
      expect(_sum(salary2026), 27611150);
      expect(_sum(salary) - _sum(salary2026), 13062603);

      // ── 转账 15 笔：张园园 14 + 李赛 1，合计 176,614.00 ──
      final transfers = txns.where((t) => t.direction == 'transfer').toList();
      expect(transfers.length, 15);
      expect(_sum(transfers), -17661400);
      final zhang = transfers.where((t) => t.counterparty == '张园园').toList();
      final li = transfers.where((t) => t.counterparty == '李赛').toList();
      expect(zhang.length, 14);
      expect(li.length, 1);
      expect(_sum(zhang), -17561400);
      expect(_sum(li), -100000);
      expect(zhang.every((t) => t.counterpartyBank == '交通银行'), isTrue);
      expect(zhang.every((t) => t.counterpartyAcct == '6222620610030430920'), isTrue);
      expect(li.single.counterpartyBank, '中国建设银行');
      expect(li.single.counterpartyAcct, isNotEmpty);
      expect(transfers.every((t) => t.categoryId == demoCatTransfer), isTrue);

      // ── 真实消费 11 笔（含 1 笔退款 +12.46）──
      final refunds = txns.where((t) => t.direction == 'refund').toList();
      expect(refunds.length, 1);
      expect(_sum(refunds), 1246);
      expect(refunds.single.categoryId, demoCatRefund);
      expect(refunds.single.counterparty, startsWith('退款-'));
      final realSeed = demoRealConsumptionTransactions;
      expect(realSeed.length, 11);
      final realSeedIds = realSeed.map((s) => demoOccurredAtMs(s.time)).toSet();
      final realExpense = txns.where(
        (t) => t.direction == 'expense' && realSeedIds.contains(t.occurredAt),
      );
      expect(_sum(realExpense), -81639);

      // ── 不再有 v1 的场景：无娱乐分类、无电影/游戏字样 ──
      for (final t in txns) {
        expect(t.categoryId, isNot('entertainment'), reason: t.counterparty);
        expect(t.direction, isNot('expense_only'));
        final cp = t.counterparty ?? '';
        expect(cp.contains('电影'), isFalse, reason: cp);
        expect(cp.contains('游戏'), isFalse, reason: cp);
        expect(cp.contains('聚餐'), isFalse, reason: cp);
        expect(cp.contains('转给家人'), isFalse, reason: cp);
      }
      // 编造的居家消费只落在这 10 个日常分类里
      const householdCats = {
        demoCatFood,
        demoCatOnline,
        demoCatParenting,
        demoCatMarket,
        demoCatHealth,
        demoCatDaily,
        demoCatCulture,
        demoCatTravel,
        demoCatTopup,
        demoCatFashion,
      };
      final household = txns.where(
        (t) =>
            t.direction == 'expense' &&
            !realSeedIds.contains(t.occurredAt),
      ).toList();
      expect(household.length, greaterThan(100));
      expect(
        household.every((t) => householdCats.contains(t.categoryId)),
        isTrue,
      );
      expect(household.every((t) => t.amountMinor < 0), isTrue);
      // 2026-12-11 发工资后不再消费：居家消费最晚 2026-12-10
      final dec10End = DateTime(2026, 12, 11).millisecondsSinceEpoch;
      expect(household.every((t) => t.occurredAt < dec10End), isTrue);

      // ── 余额字段：演示数据一律不写逐笔余额（李赛：都不显示余额）──
      for (final t in txns) {
        expect(t.balanceAfterMinor, isNull, reason: t.id);
        expect(t.note, isNull, reason: t.id);
        expect(t.deletedAt, isNull);
      }

      // ── 详情页字段齐全：对方户名/账户/银行/流水号都有（编的也是 0-9 定长）──
      for (final t in txns) {
        expect((t.counterparty ?? '').trim(), isNotEmpty, reason: t.id);
        expect((t.counterpartyBank ?? '').trim(), isNotEmpty, reason: t.id);
        expect((t.counterpartyAcct ?? '').trim(), isNotEmpty, reason: t.id);
        final serial = t.serialNo ?? '';
        expect(
          RegExp(r'^\d{22}$|^\d{31}$').hasMatch(serial),
          isTrue,
          reason: '${t.id} serial=$serial',
        );
        if (t.direction == 'transfer') {
          expect(
            RegExp(r'^\d{21}$').hasMatch(t.unionpayNo ?? ''),
            isTrue,
            reason: '${t.id} upi=${t.unionpayNo}',
          );
        } else {
          expect(t.unionpayNo, isNull, reason: t.id);
        }
      }

      // 截图真值原样保留
      final salaryNov = txns.singleWhere(
        (t) => t.occurredAt == demoOccurredAtMs('2026-11-12 20:34:20'),
      );
      expect(salaryNov.amountMinor, 1605050);
      expect(salaryNov.serialNo, '8720802611126608776434');
      final transferNov = txns.singleWhere(
        (t) => t.occurredAt == demoOccurredAtMs('2026-11-13 21:47'),
      );
      expect(transferNov.amountMinor, -1100000);
      expect(transferNov.serialNo, '2611131160000000473458938080526');
      expect(transferNov.unionpayNo, '601847515026882943766');
      expect(transferNov.counterpartyAcct, '6222620610030430920');

      // 时间范围：最早落在 2025-06（首笔工资 2025-06-12 17:50）；最新 2026-12-11 17:56 转出 1,000
      txns.sort((a, b) {
        final c = a.occurredAt.compareTo(b.occurredAt);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
      expect(txns.first.occurredAt,
          greaterThanOrEqualTo(demoOccurredAtMs('2025-06-01 00:00')));
      final salaryTimes = salary.map((t) => t.occurredAt).toList()..sort();
      expect(salaryTimes.first, demoOccurredAtMs('2025-06-12 17:50'));
      expect(txns.last.occurredAt, demoOccurredAtMs('2026-12-11 17:56:41'));
      expect(txns.last.amountMinor, -100000);
      expect(txns.last.counterparty, '张园园');

      // 指纹唯一
      expect(txns.map((t) => t.fingerprint).toSet().length, txns.length);

      // 分类：13 个系统分类 + 12 个演示分类；流水引用的分类都存在
      final cats = await db.categoryDao.listAll();
      final catById = {for (final c in cats) c.id: c};
      expect(cats.where((c) => c.isSystem == 1).length, 13);
      expect(cats.where((c) => c.isSystem == 0).length, demoCategories.length);
      for (final t in txns) {
        expect(catById.containsKey(t.categoryId), isTrue, reason: t.id);
      }
      for (final dc in demoCategories) {
        expect(catById[dc.id]?.name, dc.name);
      }

      // 种子标记已写入
      expect(await db.settingsDao.get(demoSeedSettingKey), demoSeedVersion);
      expect(demoSeedVersion, '2');
    });

    test('重复调用不重复写入（幂等）', () async {
      final before = (await db.txnDao.allActive()).length;
      await seedDemoDataIfNeeded(db);
      await seedDemoDataIfNeeded(db);
      expect((await db.txnDao.allActive()).length, before);
      expect((await db.accountDao.listAll()).length, 1);
    });

    test('仓储层可见：默认筛选取到全部演示流水，总资产 = 5,566.29', () async {
      final repo = FmRepository(db);
      final rows = await repo.transactions(const TxnFilter(limit: 300));
      expect(rows.length, demoTransactions.length);
      // 最新一笔：2026-12-11 17:56:41 转给张园园 1,000
      expect(rows.first.counterparty, '张园园');
      expect(rows.first.amountMinor, -100000);
      final summary = await repo.assetSummary();
      expect(summary.totalAssetsMinor, 556629);
    });
  });

  test('v1 演示库（只含 demo- 流水 + 演示账户）升级时换成 v2 数据', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    const now = 1780000000000;
    await db.accountDao.upsert(
      AccountTableCompanion.insert(
        id: demoAccountId,
        name: '平安储蓄卡',
        type: 'debit',
        balanceMinor: const Value(78635),
        createdAt: now,
        updatedAt: now,
      ),
    );
    for (var i = 0; i < 3; i++) {
      await db.txnDao.insertOne(
        TxnTableCompanion.insert(
          id: 'demo-t080$i',
          accountId: demoAccountId,
          occurredAt: now - i * 60000,
          amountMinor: -5200 - i,
          direction: 'expense',
          counterparty: const Value('午餐外卖'),
          note: const Value('餐饮'),
          source: 'import',
          fingerprint: 'fp-v1-$i',
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    await db.settingsDao.set(demoSeedSettingKey, '1', now);

    await seedDemoDataIfNeeded(db);

    final txns = await db.txnDao.allActive();
    expect(txns.length, demoTransactions.length);
    expect(txns.any((t) => t.id.startsWith('demo-t')), isFalse,
        reason: '旧 80 笔的 demo-tXXXX 编号应全部清掉');
    expect(txns.any((t) => t.counterparty == '午餐外卖'), isFalse);
    final acct = (await db.accountDao.listAll()).single;
    expect(acct.balanceMinor, 556629);
    expect(await db.settingsDao.get(demoSeedSettingKey), '2');
  });

  test('有用户自己流水的库：v1 演示行也不动，只记标记', () async {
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
    await db.txnDao.insertOne(
      TxnTableCompanion.insert(
        id: 'user-1',
        accountId: 'acct-user',
        occurredAt: now,
        amountMinor: -1000,
        direction: 'expense',
        source: 'manual',
        fingerprint: 'fp-user-1',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await seedDemoDataIfNeeded(db);
    final accounts = await db.accountDao.listAll(includeArchived: true);
    expect(accounts.length, 1);
    expect(accounts.single.id, 'acct-user');
    final txns = await db.txnDao.allActive();
    expect(txns.length, 1);
    expect(txns.single.id, 'user-1');
    expect(await db.settingsDao.get(demoSeedSettingKey), demoSeedVersion);
  });

  test('演示账户 + 一条用户流水混在一起 → 不重置', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    const now = 1780000000000;
    await db.accountDao.upsert(
      AccountTableCompanion.insert(
        id: demoAccountId,
        name: '平安储蓄卡',
        type: 'debit',
        balanceMinor: const Value(12345),
        createdAt: now,
        updatedAt: now,
      ),
    );
    for (final id in ['demo-t0001', 'user-mine']) {
      await db.txnDao.insertOne(
        TxnTableCompanion.insert(
          id: id,
          accountId: demoAccountId,
          occurredAt: now,
          amountMinor: -1000,
          direction: 'expense',
          source: 'import',
          fingerprint: 'fp-$id',
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    await seedDemoDataIfNeeded(db);
    final txns = await db.txnDao.allActive();
    expect(txns.map((t) => t.id).toSet(), {'demo-t0001', 'user-mine'});
    expect((await db.accountDao.listAll()).single.balanceMinor, 12345);
    expect(await db.settingsDao.get(demoSeedSettingKey), demoSeedVersion);
  });

  test('默认测试库（forTesting）不写演示数据', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    expect((await db.accountDao.listAll()).length, 0);
    expect((await db.txnDao.allActive()).length, 0);
    expect((await db.categoryDao.listAll()).length, 13);
  });
}
