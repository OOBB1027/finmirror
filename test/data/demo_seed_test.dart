// 内置演示数据 v7（2027-01-02）：按李赛给的平安银行近一年支出明细整进。
// - 工资 25 笔：24 笔月薪每月 12 号按 CSV + 1 笔 2026-11-13 17:06:25 截图补充
//   2,400.00；报销 4 笔按 CSV；
// - 转账 50 笔只转给张园园（2026 按 CSV 14 笔、2025 按 CSV 12 笔、2024/2023 各补 12 笔）；
// - 2026 年真实支出 476 笔（银行明细 506 行去掉 14 笔张园园 + 10 笔截图消费
//   + 6 笔李赛自转〔v6 李赛定删：建行 4 + 招行 2〕），其中 6 笔还款 direction=repay；
//   居家消费（编）只留 2025-06~2025-12 共 48 笔；
// - 余额 283.54；演示库预置编辑口令用 EditPinService 校验。
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/repository.dart';
import 'package:finmirror/data/seed/demo_seed.dart';
import 'package:finmirror/features/edit/edit_pin_service.dart';

int _sum(Iterable<Txn> ts) => ts.fold(0, (a, t) => a + t.amountMinor);

int _year(Txn t) => DateTime.fromMillisecondsSinceEpoch(t.occurredAt).year;

int _day(Txn t) => DateTime.fromMillisecondsSinceEpoch(t.occurredAt).day;

void main() {
  group('内置演示数据种子 v7', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory(), seedDemo: true);
    });

    tearDown(() => db.close());

    test('空库首次打开：余额 283.54，工资 25 + 报销 4 + 转账 50 + 真实消费 11 + 2026 银行支出 476 + 2025 居家 48',
        () async {
      final accounts = await db.accountDao.listAll();
      expect(accounts.length, 1);
      final acct = accounts.single;
      expect(acct.id, demoAccountId);
      expect(acct.name, '平安储蓄卡');
      expect(acct.type, 'debit');
      expect(acct.currency, 'CNY');
      // 李赛 2027-01-01：我的资产金额改为 283.54。
      expect(acct.balanceMinor, 28354);
      expect(demoAccountBalanceMinor, 28354);

      final txns = await db.txnDao.allActive();
      expect(txns.length, 614);
      expect(txns.length, demoTransactions.length);
      expect(txns.length, lessThan(100000), reason: '账本一次取 10 万条，种子总量要小于它');
      expect(txns.every((t) => t.id.startsWith('demo-')), isTrue);

      // ── 工资 25 笔（2025-01 ~ 2026-12）：24 笔月薪每月 12 号按 CSV
      //    （合计 403,930.00）+ 1 笔截图补充 2026-11-13 17:06:25 +2,400.00，
      //    合计 406,330.00 ──
      final salary = txns.where((t) => t.categoryId == 'salary').toList();
      expect(salary.length, 25);
      expect(salary.every((t) => t.direction == 'income'), isTrue);
      expect(_sum(salary), 40633000);
      expect(salary.every((t) => t.counterparty == '智新控制系统有限公司'), isTrue);
      expect(salary.every((t) => t.counterpartyAcct == '1500 **** **** 4307'), isTrue);
      expect(salary.every((t) => t.counterpartyBank == '平安银行'), isTrue);
      // 2027-01-02 李赛截图「补充一笔」：2026-11-13 17:06:25 +2,400.00 工资。
      final salaryExtra = salary.singleWhere(
        (t) => t.occurredAt == demoOccurredAtMs('2026-11-13 17:06:25'),
      );
      expect(salaryExtra.amountMinor, 240000);
      expect(salaryExtra.serialNo, '8720802611136616312734');
      // 其余 24 笔月薪每月 12 号到账
      final monthlySalary = salary.where((t) => t.id != salaryExtra.id).toList();
      expect(monthlySalary.every((t) => _day(t) == 12), isTrue,
          reason: '月薪每月 12 号到账');
      // 每年每月各一笔（2026-11 有月薪 + 截图补充两笔，月份仍是 24 个）
      final salaryMonths = salary
          .map((t) {
            final d = DateTime.fromMillisecondsSinceEpoch(t.occurredAt);
            return '${d.year}-${d.month}';
          })
          .toSet();
      expect(salaryMonths.length, 24);
      expect(_sum(salary.where((t) => _year(t) == 2025)), 20169000);
      expect(_sum(salary.where((t) => _year(t) == 2026)), 20464000);
      // 时间：CSV 没时间 → 统一 20:00（11-12 20:34:20、11-13 17:06:25 保留截图真时间）。
      final nonRealSalary = salary.where(
        (t) => t.occurredAt != demoOccurredAtMs('2026-11-12 20:34:20') &&
            t.occurredAt != demoOccurredAtMs('2026-11-13 17:06:25'),
      );
      expect(
        nonRealSalary.every((t) {
          final d = DateTime.fromMillisecondsSinceEpoch(t.occurredAt);
          return d.hour == 20 && d.minute == 0 && d.second == 0;
        }),
        isTrue,
      );

      // ── 报销 4 笔（CSV 收入行）：分类「报销」、方向 income、合计 13,285.49 ──
      final reimburse =
          txns.where((t) => t.categoryId == demoCatReimburse).toList();
      expect(reimburse.length, 4);
      expect(reimburse.every((t) => t.direction == 'income'), isTrue);
      expect(_sum(reimburse), 1328549);
      expect(
        reimburse.map((t) => t.amountMinor).toSet(),
        {399000, 127752, 529259, 272538},
      );
      expect(reimburse.every((t) => _day(t) == 15), isTrue);
      expect(reimburse.every((t) => t.counterparty == '智新控制系统有限公司'), isTrue);

      // ── 收入筛选口径 = CSV 工资 + 报销 + 2027-01-02 截图补充工资 = 419,615.49 ──
      final incomeRows = txns.where((t) => t.direction == 'income').toList();
      expect(incomeRows.length, 29);
      expect(_sum(incomeRows), 41961549);

      // ── 转账 50 笔：全部只转给张园园，合计 740,564.00 ──
      final transfers = txns.where((t) => t.direction == 'transfer').toList();
      expect(transfers.length, 50);
      expect(_sum(transfers), -74056400);
      expect(transfers.every((t) => t.counterparty == '张园园'), isTrue);
      expect(transfers.every((t) => t.counterpartyBank == '交通银行'), isTrue);
      expect(transfers.every((t) => t.counterpartyAcct == '6222620610030430920'),
          isTrue);
      expect(transfers.every((t) => t.categoryId == demoCatTransfer), isTrue);
      expect(transfers.every((t) => t.amountMinor < 0), isTrue);
      // 李赛 2027-01-02 定：「把跟李赛的建设银行、招商银行、工商银行的流水
      // 全部删除掉」→ v5 里 6 笔李赛自转（建行 4 + 招行 2）已删，全库不再有
      // 对方户名含「李赛」的流水。
      expect(
        txns.where((t) => (t.counterparty ?? '').contains('李赛')),
        isEmpty,
      );

      // 年份笔数：2026 按 CSV 14 笔；2025 按 CSV 12 笔；2024/2023 各补 12 笔
      expect(transfers.where((t) => _year(t) == 2026).length, 14);
      expect(transfers.where((t) => _year(t) == 2025).length, 12);
      expect(transfers.where((t) => _year(t) == 2024).length, 12);
      expect(transfers.where((t) => _year(t) == 2023).length, 12);
      expect(_sum(transfers.where((t) => _year(t) == 2026)), -17561400);
      expect(_sum(transfers.where((t) => _year(t) == 2025)), -18695000);
      expect(_sum(transfers.where((t) => _year(t) == 2024)), -18900000);
      expect(_sum(transfers.where((t) => _year(t) == 2023)), -18900000);
      // 2026-01 CSV 与截图都没有转账 → 不编
      expect(
        transfers.where((t) {
          final d = DateTime.fromMillisecondsSinceEpoch(t.occurredAt);
          return d.year == 2026 && d.month == 1;
        }),
        isEmpty,
      );
      // 2023/2024/2025 全部每月 12 号，每月一笔
      for (final y in [2023, 2024, 2025]) {
        final ys = transfers.where((t) => _year(t) == y).toList();
        expect(ys.every((t) => _day(t) == 12), isTrue, reason: '$y 年都 12 号');
        expect(
          ys.map((t) => DateTime.fromMillisecondsSinceEpoch(t.occurredAt).month)
              .toSet()
              .length,
          12,
          reason: '$y 年每月一笔',
        );
      }
      // 2024/2023：每月 12 号 16000、偶尔 15000
      for (final y in [2024, 2023]) {
        final ys = transfers.where((t) => _year(t) == y).toList();
        expect(
          ys.every((t) => t.amountMinor == -1600000 || t.amountMinor == -1500000),
          isTrue,
          reason: '$y 年只有 16000/15000',
        );
        expect(ys.where((t) => t.amountMinor == -1500000).length, 3);
      }
      // 2026 按 CSV 逐笔（金额 / 日期 / 时间）
      Txn at(String time) => txns.singleWhere(
            (t) => t.occurredAt == demoOccurredAtMs(time),
          );
      expect(at('2026-02-22 12:31').amountMinor, -1600000);
      expect(at('2026-03-16 12:11').amountMinor, -3030000);
      expect(at('2026-04-13 19:55').amountMinor, -1600000);
      expect(at('2026-05-15 11:48').amountMinor, -1600000);
      expect(at('2026-06-15 16:29').amountMinor, -1600000);
      expect(at('2026-07-15 22:08').amountMinor, -1700000);
      expect(at('2026-08-13 20:07').amountMinor, -1600000);
      expect(at('2026-08-13 20:08').amountMinor, -100000);
      expect(at('2026-09-14 17:18').amountMinor, -1000000);
      expect(at('2026-09-22 21:29').amountMinor, -531400);
      expect(at('2026-10-13 12:14').amountMinor, -1000000);
      expect(at('2026-11-13 21:47').amountMinor, -1100000);
      expect(at('2026-12-11 17:56:12').amountMinor, -1000000);
      expect(at('2026-12-11 17:56:41').amountMinor, -100000);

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

      // ── 2026 银行真实支出 476 笔（李赛 2027-01-02 给的近一年支出明细）──
      // 506 行 -321,331.13 = 去掉李赛自转 6 笔 -75,197 后的 500 行
      // = 476 行 -69,703.74（本段）+ 张园园 14 笔 -175,614 + 截图 10 笔 -816.39。
      final stSeed = demoStatementTransactions;
      expect(stSeed.length, 476);
      final stKeys = {
        for (final s in stSeed)
          '${demoOccurredAtMs(s.time)}|${s.amountMinor}|${s.counterparty}',
      };
      final stRows = txns.where(
        (t) => stKeys.contains('${t.occurredAt}|${t.amountMinor}|${t.counterparty}'),
      ).toList();
      expect(stRows.length, 476);
      expect(_sum(stRows), -6970374);
      expect(stRows.any((t) => t.counterparty == '张园园'), isFalse);
      // 还款 6 笔（支付宝还款 / 信贷待还款 / 抖音月付）：direction=repay
      final repays = txns.where((t) => t.direction == 'repay').toList();
      expect(repays.length, 6);
      expect(_sum(repays), -355485);
      expect(repays.every((t) => t.categoryId == demoCatRepay), isTrue);
      expect(repays.every((t) => t.type == '还款'), isTrue);
      expect(stRows.where((t) => t.direction == 'expense').length, 470);
      expect(_sum(stRows.where((t) => t.direction == 'expense')), -6614889);
      // 对账：476 行 + 2026 张园园 14 笔 + 截图 10 笔 = 删李赛后的银行明细 500 行 246,134.13
      expect(
        _sum(stRows) +
            _sum(transfers.where((t) => _year(t) == 2026)) +
            _sum(realExpense),
        -24613413,
      );
      // 微信零钱充值 8 笔走系统分类 transfer，但 direction=expense
      //（李赛 6 笔自转 v6 已删，14 → 8）
      expect(
        stRows.where((t) => t.categoryId == 'transfer').length,
        8,
      );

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
      // 编造的居家消费（只 2025-06 ~ 2025-12，48 笔）只落在这 10 个日常分类里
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
      final fabSeed = demoFabricatedTransactions;
      expect(fabSeed.length, 48);
      final fabSeedIds = fabSeed.map((s) => demoOccurredAtMs(s.time)).toSet();
      final household = txns.where(
        (t) => t.direction == 'expense' && fabSeedIds.contains(t.occurredAt),
      ).toList();
      expect(household.length, 48);
      expect(_sum(household), -295712);
      expect(
        household.every((t) => householdCats.contains(t.categoryId)),
        isTrue,
      );
      expect(household.every((t) => t.amountMinor < 0), isTrue);
      // 2026 年改成真实支出明细 → 编造的居家消费只到 2025-12-31
      final y2026 = DateTime(2026, 1, 1).millisecondsSinceEpoch;
      expect(household.every((t) => t.occurredAt < y2026), isTrue);
      final latestHousehold = household.reduce(
        (a, b) => a.occurredAt >= b.occurredAt ? a : b,
      );
      expect(latestHousehold.occurredAt, demoOccurredAtMs('2025-12-31 11:52'));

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

      // 截图真值原样保留（金额按 CSV 改）
      final salaryNov = txns.singleWhere(
        (t) => t.occurredAt == demoOccurredAtMs('2026-11-12 20:34:20'),
      );
      expect(salaryNov.amountMinor, 1616000);
      expect(salaryNov.serialNo, '8720802611126608776434');
      final transferNov = txns.singleWhere(
        (t) => t.occurredAt == demoOccurredAtMs('2026-11-13 21:47'),
      );
      expect(transferNov.amountMinor, -1100000);
      expect(transferNov.serialNo, '2611131160000000473458938080526');
      expect(transferNov.unionpayNo, '601847515026882943766');
      expect(transferNov.counterpartyAcct, '6222620610030430920');

      // 时间范围：最早 2023-01-12（补的转账）；最新 2027-01-02 15:00（银行明细
      // 序号 1 国网湖北电力 -200.00，分类充值缴费）
      txns.sort((a, b) {
        final c = a.occurredAt.compareTo(b.occurredAt);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
      expect(txns.first.occurredAt, demoOccurredAtMs('2023-01-12 19:07'));
      expect(txns.first.counterparty, '张园园');
      expect(txns.last.occurredAt, demoOccurredAtMs('2027-01-02 15:00'));
      expect(txns.last.amountMinor, -20000);
      expect(txns.last.categoryId, demoCatTopup);
      expect(txns.last.counterparty, '财付通支付科技有限公司-国网湖北省电力有限公司');
      final latestTransfer = transfers.reduce(
        (a, b) => a.occurredAt >= b.occurredAt ? a : b,
      );
      expect(latestTransfer.occurredAt, demoOccurredAtMs('2026-12-11 17:56:41'));
      expect(latestTransfer.amountMinor, -100000);

      // 指纹唯一
      expect(txns.map((t) => t.fingerprint).toSet().length, txns.length);

      // 分类：13 个系统分类 + 14 个演示分类；流水引用的分类都存在
      final cats = await db.categoryDao.listAll();
      final catById = {for (final c in cats) c.id: c};
      expect(cats.where((c) => c.isSystem == 1).length, 13);
      expect(cats.where((c) => c.isSystem == 0).length, demoCategories.length);
      expect(demoCategories.length, 14);
      expect(catById[demoCatReimburse]?.kind, 'income');
      expect(catById[demoCatRepay]?.kind, 'expense');
      expect(catById[demoCatRepay]?.name, '还款');
      for (final t in txns) {
        expect(catById.containsKey(t.categoryId), isTrue, reason: t.id);
      }
      for (final dc in demoCategories) {
        expect(catById[dc.id]?.name, dc.name);
      }

      // 种子标记已写入
      expect(await db.settingsDao.get(demoSeedSettingKey), demoSeedVersion);
      expect(demoSeedVersion, '7');

      // 演示库预置编辑口令：只存盐 + 哈希，EditPinService 校验通过
      final svc = EditPinService(FmRepository(db));
      expect(await svc.hasPin(), isTrue);
      final settings = await db.settingsDao.all();
      expect(settings[EditPinKeys.salt], isNotEmpty);
      expect(settings[EditPinKeys.hash], isNotNull);
      expect(settings[EditPinKeys.hash]!.length, 64, reason: '只存 sha256 哈希');
      expect(settings[EditPinKeys.hash], isNot('1027'));
      expect(await svc.verify('1027'), isTrue);
      // 错口令：失败 +1，不锁定（未到 5 次）
      expect(await svc.verify('0000'), isFalse);
      final afterBad = await db.settingsDao.all();
      expect(afterBad[EditPinKeys.failCount], '1');
      expect(afterBad[EditPinKeys.lockUntil], '0');
      // 正确口令：清失败计数与锁定
      expect(await svc.verify('1027'), isTrue);
      final afterOk = await db.settingsDao.all();
      expect(afterOk[EditPinKeys.failCount], '0');
      expect(afterOk[EditPinKeys.lockUntil], '0');
    });

    test('重复调用不重复写入（幂等）', () async {
      final before = (await db.txnDao.allActive()).length;
      await seedDemoDataIfNeeded(db);
      await seedDemoDataIfNeeded(db);
      expect((await db.txnDao.allActive()).length, before);
      expect((await db.accountDao.listAll()).length, 1);
    });

    test('仓储层可见：默认筛选取到全部演示流水，总资产 = 283.54', () async {
      final repo = FmRepository(db);
      final rows = await repo.transactions(const TxnFilter(limit: 100000));
      expect(rows.length, 614);
      // 最新一笔：2027-01-02 15:00 国网湖北电力 -200.00（银行明细）
      expect(rows.first.amountMinor, -20000);
      expect(rows.first.direction, 'expense');
      final summary = await repo.assetSummary();
      expect(summary.totalAssetsMinor, 28354);
      // 转账筛选：50 笔全是张园园
      final transfers =
          await repo.transactions(const TxnFilter(direction: 'transfer', limit: 100000));
      expect(transfers.length, 50);
      expect(transfers.every((t) => t.counterparty == '张园园'), isTrue);
      // 账本「收入」筛选合计 = 工资 25 笔 + 报销 4 笔 = 419,615.49
      final income =
          await repo.transactions(const TxnFilter(direction: 'income', limit: 100000));
      expect(_sum(income), 41961549);
      // 账本「还款」筛选 = 6 笔真实还款（-3,554.85）
      final repay =
          await repo.transactions(const TxnFilter(direction: 'repay', limit: 100000));
      expect(repay.length, 6);
      expect(_sum(repay), -355485);
      expect(repay.every((t) => t.categoryId == demoCatRepay), isTrue);
    });
  });

  test('v6 演示库（旧演示行 + 演示账户、旧余额 1,020.78）升级时换成 v7 数据', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    const now = 1780000000000;
    await db.accountDao.upsert(
      AccountTableCompanion.insert(
        id: demoAccountId,
        name: '平安储蓄卡',
        type: 'debit',
        balanceMinor: const Value(102078),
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
          fingerprint: 'fp-old-$i',
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    await db.settingsDao.set(demoSeedSettingKey, '6', now);

    await seedDemoDataIfNeeded(db);

    final txns = await db.txnDao.allActive();
    expect(txns.length, 614);
    expect(txns.any((t) => t.counterparty == '李赛'), isFalse);
    expect(txns.any((t) => t.id.startsWith('demo-t')), isFalse,
        reason: '旧演示的 demo-tXXXX 编号应全部清掉');
    expect(txns.any((t) => t.counterparty == '午餐外卖'), isFalse);
    final acct = (await db.accountDao.listAll()).single;
    expect(acct.balanceMinor, 28354);
    expect(await db.settingsDao.get(demoSeedSettingKey), '7');
    // 旧库没有编辑口令 → 升级后预置
    expect(await EditPinService(FmRepository(db)).verify('1027'), isTrue);
  });

  test('有用户自己流水的库：旧演示行也不动，只记标记，不写编辑口令', () async {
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
    final settings = await db.settingsDao.all();
    expect(settings[EditPinKeys.hash], isNull,
        reason: '用户自己的库不动：不替他设口令');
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
