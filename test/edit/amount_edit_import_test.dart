import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/sha256.dart';
import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/import/amount_edit_import.dart';
import 'package:finmirror/data/models/import_models.dart';
import 'package:finmirror/data/repository.dart';

int at(int y, int m, int d, [int hh = 0, int mm = 0]) =>
    DateTime(y, m, d, hh, mm).millisecondsSinceEpoch;

/// 改金额导入（SCENARIOS-SPEC §四）：更新/插入/失败三态计数 + 余额级联。
void main() {
  late AppDatabase db;
  late FmRepository repo;
  late AmountEditImport engine;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = FmRepository(db);
    await db.categoryDao.listAll(); // 建表 + 分类种子
    engine = AmountEditImport(db);
  });

  tearDown(() => db.close());

  // 演示账户 + 余额链（与 finmirror.sqlite 演示数据同构但规模小）。
  Future<void> seed() async {
    await db.accountDao.upsert(AccountTableCompanion.insert(
      id: 'acct-4468-demo',
      name: '平安储蓄卡',
      numberMasked: const Value('**** 4468'),
      numberHash: Value(sha256Hex('6222021234567890')),
      type: 'debit',
      balanceMinor: const Value(1094700),
      createdAt: 0,
      updatedAt: 0,
    ));
    Future<void> txn(String id, {required int amount, required int at,
        required int bal, required String cp, String dir = 'expense'}) =>
        db.txnDao.insertOne(TxnTableCompanion.insert(
          id: id,
          accountId: 'acct-4468-demo',
          occurredAt: at,
          amountMinor: amount,
          direction: dir,
          counterparty: Value(cp),
          balanceAfterMinor: Value(bal),
          source: 'import',
          fingerprint: 'fp-$id',
          createdAt: 0,
          updatedAt: 0,
        ));
    await txn('t1',
        amount: 100000, at: at(2026, 8, 1, 10), bal: 1100000, cp: '工资', dir: 'income');
    await txn('t2',
        amount: -300, at: at(2026, 8, 20, 13, 46), bal: 1099700, cp: '盒马鲜生');
    await txn('t3',
        amount: -5000, at: at(2026, 8, 25, 9), bal: 1094700, cp: '中国移动');
  }

  Uint8List csvLines(List<String> lines) =>
      Uint8List.fromList(utf8.encode('${lines.join('\n')}\n'));

  const header = '交易时间,交易类型,收支方向,金额,账户号,账户名称,对方户名,'
      '对方账号,备注,分类,币种';

  group('三态计数 + 级联', () {
    test('更新1/插入1/失败1，余额链与账户余额全部对平', () async {
      await seed();
      final r = await engine.commit(
        bytes: csvLines([
          header,
          // 匹配 t2（同日+同对方）→ 金额 -3.00 → -5.00（更新+级联）
          '2026-08-20 13:46,消费,支出,5.00,6222021234567890,平安储蓄卡,盒马鲜生,,,商超,CNY',
          // 未匹配 → 插入（8-22 落在 t2 与 t3 之间，其后各笔平移）
          '2026-08-22 12:00,消费,支出,1000.00,6222021234567890,平安储蓄卡,京东,,,购物,CNY',
          // 金额不可解析 → 失败
          '2026-08-30 09:00,消费,支出,abc,6222021234567890,平安储蓄卡,某某,,,其他,CNY',
        ]),
        fileName: 'amount_edit.csv',
      );

      expect(r.updated, 1);
      expect(r.inserted, 1);
      expect(r.failed, 1);
      expect(r.status, ImportBatchStatus.partial);

      // 更新行：t2 -300 → -500，自身及其后 t3 平移 -200。
      final t2 = (await repo.txnById('t2'))!;
      expect(t2.amountMinor, -500);
      expect(t2.balanceAfterMinor, 1099500);

      // 插入行：按时间插在 t2 后（1099500-100000），t3 再平移 -100000。
      final inserted = (await repo.transactions(const TxnFilter(
              accountId: 'acct-4468-demo', limit: 100)))
          .firstWhere((t) => t.counterparty == '京东');
      expect(inserted.source, 'import');
      expect(inserted.amountMinor, -100000);
      expect(inserted.balanceAfterMinor, 999500);
      expect(inserted.importBatchId, r.batchId);

      final t3 = (await repo.txnById('t3'))!;
      expect(t3.balanceAfterMinor, 994500); // 1094700 - 200 - 100000

      // 账户余额 = 带余额最新一笔（t3）。
      final acc = (await db.accountDao.listAll(includeArchived: true)).single;
      expect(acc.balanceMinor, 994500);

      // 失败原因行落库（BAD_AMOUNT）。
      final errors = await db.importDao.errorsOfBatch(r.batchId);
      expect(errors.any((e) => e.code == ImportErrorCode.badAmount), isTrue);

      // 批次记录：row_ok=新增、row_skip=更新、row_fail=失败。
      final batch = (await db.importDao.batchById(r.batchId))!;
      expect(batch.rowOk, 1);
      expect(batch.rowSkip, 1);
      expect(batch.rowFail, 1);
      expect(batch.status, 'partial');
    });

    test('歧义匹配（同日同对方两笔）计入失败，不动库', () async {
      await seed();
      // 再造一笔与 t2 同日同对方的流水 → 匹配歧义。
      await db.txnDao.insertOne(TxnTableCompanion.insert(
        id: 't2b',
        accountId: 'acct-4468-demo',
        occurredAt: at(2026, 8, 20, 19),
        amountMinor: -200,
        direction: 'expense',
        counterparty: const Value('盒马鲜生'),
        balanceAfterMinor: const Value(1094500),
        source: 'import',
        fingerprint: 'fp-t2b',
        createdAt: 0,
        updatedAt: 0,
      ));

      final r = await engine.commit(
        bytes: csvLines([
          header,
          '2026-08-20 13:46,消费,支出,5.00,6222021234567890,平安储蓄卡,盒马鲜生,,,商超,CNY',
        ]),
        fileName: 'ambiguous.csv',
      );
      expect(r.updated, 0);
      expect(r.inserted, 0);
      expect(r.failed, 1);
      expect(r.errors.single.code, AmountEditErrorCode.ambiguousMatch);
      // t2 未被改动。
      expect((await repo.txnById('t2'))!.amountMinor, -300);
    });

    test('与历史完全一致的行也走更新（按日期+对方匹配，不看金额）', () async {
      await seed();
      final r = await engine.commit(
        bytes: csvLines([
          header,
          // 金额与 t2 完全相同 → 按(日期+对方)仍匹配并更新（delta=0 不动链）。
          '2026-08-20 13:46,消费,支出,3.00,6222021234567890,平安储蓄卡,盒马鲜生,,,商超,CNY',
        ]),
        fileName: 'noop.csv',
      );
      expect(r.updated, 1);
      expect(r.inserted, 0);
      expect((await repo.txnById('t2'))!.amountMinor, -300);
      expect((await repo.txnById('t3'))!.balanceAfterMinor, 1094700);
      final acc = (await db.accountDao.listAll(includeArchived: true)).single;
      expect(acc.balanceMinor, 1094700);
    });
  });
}
