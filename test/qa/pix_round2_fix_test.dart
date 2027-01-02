// 2027-01-01 李赛第 2 轮反馈回归（R2）：
// 1) 金额统一 283.54：账户总览「我的资产」「可用余额」、总资产页贴图上的
//    「我的资产」「可用余额」、财富页、我的页全部同值（千分位），不再有旧值；
//    可用余额数字旁没有箭头、不能点击（点了不再跳「转账记录」）；
// 2) 转账详情金额旁没有「编辑」；转账记录默认「全部」，按年能选 2023~2026，
//    选 2023 能翻到 2023 年 1 月（每月 12 号 1 笔）；
// 3) 收支账本「还款」只查真实还款（repay），不显示转账；「收入」合计按 CSV
//    = ¥419,615.49；默认时间范围「最近一年」，合计默认只算最近一年。
// 2027-01-01 追加：资产金额改为 283.54；账本默认「最近一年」，时间面板加「全部」。
// 2027-01-02 追加（v5）：李赛给的近一年银行支出明细整进演示数据；
// 2027-01-02 v6：删掉跟李赛的 6 笔自转（建行 4 + 招行 2）→
//    最近一年 支出 ¥246,134.13、全量支出 ¥814,041.25；「还款」chip = 6 笔
//    真实还款 ¥3,554.85（不再为空）。
// 2027-01-02 v7：截图「补充一笔」2026-11-13 17:06:25 工资 +2,400.00 →
//    收入 最近一年 ¥217,937.95（筛「收入」¥217,925.49）、全量 ¥419,627.95
//    （筛「收入」¥419,615.49）；支出不变。
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/data/seed/demo_seed.dart';
import 'package:finmirror/features/accounts/pix_overview_page.dart';
import 'package:finmirror/features/ledger/pix_ledger_page.dart';
import 'package:finmirror/features/profile/pix_mine_page.dart';
import 'package:finmirror/features/transactions/pix_transfer_detail_page.dart';
import 'package:finmirror/features/transactions/pix_transfers_page.dart';
import 'package:finmirror/features/wealth/pix_wealth_page.dart';
import 'package:finmirror/router/fm_router.dart';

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
  group('金额统一 283.54', () {
    testWidgets('账户总览：我的资产/可用余额都是 283.54；可用余额无箭头、不能点', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixOverviewPage(), db);

      expect(
        tester.widget<Text>(find.byKey(const Key('pix-overview-asset-total'))).data,
        '283.54',
      );
      expect(
        tester
            .widget<Text>(
                find.byKey(const Key('pix-overview-available-balance')))
            .data,
        '283.54',
      );
      expect(find.text('5,566.29'), findsNothing);

      // 可用余额：标签行只有信息图标，没有箭头；数字本身没有挂任何点击。
      final labelRow = find
          .ancestor(of: find.text('可用余额'), matching: find.byType(Row))
          .first;
      expect(
        find.descendant(
            of: labelRow, matching: find.byIcon(Icons.chevron_right)),
        findsNothing,
      );
      expect(
        find.ancestor(
          of: find.byKey(const Key('pix-overview-available-balance')),
          matching: find.byType(GestureDetector),
        ),
        findsNothing,
      );

      // 点可用余额数字：留在总览，不跳「转账记录」（之前会跳）。
      await tester
          .tapAt(tester.getCenter(find.byKey(const Key('pix-overview-available-balance'))));
      await tester.pumpAndSettle();
      expect(find.text('账户总览'), findsOneWidget);
      expect(find.text('转账记录'), findsNothing);
    });

    testWidgets('总览点「我的资产」→ 总资产页：我的资产/可用余额还是 283.54', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixOverviewPage(), db);

      await tester.tap(find.byKey(const Key('pix-overview-asset-total')));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(find.byKey(const Key('pix-assets-hero-amount')))
            .data,
        '283.54',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const Key('pix-assets-hero-available')))
            .data,
        '283.54',
      );
      // 旧贴图里的 375.22 / 旧总资产值都不再出现。
      expect(find.text('375.22'), findsNothing);
      expect(find.text('5,566.29'), findsNothing);
    });

    testWidgets('财富页：我的资产卡 = 283.54', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixWealthPage(), db);

      expect(find.text('我的资产(元)'), findsOneWidget);
      expect(find.text('283.54'), findsWidgets);
      expect(find.text('5,566.29'), findsNothing);
    });

    testWidgets('我的页：金融账户卡 = 283.54', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixMinePage(), db);

      expect(find.text('283.54'), findsWidgets);
      expect(find.text('5,566.29'), findsNothing);
    });
  });

  group('转账详情/转账记录', () {
    testWidgets('转账详情：金额旁没有「编辑」字样', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      final txn = (await db.txnDao.allActive()).singleWhere(
        (t) => t.occurredAt == demoOccurredAtMs('2026-11-13 21:47'),
      );
      await _pumpPage(tester, PixTransferDetailPage(txnId: txn.id), db);

      expect(find.text('转账交易详情'), findsOneWidget);
      expect(find.text('-¥11,000.00'), findsOneWidget);
      expect(find.textContaining('编辑'), findsNothing);
    });

    testWidgets('转账详情：去掉「编辑」字样后，双指长按金额仍走口令门禁', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      final txn = (await db.txnDao.allActive()).singleWhere(
        (t) => t.occurredAt == demoOccurredAtMs('2026-11-13 21:47'),
      );
      await _pumpPage(tester, PixTransferDetailPage(txnId: txn.id), db);

      final center = tester.getCenter(find.text('-¥11,000.00'));
      final g1 = await tester.startGesture(center - const Offset(12, 0));
      final g2 = await tester.startGesture(center + const Offset(12, 0));
      await tester.pump(const Duration(milliseconds: 600));
      await g1.up();
      await g2.up();
      await tester.pumpAndSettle();
      // 演示库已有口令 → 进验证页（不是设置页）。
      expect(find.text('验证编辑口令'), findsOneWidget);
    });

    testWidgets('转账记录：默认全部；按年可选 2023~2026，能翻到 2023 年 1 月', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixTransfersPage(), db);

      // 默认时间筛选 = 全部：最新一组 2026 年 12 月直接可见，全是张园园。
      expect(find.text('全部'), findsOneWidget);
      expect(find.text('2026年12月'), findsOneWidget);
      expect(find.text('转给-张园园-交通银行'), findsWidgets);
      expect(find.textContaining('李赛'), findsNothing);
      expect(find.textContaining('转给家人'), findsNothing);

      // 时间面板 → 按年：2023/2024/2025/2026 都在选项里。
      await tester.tap(find.text('全部'));
      await tester.pumpAndSettle();
      expect(find.text('常用时间'), findsOneWidget);
      await tester.tap(find.text('按年▾'));
      await tester.pumpAndSettle();
      for (final y in ['2026年', '2025年', '2024年', '2023年']) {
        expect(find.text(y), findsOneWidget, reason: '年份选项 $y');
      }

      // 选 2023 年：列表只剩 2023 年的月分组，翻到底是 2023 年 1 月。
      await tester.tap(find.text('2023年'));
      await tester.pumpAndSettle();
      expect(find.text('2023年12月'), findsOneWidget);
      final list = find.byType(ListView).first;
      for (var i = 0;
          i < 15 && find.text('2023年1月').evaluate().isEmpty;
          i++) {
        await tester.drag(list, const Offset(0, -300));
        await tester.pumpAndSettle();
      }
      expect(find.text('2023年1月'), findsOneWidget);
      // 2023-01-12 19:07（每月 12 号一笔）16000 元。
      expect(find.text('01-12 19:07 转账'), findsWidgets);
      expect(find.text('-¥16,000.00'), findsWidgets);
      expect(find.text('转给-张园园-交通银行'), findsWidgets);

      // 自审整改 R1：选了 2023 年后再点「全部」，上限按当前时间重算，
      // 能回到最新的 2026 年 12 月（不会卡在 2023 年底）。
      await tester.tap(find.text('2023年'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('全部'));
      await tester.pumpAndSettle();
      expect(find.text('全部'), findsOneWidget);
      final back = find.byType(ListView).first;
      for (var i = 0;
          i < 20 && find.text('2026年12月').evaluate().isEmpty;
          i++) {
        await tester.drag(back, const Offset(0, 400));
        await tester.pumpAndSettle();
      }
      expect(find.text('2026年12月'), findsOneWidget);
    });

    testWidgets('转账记录：按月可选到 2023 年 1 月（不再只列今年 12 个月）', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixTransfersPage(), db);

      await tester.tap(find.text('全部'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('按月▾'));
      await tester.pumpAndSettle();
      // 月份面板从本月往回列：第一个是 2027年1月，往下能翻到 2023年1月。
      expect(find.text('2027年1月'), findsOneWidget);
      final sheetList = find.byType(ListView).last;
      for (var i = 0;
          i < 30 && find.text('2023年1月').evaluate().isEmpty;
          i++) {
        await tester.drag(sheetList, const Offset(0, -300));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('2023年1月'));
      await tester.pumpAndSettle();
      expect(find.text('2023年1月'), findsWidgets); // 筛选行标签 + 月分组标题
      expect(find.text('01-12 19:07 转账'), findsWidgets);
      expect(find.text('-¥16,000.00'), findsWidgets);
      expect(find.text('2023年12月'), findsNothing);
    });
  });

  group('收支账本', () {
    testWidgets('默认「最近一年」：合计只算近 12 个月；切「全部」看全量；「还款」有 6 笔真实还款', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixLedgerPage(), db);

      // 2027-01-01 李赛：总收入和总支出默认显示最近一年。默认时间范围 =
      // 最近一年（近 12 个月）；今天 2027-01-02 → 2026-01-02 ~ 2027-01-02，
      // 收入 217,937.95（工资 25 笔含 11-13 截图补充 2,400 + 报销 4 笔
      // 217,925.49 + 退款 12.46）、支出 246,134.13（银行支出明细 500 行）。
      expect(find.text('最近一年'), findsOneWidget);
      expect(find.text('收入 ¥217,937.95'), findsOneWidget);
      expect(find.text('支出 ¥246,134.13'), findsOneWidget);
      expect(find.textContaining('419,615.49'), findsNothing);
      expect(find.textContaining('814,041.25'), findsNothing);

      // 筛「收入」：只算最近一年 = 217,925.49（工资 + 报销；不含退款 12.46、
      // 不含转账）。
      await tester.tap(find.text('收入'));
      await tester.pumpAndSettle();
      expect(find.text('收入 ¥217,925.49'), findsOneWidget);
      expect(find.textContaining('419,615.49'), findsNothing);
      expect(find.text('报销'), findsWidgets);
      expect(find.text('转给-张园园-交通银行'), findsNothing);

      // 打开时间面板 → 点「全部」：回到全量（2023~2027），收入 419,615.49
      //（此时 chip 还是「收入」，支出 0）。
      await tester.tap(find.text('最近一年'));
      await tester.pumpAndSettle();
      expect(find.text('常用时间选择'), findsOneWidget);
      await tester.tap(find.text('全部').last);
      await tester.pumpAndSettle();
      expect(find.text('收入 ¥419,615.49'), findsOneWidget);

      // 切回「全部」chip：全量收入 419,627.95（含退款 12.46）/ 支出 814,041.25
      //（银行支出 246,134.13 + 2023~2025 张园园转账 564,950 + 2025 居家 2,957.12）。
      await tester.tap(find.text('全部').first); // chips 里的「全部」
      await tester.pumpAndSettle();
      expect(find.text('收入 ¥419,627.95'), findsOneWidget);
      expect(find.text('支出 ¥814,041.25'), findsOneWidget);

      // 时间面板 → 「最近一年」：回到最近一年口径。
      await tester.tap(find.text('全部').last); // 汇总标题上的「全部」
      await tester.pumpAndSettle();
      await tester.tap(find.text('最近一年'));
      await tester.pumpAndSettle();
      expect(find.text('最近一年'), findsOneWidget);
      expect(find.text('收入 ¥217,937.95'), findsOneWidget);
      expect(find.text('支出 ¥246,134.13'), findsOneWidget);

      // 筛「还款」：6 笔真实还款（支付宝还款 / 信贷待还款 / 抖音月付），
      // 支出 ¥3,554.85，列表照常显示，不再空、也不含转账记录。
      await tester.ensureVisible(find.text('还款'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('还款'));
      await tester.pumpAndSettle();
      expect(find.textContaining('没有合法数据'), findsNothing);
      expect(find.text('转给-张园园-交通银行'), findsNothing);
      expect(find.textContaining('收入 ¥0.00'), findsOneWidget);
      expect(find.textContaining('支出 ¥3,554.85'), findsOneWidget);
      expect(find.text('还款(储蓄卡4468)'), findsWidgets);
    });

    testWidgets('「餐饮」「网购」chip 能筛到演示分类的日常消费（自审整改 R1）', (tester) async {
      _phone(tester);
      final db = _seeded();
      addTearDown(db.close);
      await _pumpPage(tester, const PixLedgerPage(), db);

      await tester.ensureVisible(find.text('餐饮'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('餐饮'));
      await tester.pumpAndSettle();
      expect(find.textContaining('没有合法数据'), findsNothing);
      expect(find.text('餐饮美食(储蓄卡4468)'), findsWidgets);
      expect(find.textContaining('退款-'), findsNothing);

      await tester.ensureVisible(find.text('网购'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('网购'));
      await tester.pumpAndSettle();
      expect(find.textContaining('没有合法数据'), findsNothing);
      expect(find.text('网络购物(储蓄卡4468)'), findsWidgets);
    });
  });
}
