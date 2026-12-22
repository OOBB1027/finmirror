import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/app.dart';

/// 六大模块冒烟：每个模块至少一条可导航、可渲染的用例。
Finder tabText(String label) => find.descendant(
      of: find.byType(CupertinoTabBar),
      matching: find.text(label),
    );

Future<void> openMine(WidgetTester tester) async {
  await tester.pumpWidget(const FmApp());
  await tester.pumpAndSettle();
  await tester.tap(tabText('我的'));
  await tester.pumpAndSettle();
}

Future<void> openFromMine(WidgetTester tester, String label) async {
  await openMine(tester);
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    // 冒烟测试每个用例都新建 ProviderScope；数据库实例互不共享。
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets('M1 首页资产总览渲染', (tester) async {
    await tester.pumpWidget(const FmApp());
    await tester.pumpAndSettle();
    expect(find.text('深圳'), findsOneWidget);
    expect(tabText('首页'), findsOneWidget);
  });

  testWidgets('M2 账户与卡片可进入', (tester) async {
    await openFromMine(tester, '账户卡片');
    expect(find.text('我的银行卡'), findsWidgets);
  });

  testWidgets('M3 流水明细可进入', (tester) async {
    await openFromMine(tester, '流水明细');
    expect(find.text('交易明细'), findsOneWidget);
  });

  testWidgets('M4 收支统计可进入', (tester) async {
    await openFromMine(tester, '收支统计');
    expect(find.text('收支统计'), findsWidgets);
  });

  testWidgets('M5 导入中心可进入', (tester) async {
    await openFromMine(tester, '导入中心');
    expect(find.text('选择文件'), findsOneWidget);
  });

  testWidgets('M6 我的与设置可进入', (tester) async {
    await openMine(tester);
    expect(find.text('本地账户'), findsOneWidget);
    expect(find.text('我的应用'), findsWidgets);
    await tester.tap(find.text('隐私设置').first);
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsOneWidget);
    expect(find.text('隐私模式'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('清空本地数据'), findsOneWidget);
  });
}
