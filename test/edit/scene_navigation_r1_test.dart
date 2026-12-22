// 修复轮 r1 专用：四个场景导航链 + 口令门禁触发面的 widget 级回归。
// 用内存库（不碰 finmirror.sqlite），pump 各页（均无 asset 贴图，可稳定 pump），
// 断言「点击→目标页出现」与「无口令时金额编辑入口引导到设置页」。
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/features/accounts/pix_overview_page.dart';
import 'package:finmirror/features/ledger/pix_ledger_page.dart';
import 'package:finmirror/features/profile/pix_mine_page.dart';
import 'package:finmirror/features/profile/pix_orders_page.dart';
import 'package:finmirror/features/transactions/pix_transfers_page.dart';
import 'package:finmirror/router/fm_router.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.categoryDao.listAll();
    await db.accountDao.upsert(
      AccountTableCompanion.insert(
        id: 'a1',
        name: '平安储蓄卡',
        type: 'debit',
        numberMasked: const Value('**** 4468'),
        balanceMinor: const Value(458087),
        createdAt: 0,
        updatedAt: 0,
      ),
    );
    Future<void> txn(
      String id,
      int amount,
      int day,
      int bal, {
      String dir = 'expense',
      String? cp,
      String? note,
    }) {
      final occurred = DateTime(2026, 11, day, 12, 0).millisecondsSinceEpoch;
      return db.txnDao.insertOne(
        TxnTableCompanion.insert(
          id: id,
          accountId: 'a1',
          occurredAt: occurred,
          amountMinor: amount,
          direction: dir,
          counterparty: Value(cp),
          note: Value(note),
          balanceAfterMinor: Value(bal),
          source: 'import',
          fingerprint: 'fp-$id',
          createdAt: 0,
          updatedAt: 0,
        ),
      );
    }

    // 场景03 转账记录用（最近一年窗口内）。
    await txn(
      't-transfer',
      -1100000,
      13,
      348087,
      dir: 'transfer',
      cp: '转给-张园园-交通银行6222',
      note: '转账',
    );
    // 场景01 明细行（支出）。
    await txn('t-expense', -1246, 14, 346841, cp: '网银在线-牛肉面', note: '餐饮美食');
  });

  tearDown(() => db.close());

  void setSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 2622);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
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

  group('场景02 账户总览', () {
    testWidgets('非占位骨架；深蓝卡/持有资产/信用卡/贷款都在；「转账」进转账记录页', (tester) async {
      setSurface(tester);
      await pumpPage(tester, const PixOverviewPage());
      expect(find.text('账户总览 · 待实现'), findsNothing);
      expect(find.text('我的资产(元)'), findsOneWidget);
      expect(find.text('持有资产'), findsOneWidget);
      expect(find.text('信用卡'), findsOneWidget);
      expect(find.text('贷款'), findsOneWidget);
      await tester.tap(find.text('转账').first);
      await tester.pumpAndSettle();
      expect(find.text('转账记录'), findsWidgets);
    });

    testWidgets('「明细」进收支账本', (tester) async {
      setSurface(tester);
      await pumpPage(tester, const PixOverviewPage());
      await tester.tap(find.text('明细'));
      await tester.pumpAndSettle();
      expect(find.text('收支账本'), findsOneWidget);
    });
  });

  group('场景03 转账记录与详情', () {
    testWidgets('月分组列表有点行→转账详情（再转一笔/微信通知收款人）', (tester) async {
      setSurface(tester);
      await pumpPage(tester, const PixTransfersPage());
      expect(find.text('转账记录 · 待实现'), findsNothing);
      expect(find.text('2026年11月'), findsOneWidget);
      await tester.tap(find.textContaining('转给-张园园').first);
      await tester.pumpAndSettle();
      expect(find.text('再转一笔'), findsOneWidget);
      expect(find.text('微信通知收款人'), findsOneWidget);
      expect(find.text('收款人'), findsOneWidget);
      expect(find.text('银联指令号'), findsOneWidget);
    });
  });

  group('场景01 账本行手势', () {
    testWidgets('点明细行 → 交易详情页', (tester) async {
      setSurface(tester);
      await pumpPage(tester, const PixLedgerPage());
      await tester.tap(find.textContaining('网银在线-牛肉面').first);
      await tester.pumpAndSettle();
      expect(find.text('交易详情'), findsWidgets);
      expect(find.text('查看往来交易'), findsOneWidget);
      expect(find.text('交易查询指引'), findsOneWidget);
    });

    testWidgets('双指长按明细行且无口令 → 引导到设置口令页', (tester) async {
      setSurface(tester);
      await pumpPage(tester, const PixLedgerPage());
      final center = tester.getCenter(find.textContaining('网银在线-牛肉面').first);
      final g1 = await tester.startGesture(center - const Offset(12, 0));
      final g2 = await tester.startGesture(center + const Offset(12, 0));
      await tester.pump(const Duration(milliseconds: 600));
      await g1.up();
      await g2.up();
      await tester.pumpAndSettle();
      // 无口令：requestAmountEditUnlock 跳 /edit-pin-setup。
      expect(find.text('设置编辑口令'), findsOneWidget);
    });

    testWidgets('单指长按明细行不触发金额编辑门禁（双指长按才是触发面）', (tester) async {
      setSurface(tester);
      await pumpPage(tester, const PixLedgerPage());
      await tester.longPress(find.textContaining('网银在线-牛肉面').first);
      await tester.pumpAndSettle();
      expect(find.text('设置编辑口令'), findsNothing);
      expect(find.text('交易详情'), findsNothing);
    });

    testWidgets('FAB 记账无口令 → 引导到设置口令页', (tester) async {
      setSurface(tester);
      await pumpPage(tester, const PixLedgerPage());
      await tester.tap(find.text('记账'));
      await tester.pumpAndSettle();
      expect(find.text('设置编辑口令'), findsOneWidget);
    });

    testWidgets('chips 增加网购/餐饮且可滑动；银行卡▾ 出菜单', (tester) async {
      setSurface(tester);
      await pumpPage(tester, const PixLedgerPage());
      // chips 行横向可滑（评审 r1 P6：仅4个不可滑 → 现在6个+可滑）。
      expect(
        find.descendant(
          of: find.byType(PixLedgerPage),
          matching: find.byWidgetPredicate(
            (w) =>
                w is SingleChildScrollView &&
                w.scrollDirection == Axis.horizontal,
          ),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('银行卡'));
      await tester.pumpAndSettle();
      expect(find.text('全部银行卡'), findsOneWidget);
      expect(find.text('全部储蓄卡'), findsOneWidget);
      expect(find.text('平安储蓄卡(4468)'), findsOneWidget);
      expect(find.text('手工记账'), findsOneWidget);
      await tester.tap(find.text('筛选'));
      await tester.pumpAndSettle();
      expect(find.text('常用筛选'), findsOneWidget);
      expect(find.text('金额区间'), findsOneWidget);
      expect(find.text('重置'), findsOneWidget);
      expect(find.text('确定'), findsOneWidget);
      // 面板不是半死文字：分组标题 + 真实分类 pill 可见（DB 分类渲染）。
      expect(find.text('支出'), findsWidgets);
      expect(find.text('收入'), findsWidgets);
      expect(find.text('其他'), findsWidgets);
      for (final cat in ['餐饮', '购物', '交通', '工资', '退款', '转账', '投资']) {
        expect(find.text(cat), findsWidgets, reason: '分类 pill: $cat');
      }
    });
  });

  group('横切：口令门禁可达性（壳内入口）', () {
    testWidgets('我的页「设置」行 → 设置页（含金额编辑口令/导入中心）', (tester) async {
      setSurface(tester);
      await pumpPage(tester, const PixMinePage());
      final settingsRow = find.text('设置');
      await tester.scrollUntilVisible(
        settingsRow.first,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(settingsRow.first);
      await tester.pumpAndSettle();
      expect(find.text('导入中心'), findsOneWidget);
      // 金额编辑口令行在设置页底部，需滚动定位（与 M6 冒烟同法）。
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('金额编辑口令'), findsOneWidget);
    });
  });

  group('场景04 我的订单', () {
    testWidgets('五 Tab + 搜索框 + 望远镜空态文案', (tester) async {
      setSurface(tester);
      await pumpPage(tester, const PixOrdersPage());
      expect(find.text('我的订单 · 待实现'), findsNothing);
      for (final tab in ['全部', '进行中', '已完成', '已取消', '退换售后']) {
        expect(find.text(tab), findsWidgets, reason: tab);
      }
      expect(find.text('搜索我的订单'), findsOneWidget);
      expect(find.text('暂无订单'), findsOneWidget);
      expect(find.text('点击查看历史订单或通过筛选查看 ∨'), findsOneWidget);
      // Tab 可切换（点「已完成」不报错，空态保持）。
      await tester.tap(find.text('已完成').last);
      await tester.pumpAndSettle();
      expect(find.text('暂无订单'), findsOneWidget);
    });
  });

  test('路由表登记场景路由（pixShell 壳内可达）', () {
    for (final r in [
      '/pix-overview',
      '/pix-transfers',
      '/pix-orders',
      '/pix-ledger',
      '/settings',
      '/import',
      '/edit-pin-setup',
      '/edit-pin-verify',
    ]) {
      expect(
        FmRoutes.onGenerateRoute(RouteSettings(name: r)),
        isNotNull,
        reason: r,
      );
    }
    expect(
      FmRoutes.onGenerateRoute(
        const RouteSettings(
          name: '/pix-transfer-detail',
          arguments: 't-transfer',
        ),
      ),
      isNotNull,
    );
    expect(
      FmRoutes.onGenerateRoute(
        const RouteSettings(name: '/pix-txn-detail', arguments: 't-expense'),
      ),
      isNotNull,
    );
  });
}
