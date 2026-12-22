// 2026-12-22 用户反馈三项 UI 修复的回归：
// 1) 首页底部「梳」状竖字 = TabBar 激活胶囊溢出（OVERFLOWED BY 6.9 PIXELS）；
// 2) 总资产页贴图里的「投资订单」等入口点了没反应、返回箭头点不动；
// 3) 金额编辑触发面改双指长按。
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/features/accounts/pix_assets_page.dart';
import 'package:finmirror/features/home/pix_home_page.dart';
import 'package:finmirror/router/fm_router.dart';
import 'package:finmirror/shared/widgets/pix_tab_bar.dart';
import 'package:finmirror/shared/widgets/two_finger_long_press.dart';

void _setPhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2349); // 360 x 783 @3x
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<AppDatabase> _seedDb() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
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
  return db;
}

void main() {
  group('TabBar 激活胶囊在 360 宽下不溢出', () {
    const labels = ['首页', '财富', '信用卡', '贷款', '我的'];
    for (var i = 0; i < labels.length; i++) {
      testWidgets('激活「${labels[i]}」无 RenderFlex 溢出', (tester) async {
        _setPhoneSurface(tester);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              bottomNavigationBar: PixTabBar(
                labels: labels,
                currentIndex: i,
                onTap: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('首页', () {
    testWidgets('360 宽渲染不溢出；点「办信用卡」有提示而非无反应', (tester) async {
      _setPhoneSurface(tester);
      final db = await _seedDb();
      addTearDown(db.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(home: PixHomePage()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('办信用卡'));
      await tester.pump();
      expect(find.text('存储空间不够，请释放手机空间'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('首页宫格「收支明细」进账本页', (tester) async {
      _setPhoneSurface(tester);
      final db = await _seedDb();
      addTearDown(db.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(
            onGenerateRoute: FmRoutes.onGenerateRoute,
            home: PixHomePage(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(find.text('收支明细'), 120);
      await tester.tap(find.text('收支明细'));
      await tester.pumpAndSettle();
      expect(find.text('收支账本'), findsOneWidget);
    });
  });

  group('总资产页贴图热区', () {
    testWidgets('「投资订单」点击有提示；返回箭头可逐步返回', (tester) async {
      _setPhoneSurface(tester);
      final db = await _seedDb();
      addTearDown(db.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            onGenerateRoute: FmRoutes.onGenerateRoute,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/pix-assets'),
                    child: const Text('host-entry'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('host-entry'));
      await tester.pumpAndSettle();
      expect(find.byType(PixAssetsPage), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('pix-assets-entry-投资订单')));
      await tester.pump();
      expect(find.text('存储空间不够，请释放手机空间'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('pix-assets-back')));
      await tester.pumpAndSettle();
      expect(find.byType(PixAssetsPage), findsNothing);
      expect(find.text('host-entry'), findsOneWidget);
    });
  });

  group('TwoFingerLongPress', () {
    testWidgets('单击→onTap；单指长按→不触发；双指长按→触发；双指移动→取消', (tester) async {
      var taps = 0;
      var triggers = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: TwoFingerLongPress(
                onTap: () => taps++,
                onTwoFingerLongPress: () => triggers++,
                child: const SizedBox(width: 160, height: 80),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TwoFingerLongPress));
      expect(taps, 1);
      expect(triggers, 0);

      await tester.longPress(find.byType(TwoFingerLongPress));
      await tester.pump(const Duration(milliseconds: 100));
      expect(taps, 1);
      expect(triggers, 0);

      final center = tester.getCenter(find.byType(TwoFingerLongPress));
      final g1 = await tester.startGesture(center - const Offset(12, 0));
      final g2 = await tester.startGesture(center + const Offset(12, 0));
      await tester.pump(const Duration(milliseconds: 600));
      expect(triggers, 1);
      await g1.up();
      await g2.up();
      await tester.pump();
      expect(taps, 1); // 双指触发后抬起不应再触发单击

      final g3 = await tester.startGesture(center - const Offset(12, 0));
      final g4 = await tester.startGesture(center + const Offset(12, 0));
      await tester.pump(const Duration(milliseconds: 100));
      await g3.moveBy(const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 600));
      expect(triggers, 1); // 移动超阈值取消
      await g3.up();
      await g4.up();
      await tester.pump();
    });
  });
}
