// 2026-12-22 新增底部 Tab「财富 / 信用卡 / 贷款」页面（按 01_PingAn 截图 06~11 补齐）
// 与统一未开发提示「存储空间不够，请释放手机空间」的回归。
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/features/credit/pix_credit_page.dart';
import 'package:finmirror/features/loan/pix_loan_page.dart';
import 'package:finmirror/features/wealth/pix_wealth_page.dart';
import 'package:finmirror/router/fm_router.dart';
import 'package:finmirror/router/pix_app_shell.dart';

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

Future<void> _pump(WidgetTester tester, Widget page, AppDatabase db) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(onGenerateRoute: FmRoutes.onGenerateRoute, home: page),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('财富页（06/07 截图）核心版块齐全，点击搜索提示统一文案', (tester) async {
    _setPhoneSurface(tester);
    final db = await _seedDb();
    addTearDown(db.close);
    await _pump(tester, const PixWealthPage(), db);
    for (final text in [
      '把握纯债配置机遇',
      '我的资产(元)',
      '金橙福利社',
      '财富精选',
      '活钱管理',
      '稳健优选',
    ]) {
      expect(find.textContaining(text), findsWidgets, reason: text);
    }
    await tester.tap(find.text('搜索').first);
    await tester.pump();
    expect(find.text('存储空间不够，请释放手机空间'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('信用卡页（08/09 截图）核心版块齐全，未开发按钮给统一提示', (tester) async {
    _setPhoneSurface(tester);
    final db = await _seedDb();
    addTearDown(db.close);
    await _pump(tester, const PixCreditPage(), db);
    for (final text in [
      '平安京东JOY联名卡',
      '领取新户福利',
      '办卡进度',
      '卡片激活',
      '卡片绑定',
      '岁岁平安骏马卡',
      '爱宠平安金卡',
    ]) {
      expect(find.textContaining(text), findsWidgets, reason: text);
    }
    await tester.tap(find.text('办卡进度'));
    await tester.pump();
    expect(find.text('存储空间不够，请释放手机空间'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('贷款页（11 四张截图拼接）核心版块齐全，未开发按钮给统一提示', (tester) async {
    _setPhoneSurface(tester);
    final db = await _seedDb();
    addTearDown(db.close);
    await _pump(tester, const PixLoanPage(), db);
    for (final text in [
      '专属福利',
      '贷款优选',
      '贷款工具',
      '贷款精选',
      '汽车贷款',
      '贷款攻略',
      '橙e贷',
      '橙业贷',
    ]) {
      expect(find.textContaining(text), findsWidgets, reason: text);
    }
    await tester.tap(find.text('立即申请').first);
    await tester.pump();
    expect(find.text('存储空间不够，请释放手机空间'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('五 Tab 壳切换：财富/信用卡/贷款不再是占位页', (tester) async {
    _setPhoneSurface(tester);
    final db = await _seedDb();
    addTearDown(db.close);
    await _pump(tester, const PixAppShell(), db);
    expect(find.textContaining('本页截图未提供'), findsNothing);
    expect(find.text('账户总览'), findsWidgets);
    await tester.tap(find.text('财富'));
    await tester.pumpAndSettle();
    expect(find.textContaining('金橙福利社'), findsWidgets);
    await tester.tap(find.text('信用卡').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('平安京东JOY联名卡'), findsWidgets);
    await tester.tap(find.text('贷款'));
    await tester.pumpAndSettle();
    expect(find.textContaining('专属福利'), findsWidgets);
    await tester.tap(find.text('首页'));
    await tester.pumpAndSettle();
    expect(find.text('账户总览'), findsWidgets);
  });
}
