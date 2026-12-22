import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/app.dart';

/// 在 Tab 栏内按文字定位控件，避免与页面标题同名冲突。
Finder tabText(String label) => find.descendant(
      of: find.byType(CupertinoTabBar),
      matching: find.text(label),
    );

void main() {
  testWidgets('应用壳渲染三个 Tab 且可进入导入中心', (tester) async {
    await tester.pumpWidget(const FmApp());
    await tester.pumpAndSettle();

    expect(tabText('首页'), findsOneWidget);
    expect(tabText('信用卡'), findsOneWidget);
    expect(tabText('我的'), findsOneWidget);

    await tester.tap(tabText('我的'));
    await tester.pumpAndSettle();
    expect(find.text('导入中心'), findsOneWidget);

    await tester.tap(find.text('导入中心'));
    await tester.pumpAndSettle();
    expect(find.text('导入中心'), findsWidgets);
  });
}
