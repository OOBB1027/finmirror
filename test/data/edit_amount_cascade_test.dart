import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/repository.dart';

/// 改金额余额级联 + 手工记账（SCENARIOS-SPEC §三/§四）。
/// 这是口令编辑/导表改金额共用的底座，两个开发都依赖，先行锁定语义。
void main() {
  late AppDatabase db;
  late FmRepository repo;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = FmRepository(db);
    await db.categoryDao.listAll(); // 建表 + 种子
  });

  tearDown(() => db.close());

  Future<void> seedAccount(String id, {int balance = 400}) =>
      db.accountDao.upsert(AccountTableCompanion.insert(
        id: id,
        name: '平安储蓄卡',
        type: 'debit',
        balanceMinor: Value(balance),
        createdAt: 0,
        updatedAt: 0,
      ));

  Future<void> txn(String id, {required int amount, required int at,
      int? balAfter, String dir = 'expense'}) =>
      db.txnDao.insertOne(TxnTableCompanion.insert(
        id: id,
        accountId: 'a1',
        occurredAt: at,
        amountMinor: amount,
        direction: dir,
        balanceAfterMinor: Value(balAfter),
        source: 'import',
        fingerprint: 'fp-$id',
        createdAt: 0,
        updatedAt: 0,
      ));

  Future<Txn> row(String id) => repo.txnById(id).then((v) => v!);

  group('editTxnAmount 余额级联', () {
    test('改中间一笔：其后各笔与账户余额按差值平移', () async {
      await seedAccount('a1', balance: 400);
      await txn('t1', amount: -100, at: 1000, balAfter: 900);
      await txn('t2', amount: -200, at: 2000, balAfter: 700);
      await txn('t3', amount: -300, at: 3000, balAfter: 400);

      final delta = await repo.editTxnAmount('t2', newAmountMinor: -250);
      expect(delta, -50);
      expect((await row('t2')).amountMinor, -250);
      expect((await row('t2')).balanceAfterMinor, 650); // 700 - 50
      expect((await row('t3')).balanceAfterMinor, 350); // 400 - 50
      // 账户余额 = 最新一笔(t3)的新余额
      final acc = (await db.accountDao.listAll(includeArchived: true)).single;
      expect(acc.balanceMinor, 350);
    });

    test('改最新一笔：只有自身平移，账户余额同步', () async {
      await seedAccount('a1', balance: 400);
      await txn('t1', amount: -100, at: 1000, balAfter: 900);
      await txn('t3', amount: -300, at: 3000, balAfter: 400);

      await repo.editTxnAmount('t3', newAmountMinor: -400);
      expect((await row('t3')).balanceAfterMinor, 300);
      final acc = (await db.accountDao.listAll(includeArchived: true)).single;
      expect(acc.balanceMinor, 300);
    });

    test('同时间戳并列：按 id 序确定「其后」，正确平移', () async {
      await seedAccount('a1', balance: 850);
      await txn('p1', amount: -100, at: 5000, balAfter: 900);
      await txn('p2', amount: -50, at: 5000, balAfter: 850);

      final delta = await repo.editTxnAmount('p1', newAmountMinor: -200);
      expect(delta, -100);
      expect((await row('p1')).balanceAfterMinor, 800);
      expect((await row('p2')).balanceAfterMinor, 750); // 其后（同时间 id 更大）
      final acc = (await db.accountDao.listAll(includeArchived: true)).single;
      expect(acc.balanceMinor, 750);
    });

    test('金额不变（delta=0）不破坏余额链', () async {
      await seedAccount('a1', balance: 400);
      await txn('t1', amount: -100, at: 1000, balAfter: 900);
      await txn('t2', amount: -200, at: 2000, balAfter: 700);
      final delta = await repo.editTxnAmount('t1', newAmountMinor: -100);
      expect(delta, 0);
      expect((await row('t2')).balanceAfterMinor, 700);
    });

    test('改方向同时改金额：收入转正后余额链自洽', () async {
      await seedAccount('a1', balance: 400);
      await txn('t1', amount: -200, at: 1000, balAfter: 800, dir: 'expense');
      // 支出 -200 改收入 +300，delta = +500
      await repo.editTxnAmount('t1',
          newAmountMinor: 300, direction: 'income');
      final t = await row('t1');
      expect(t.direction, 'income');
      expect(t.balanceAfterMinor, 1300); // 800 + 500
      final acc = (await db.accountDao.listAll(includeArchived: true)).single;
      expect(acc.balanceMinor, 1300);
    });
  });

  group('insertManualTxn', () {
    test('追加一笔：balance_after=当前余额+金额，账户同步', () async {
      await seedAccount('a1', balance: 400);
      final t = await repo.insertManualTxn(
        accountId: 'a1',
        occurredAt: 9000,
        amountMinor: 500,
        direction: 'income',
        counterparty: '工资',
        note: '手工记账',
      );
      expect(t.source, 'manual');
      expect(t.balanceAfterMinor, 900);
      final acc = (await db.accountDao.listAll(includeArchived: true)).single;
      expect(acc.balanceMinor, 900);
    });

    test('支出记账：余额下降且指纹去重生效', () async {
      await seedAccount('a1', balance: 400);
      await repo.insertManualTxn(
          accountId: 'a1',
          occurredAt: 9000,
          amountMinor: -150,
          direction: 'expense',
          counterparty: '餐饮',
          note: 'x');
      final acc = (await db.accountDao.listAll(includeArchived: true)).single;
      expect(acc.balanceMinor, 250);
    });
  });
}
