import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/data/repository.dart';
import 'package:finmirror/features/edit/edit_services.dart';
import 'package:finmirror/features/edit/edit_txn_page.dart';

/// 改金额后「列表 / 详情 / 总资产」三处一致 + 余额级联（SCENARIOS-SPEC §三.3），
/// 以及编辑页两条保存路径：editTxnAmount（编辑）与 insertManualTxn（新建）。
void main() {
  late AppDatabase db;
  late FmRepository repo;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = FmRepository(db);
    await db.categoryDao.listAll();
  });

  tearDown(() => db.close());

  Future<void> seed() async {
    await db.accountDao.upsert(AccountTableCompanion.insert(
      id: 'a1',
      name: '平安储蓄卡',
      type: 'debit',
      balanceMinor: const Value(40000),
      createdAt: 0,
      updatedAt: 0,
    ));
    Future<void> txn(String id, int amount, int ms, int bal,
            {String dir = 'expense'}) =>
        db.txnDao.insertOne(TxnTableCompanion.insert(
          id: id,
          accountId: 'a1',
          occurredAt: ms,
          amountMinor: amount,
          direction: dir,
          balanceAfterMinor: Value(bal),
          source: 'import',
          fingerprint: 'fp-$id',
          createdAt: 0,
          updatedAt: 0,
        ));
    await txn('t1', -10000, 1000, 30000);
    await txn('t2', -20000, 2000, 10000);
    await txn('t3', 30000, 3000, 40000, dir: 'income');
  }

  group('三处一致 + 级联（repository 层）', () {
    test('editTxnAmount 后列表、详情、总资产一致且级联正确', () async {
      await seed();
      // t2 支出 200 元 → 90 元（-20000 → -9000，delta=+11000）。
      await repo.editTxnAmount('t2', newAmountMinor: -9000, direction: 'expense');

      // 详情。
      final detail = (await repo.txnById('t2'))!;
      expect(detail.amountMinor, -9000);
      expect(detail.balanceAfterMinor, 21000); // 10000 + 11000

      // 级联：t3 其后各笔平移 +11000。
      expect((await repo.txnById('t3'))!.balanceAfterMinor, 51000);

      // 列表（transactions 查询）与详情同一行同一值。
      final list = await repo.transactions(const TxnFilter(accountId: 'a1'));
      final inList = list.firstWhere((t) => t.id == 't2');
      expect(inList.amountMinor, detail.amountMinor);
      expect(inList.balanceAfterMinor, detail.balanceAfterMinor);

      // 总资产 = 账户余额 = 带余额最新一笔（t3 新余额）。
      final summary = await repo.assetSummary();
      expect(summary.totalAssetsMinor, 51000);
      final acc = (await db.accountDao.listAll()).single;
      expect(acc.balanceMinor, 51000);
    });

    test('改日期跨越邻居：余额链按新位置重排且三处一致', () async {
      await seed();
      // t2（2000）改到 t3（3000）之后：撤销旧贡献 → 按新前驱重锚定。
      await repo.editTxnAmount('t2',
          newAmountMinor: -5000,
          direction: 'expense',
          occurredAt: 4000);

      final t2 = (await repo.txnById('t2'))!;
      expect(t2.occurredAt, 4000);
      // 撤销 t2 旧贡献：t3 = 40000 -(-20000)=60000；
      // 重锚定：t2 = t3(60000) + (-5000) = 55000；新位置后无行。
      expect(t2.balanceAfterMinor, 55000);
      final t3 = (await repo.txnById('t3'))!;
      expect(t3.balanceAfterMinor, 60000); // 旧贡献 -20000 已撤销
      final acc = (await db.accountDao.listAll()).single;
      expect(acc.balanceMinor, 55000); // 最新一笔 t2
    });

    test('insertManualTxn 后列表含新行、总资产同步', () async {
      await seed();
      final t = await repo.insertManualTxn(
        accountId: 'a1',
        occurredAt: 4000,
        amountMinor: -1500,
        direction: 'expense',
        counterparty: '午餐',
        note: '测试',
      );
      expect(t.source, 'manual');
      expect(t.balanceAfterMinor, 38500); // 40000 - 1500
      final list = await repo.transactions(const TxnFilter(accountId: 'a1'));
      expect(list.map((x) => x.id), contains('txn-manual-${t.createdAt}'));
      final summary = await repo.assetSummary();
      expect(summary.totalAssetsMinor, 38500);
    });
  });

  group('edit_services 纯函数', () {
    test('路由参数：new:<accountId> 与 txnId 解析', () {
      expect(editTxnIsNew('new:a1'), isTrue);
      expect(editTxnNewAccountId('new:a1'), 'a1');
      expect(editTxnIdPart('txn-1'), 'txn-1');
      expect(editTxnIdPart('new:a1'), '');
    });
    test('金额与方向符号', () {
      expect(parseAmountField('90.00'), 9000);
      expect(parseAmountField('abc'), isNull);
      expect(editSignedAmount(9000, 'expense'), -9000);
      expect(editSignedAmount(9000, 'income'), 9000);
    });
  });

  group('编辑页保存（widget）', () {
    Widget harness(Widget page) => ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(home: page),
        );

    testWidgets('编辑模式：改金额保存 → 库中级联一致', (tester) async {
      await seed();
      await tester.pumpWidget(harness(const EditTxnPage(txnId: 't2')));
      await tester.pumpAndSettle();

      // 金额字段预填 200.00 → 改成 90.00。
      final amountField = find.byType(TextField).first;
      expect(tester.widget<TextField>(amountField).controller!.text, '200.00');
      await tester.enterText(amountField, '90.00');
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();

      final t2 = (await repo.txnById('t2'))!;
      expect(t2.amountMinor, -9000);
      expect(t2.balanceAfterMinor, 21000);
      expect((await repo.txnById('t3'))!.balanceAfterMinor, 51000);
    });

    testWidgets('新建模式 new:a1：填金额+对方保存 → manual 行入库',
        (tester) async {
      await seed();
      await tester.pumpWidget(harness(const EditTxnPage(txnId: 'new:a1')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '15.00');
      await tester.enterText(find.byType(TextField).last, '测试备注');
      // 对方户名字段（新建模式独有）。
      final cp = find.widgetWithText(TextField, '选填');
      expect(cp, findsOneWidget);
      await tester.enterText(cp, '便利店');
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();

      final list = await repo.transactions(const TxnFilter(accountId: 'a1'));
      final manual = list.where((t) => t.source == 'manual').toList();
      expect(manual, hasLength(1));
      expect(manual.single.amountMinor, -1500);
      expect(manual.single.counterparty, '便利店');
      final acc = (await db.accountDao.listAll()).single;
      expect(acc.balanceMinor, 38500);
    });
  });
}
