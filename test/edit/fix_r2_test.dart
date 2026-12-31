// 修复轮 r2 新增回归：锁定契约 §六·补 三条裁定 + r2 P2-1/P2-3 修复。
// 与红线 independent_review_r2_test.dart 互补：红线管「编辑页符号」，
// 本文件补导入路径符号、口令 5 分钟锁定、交易详情对方银行解析、汇总口径。
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:finmirror/core/money.dart';
import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/import/amount_edit_import.dart';
import 'package:finmirror/data/import/row_mapper.dart';
import 'package:finmirror/data/models/import_models.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/data/repository.dart';
import 'package:finmirror/features/edit/edit_pin_service.dart';
import 'package:finmirror/features/ledger/pix_ledger_page.dart';
import 'package:finmirror/features/settings/security_gate.dart';
import 'package:finmirror/features/transactions/pix_txn_detail_page.dart';

int at(int y, int m, int d, [int hh = 0, int mm = 0]) =>
    DateTime(y, m, d, hh, mm).millisecondsSinceEpoch;

void main() {
  // ── P1 转账恒为出款（契约 §六·补.3）：编辑与导入两条路径 ──────────
  group('fix-r2 P1 转账符号（编辑+导入两条路径）', () {
    test('applyDirectionSign：transfer 输入正负都返回负（恒出款）', () {
      expect(applyDirectionSign(1200000, 'transfer'), -1200000,
          reason: '编辑页回传正数 → 必须判负（契约 §六·补.3）');
      expect(applyDirectionSign(-1100000, 'transfer'), -1100000,
          reason: '导入自带负号 → abs 后取负，不双负转正');
      expect(applyDirectionSign(0, 'transfer'), 0);
    });

    test('row_mapper：CSV 方向=转账 + 正金额 → ParsedTransaction 为负', () {
      const mapper = RowMapper();
      const mapping = FieldMapping({
        SystemField.occurredAt: 0,
        SystemField.direction: 1,
        SystemField.amount: 2,
        SystemField.counterparty: 3,
      });
      final errors = <ImportRowError>[];
      final parsed = mapper.map(
        const RawRow(
          lineNo: 2,
          cells: ['2026-08-10 10:00:00', '转账', '12000.00', '转给自己'],
        ),
        mapping,
        errorsOut: errors,
      );
      expect(errors, isEmpty);
      expect(parsed, isNotNull);
      expect(parsed!.direction, 'transfer');
      expect(parsed.amountMinor, -1200000,
          reason: '导入侧同样恒出款取负；只施加一次符号，不会二次取负');
    });

    test('改金额导入：CSV 转账行（正金额）更新既有转账后仍为负、级联按出款平移',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = FmRepository(db);
      await db.categoryDao.listAll();
      await db.accountDao.upsert(AccountTableCompanion.insert(
        id: 'acct-4468-demo',
        name: '平安储蓄卡',
        numberMasked: const Value('**** 4468'),
        type: 'debit',
        balanceMinor: const Value(3099369),
        createdAt: 0,
        updatedAt: 0,
      ));
      Future<void> txn(String id, int amount, int ms, int bal,
              {String dir = 'expense', required String cp}) =>
          db.txnDao.insertOne(TxnTableCompanion.insert(
            id: id,
            accountId: 'acct-4468-demo',
            occurredAt: ms,
            amountMinor: amount,
            direction: dir,
            counterparty: Value(cp),
            balanceAfterMinor: Value(bal),
            source: 'import',
            fingerprint: 'fp-$id',
            createdAt: 0,
            updatedAt: 0,
          ));
      // 出款链：转账 -11000 → 消费 -303.46。
      await txn('ti1', -1100000, at(2026, 8, 10, 10), 4129715,
          dir: 'transfer', cp: '转给自己');
      await txn('ti2', -30346, at(2026, 8, 20, 9), 4099369, cp: '中国移动');

      final engine = AmountEditImport(db);
      const csv = '交易时间,交易类型,收支方向,金额,账户名称,对方户名,币种\n'
          '2026-08-10 10:00,转账,转账,12000.00,平安储蓄卡,转给自己,CNY\n';
      final r = await engine.commit(
        bytes: Uint8List.fromList(utf8.encode(csv)),
        fileName: 'transfer_edit.csv',
      );
      expect(r.updated, 1);
      expect(r.inserted, 0);
      expect(r.failed, 0);

      // 匹配键=（日期+对方），金额列即被修正目标值；符号按契约取负。
      final t1 = (await repo.txnById('ti1'))!;
      expect(t1.amountMinor, -1200000, reason: '导入改金额后转账仍为出款（负）');
      // 出款 11000→12000：多支出 1000 元 → 该笔及其后余额各 -100000。
      expect(t1.balanceAfterMinor, 4029715);
      expect((await repo.txnById('ti2'))!.balanceAfterMinor, 3999369);
      await db.close();
    });
  });

  // ── P2-2 金额编辑口令锁定 5 分钟（契约 §六·补.1），不影响冷启动 60 秒 ──
  group('fix-r2 P2-2 口令锁定 5 分钟', () {
    test('连续 5 次失败 → 锁定截止 ≈ now+5 分钟；锁定期内正确口令仍拒',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = FmRepository(db);
      await db.categoryDao.listAll();
      final svc = EditPinService(repo);
      await svc.setPin('123456');
      for (var i = 0; i < 4; i++) {
        expect(await svc.verify('000000'), isFalse);
      }
      final before = DateTime.now().millisecondsSinceEpoch;
      expect(await svc.verify('000000'), isFalse, reason: '第 5 次失败');
      final after = DateTime.now().millisecondsSinceEpoch;

      final s = await repo.settings();
      final lockUntil = int.parse(s[EditPinKeys.lockUntil]!);
      // 锁定截止落在 [before+5min, after+5min]，即恰为 now+5 分钟。
      expect(lockUntil, greaterThanOrEqualTo(before + 300000));
      expect(lockUntil, lessThanOrEqualTo(after + 300000));
      // 锁定期内正确口令也被拒。
      expect(await svc.verify('123456'), isFalse);
      await db.close();
    });

    test('editPinLockDuration 为 5 分钟；冷启动共享常量仍为 60 秒', () {
      expect(editPinLockDuration, const Duration(minutes: 5));
      expect(SecurityAttempts.lockDuration, const Duration(seconds: 60),
          reason: 'fm10 冻结口径，不得随 edit-pin 改动');
      // 缺省调用（冷启动手势链）仍按 60 秒锁定。
      final gesture =
          SecurityAttempts.nextFailure(failCount: 4, nowMs: 1000);
      expect(gesture.lockUntilMs, 1000 + 60000);
      // edit-pin 传参路径按 5 分钟。
      final pin = SecurityAttempts.nextFailure(
          failCount: 4, nowMs: 1000, lockDuration: editPinLockDuration);
      expect(pin.lockUntilMs, 1000 + 300000);
    });
  });

  // ── P2-1 交易详情对方银行/对方账户不再写死 ─────────────────────
  group('fix-r2 P2-1 交易详情对方银行/对方账户', () {
    late AppDatabase db;
    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.categoryDao.listAll();
      await db.accountDao.upsert(AccountTableCompanion.insert(
        id: 'a1',
        name: '平安储蓄卡',
        type: 'debit',
        balanceMinor: const Value(3099369),
        createdAt: 0,
        updatedAt: 0,
      ));
    });
    tearDown(() => db.close());

    Future<void> insertTxn(String id,
        {required String? cp, String? cpAcct}) {
      return db.txnDao.insertOne(TxnTableCompanion.insert(
        id: id,
        accountId: 'a1',
        occurredAt: at(2026, 11, 13, 10),
        amountMinor: -1100000,
        direction: 'transfer',
        counterparty: Value(cp),
        counterpartyAcct: Value(cpAcct),
        balanceAfterMinor: const Value(3129715),
        source: 'import',
        fingerprint: 'fp-$id',
        createdAt: 0,
        updatedAt: 0,
      ));
    }

    Future<void> pump(WidgetTester tester, String id) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: PixTxnDetailPage(txnId: id)),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('counterparty 含行名 → 显示解析出的银行与真实对方账户',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2622);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await insertTxn('d1',
          cp: '转给-张园园-交通银行6222', cpAcct: '6222620610030430920');
      await pump(tester, 'd1');
      // 与转账详情页同口径：「转给-X-银行…」取第 3 段。
      expect(find.text('交通银行6222'), findsOneWidget);
      expect(find.text('6222620610030430920'), findsOneWidget);
      expect(find.text('平安银行'), findsNothing,
          reason: '不得再写死「平安银行」死值');
      expect(find.textContaining('1500 ****'), findsNothing,
          reason: '不得再用 seed 编造对方账户');
    });

    testWidgets('无解析结果 → 对方银行/对方账户/流水号显示 —', (tester) async {
      tester.view.physicalSize = const Size(1200, 2622);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await insertTxn('d2', cp: '瑞幸咖啡');
      await pump(tester, 'd2');
      // 2026-12-31：流水号也改读交易表新列（缺省显示 —），故为 3 个。
      expect(find.text('—'), findsNWidgets(3),
          reason: '对方账户、对方银行、流水号均降级为 —');
      expect(find.text('平安银行'), findsNothing);
    });
  });

  // ── P2-3 账本月汇总与列表口径统一（汇总跟随列表实际范围）─────────
  group('fix-r2 P2-3 账本汇总口径', () {
    test('无时间过滤时汇总 = 列表全部月份之和，不再强行按本月归零', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.categoryDao.listAll();
      await db.accountDao.upsert(AccountTableCompanion.insert(
        id: 'a1',
        name: '平安储蓄卡',
        type: 'debit',
        balanceMinor: const Value(100000),
        createdAt: 0,
        updatedAt: 0,
      ));
      Future<void> txn(String id, int amount, int ms,
              {String dir = 'expense'}) =>
          db.txnDao.insertOne(TxnTableCompanion.insert(
            id: id,
            accountId: 'a1',
            occurredAt: ms,
            amountMinor: amount,
            direction: dir,
            balanceAfterMinor: const Value(0),
            source: 'import',
            fingerprint: 'fp-$id',
            createdAt: 0,
            updatedAt: 0,
          ));
      // 跨三个月份：8 月/9 月/11 月（与「当前月」无关）。
      await txn('s1', 100000, at(2026, 8, 5), dir: 'income');
      await txn('s2', -20000, at(2026, 9, 6));
      await txn('s3', 30000, at(2026, 11, 7), dir: 'income');
      await txn('s4', -5000, at(2026, 11, 8));

      final container =
          ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
      addTearDown(container.dispose);

      const q = PixLedgerQuery();
      final sums = await container.read(pixLedgerSumsProvider(q).future);
      // 收入 130000 / 支出 25000（全部月份），而不是本月的 0/0。
      expect(sums, (130000, 25000));

      // 汇总与列表实际行完全一致（同一 provider 结果求和）。
      final rows = await container.read(pixLedgerTxnsProvider(q).future);
      expect(rows, hasLength(4));
      var income = 0, expense = 0;
      for (final (t, _) in rows) {
        if (t.amountMinor > 0) {
          income += t.amountMinor;
        } else {
          expense += -t.amountMinor;
        }
      }
      expect(sums, (income, expense));
      await db.close();
    });
  });
}
