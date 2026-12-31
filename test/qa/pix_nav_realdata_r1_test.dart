// 2026-12-31 李赛反馈回归（R1）：
// 1) 首页→我的→系统返回，不再露出旧版三 Tab 首页（栈里只有 PixAppShell 一条）；
// 2) 转账记录只有「转给-户名-银行」，没有「转给家人」；
// 3) 账本明细用 v3 真实数据（2027-01-01 换 CSV 口径）：工资/报销/转账/居家消费，无余额、无聚餐/电影/游戏；
// 4) 交易详情、转账详情字段完整（对方户名/账户/银行/流水号/银联指令号），不显示余额。
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/data/seed/demo_seed.dart';
import 'package:finmirror/features/ledger/pix_ledger_page.dart';
import 'package:finmirror/features/transactions/pix_transfer_detail_page.dart';
import 'package:finmirror/features/transactions/pix_transfers_page.dart';
import 'package:finmirror/features/transactions/pix_txn_detail_page.dart';
import 'package:finmirror/router/app_shell.dart';
import 'package:finmirror/router/fm_router.dart';
import 'package:finmirror/router/pix_app_shell.dart';
import 'package:finmirror/shared/widgets/pix_tab_bar.dart';

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2349); // 360 x 783 @3x
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

AppDatabase _seeded() =>
    AppDatabase.forTesting(NativeDatabase.memory(), seedDemo: true);

Future<void> _pumpPage(WidgetTester tester, Widget page, AppDatabase db) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        onGenerateRoute: FmRoutes.onGenerateRoute,
        home: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('启动路由只压一条', () {
    test('/pix-start 只生成自己一条，不再垫旧版 home', () {
      final routes = FmRoutes.onGenerateInitialRoutes('/pix-start');
      expect(routes, hasLength(1));
      expect(routes.single.settings.name, '/pix-start');
    });

    test('未登记的初始路由退回首页', () {
      final routes = FmRoutes.onGenerateInitialRoutes('/no-such-route');
      expect(routes, hasLength(1));
      expect(routes.single.settings.name, FmRoutes.home);
    });

    testWidgets('pixShell 启动→点我的→系统返回：回到首页 Tab，不是另一个界面', (tester) async {
      _phone(tester);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.categoryDao.listAll();
      await db.accountDao.upsert(
        AccountTableCompanion.insert(
          id: 'a1',
          name: '平安储蓄卡',
          type: 'debit',
          numberMasked: const Value('**** 4468'),
          balanceMinor: const Value(102078),
          createdAt: 0,
          updatedAt: 0,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(
            onGenerateRoute: FmRoutes.onGenerateRoute,
            onGenerateInitialRoutes: FmRoutes.onGenerateInitialRoutes,
            initialRoute: '/pix-start',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PixAppShell), findsOneWidget);
      expect(find.byType(FmAppShell), findsNothing);
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      expect(nav.canPop(), isFalse, reason: '栈底就是像素壳，没有第二条可返回');

      await tester.tap(find.text('我的'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<PixTabBar>(find.byType(PixTabBar)).currentIndex,
        4,
      );

      // 系统返回（Android back）：先切回首页 Tab，不退出、不露旧界面。
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester.widget<PixTabBar>(find.byType(PixTabBar)).currentIndex,
        0,
      );
      expect(find.byType(PixAppShell), findsOneWidget);
      expect(find.byType(FmAppShell), findsNothing);
    });
  });

  group('v3 真实数据显示', () {
    testWidgets('账本明细：转给-张园园-交通银行 / 工资 / 报销 / 无余额 / 无旧场景', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixLedgerPage(), db);

      // 最新是 12-15 15:00 报销；同屏还有 12-12 工资、12-11 17:56 转给张园园。
      expect(find.text('报销'), findsWidgets);
      expect(find.text('转给-张园园-交通银行'), findsWidgets);
      expect(find.text('转给他人(储蓄卡4468)'), findsWidgets);
      expect(find.text('工资'), findsWidgets);
      expect(find.text('工资(储蓄卡4468)'), findsWidgets);
      // 李赛定：行内不显示余额；旧场景统统不出现。
      expect(find.textContaining('余额'), findsNothing);
      for (final bad in ['聚餐', '电影', '游戏', '转给家人']) {
        expect(find.textContaining(bad), findsNothing, reason: bad);
      }
    });

    testWidgets('账本明细：居家消费行按对方户名显示（京东/牛肉面）', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixLedgerPage(), db);

      // 12-07 的牛肉面/商场消费在首屏下方：滚到牛肉面和退款行都出现为止
      //（v3 加了居家消费，行数多了，两条同分钟行可能分处视口上下）。
      final list = find.byType(ListView).first;
      for (var i = 0;
          i < 20 &&
              (find.textContaining('兰州牛肉拉面').evaluate().isEmpty ||
                  find.textContaining('退款-').evaluate().isEmpty);
          i++) {
        await tester.drag(list, const Offset(0, -300));
        await tester.pump();
      }
      expect(find.textContaining('兰州牛肉拉面'), findsWidgets);
      // 真实退款行：标题前缀「退款-」。
      expect(find.textContaining('退款-'), findsWidgets);
    });

    testWidgets('交易详情（工资）：字段齐全、不显示余额', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      final txn = (await db.txnDao.allActive()).singleWhere(
        (t) => t.occurredAt == demoOccurredAtMs('2026-11-12 20:34:20'),
      );
      await _pumpPage(tester, PixTxnDetailPage(txnId: txn.id), db);

      expect(find.text('交易详情'), findsOneWidget);
      expect(find.text('智新控制系统有限公司'), findsOneWidget);
      expect(find.text('1500 **** **** 4307'), findsOneWidget);
      expect(find.text('平安银行'), findsOneWidget);
      expect(find.text('8720802611126608776434'), findsOneWidget);
      expect(find.text('2026-11-12 20:34:20'), findsOneWidget);
      expect(find.text('工资'), findsWidgets);
      expect(find.text('—'), findsNothing);
      expect(find.textContaining('余额'), findsNothing);
    });

    testWidgets('转账详情（11-13 张园园）：银行/卡号/流水号/银联指令号齐全', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      final txn = (await db.txnDao.allActive()).singleWhere(
        (t) => t.occurredAt == demoOccurredAtMs('2026-11-13 21:47'),
      );
      await _pumpPage(tester, PixTransferDetailPage(txnId: txn.id), db);

      expect(find.text('转账交易详情'), findsOneWidget);
      expect(find.text('张园园'), findsOneWidget);
      expect(find.textContaining('交通银行'), findsOneWidget);
      expect(find.textContaining('6222620610030430920'), findsOneWidget);
      expect(find.text('2611131160000000473458938080526'), findsOneWidget);
      // 银联指令号在字段表最下面，滚下去再看。
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('601847515026882943766'), findsOneWidget);
      expect(find.text('—'), findsNothing);
      expect(find.textContaining('余额'), findsNothing);
    });

    testWidgets('转账记录：只有转给-户名-银行，没有转给家人', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixTransfersPage(), db);

      expect(find.text('转账记录'), findsOneWidget);
      expect(find.text('转给-张园园-交通银行'), findsWidgets);
      expect(find.textContaining('转给家人'), findsNothing);
    });
  });
}
