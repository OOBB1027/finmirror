import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/money.dart';
import 'package:finmirror/core/sha256.dart';
import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/import/import_service.dart';
import 'package:finmirror/data/import/import_worker.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/features/accounts/account_edit_page.dart';
import 'package:finmirror/features/home/home_page.dart';
import 'package:finmirror/features/home/home_widgets.dart';
import 'package:finmirror/features/import_center/import_parsing_view.dart';
import 'package:finmirror/features/transactions/transactions_page.dart';
import 'package:finmirror/router/fm_router.dart';
import 'package:finmirror/shared/widgets/fm_amount_text.dart';
import 'package:finmirror/shared/widgets/fm_clear_data.dart';
import 'package:finmirror/shared/widgets/fm_section_header.dart';
import 'package:finmirror/theme/fm_theme.dart';

const String _csvSample = '''
交易时间,交易类型,收支方向,金额,账户号,账户名称,对方户名,对方账号,备注,分类,币种,余额
2026-11-03 08:10:00,消费,支出,12.00,6222021234567890,平安银行储蓄卡,瑞幸咖啡,,早餐,餐饮,CNY,11988.00
2026-11-03 12:30:00,消费,支出,35.60,6222021234567890,平安银行储蓄卡,全家便利店,,午餐,餐饮,CNY,11952.40
''';

Uint8List _csvBytes() => Uint8List.fromList(utf8.encode(_csvSample));

void _setSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// 记录命名路由压栈，避免真实详情页的异步加载影响断言。
class _RouteRecorder extends NavigatorObserver {
  final List<Route<dynamic>> pushed = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}

Future<Account> _seedAccount(
  AppDatabase db, {
  required String id,
  required String name,
  required String type,
  int balanceMinor = 0,
  int? creditLimitMinor,
  int? availableMinor,
  int? billDay,
  int? repayDay,
  String? numberMasked,
  String? numberHash,
}) async {
  await db.accountDao.upsert(
    AccountTableCompanion.insert(
      id: id,
      name: name,
      type: type,
      balanceMinor: Value(balanceMinor),
      creditLimitMinor: Value(creditLimitMinor),
      availableMinor: Value(availableMinor),
      billDay: Value(billDay),
      repayDay: Value(repayDay),
      numberMasked: Value(numberMasked),
      numberHash: Value(numberHash),
      createdAt: 1,
      updatedAt: 1,
    ),
  );
  return (await (db.select(db.accountTable)
            ..where((t) => t.id.equals(id)))
          .getSingle());
}

void main() {
  late AppDatabase db;

  setUp(() {
    FmAmountVisibility.hidden.value = false;
    FmAmountVisibility.privacyLocked.value = false;
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Widget wrap(
    Widget child, {
    List<NavigatorObserver> observers = const [],
    Route<dynamic>? Function(RouteSettings settings)? onGenerateRoute,
  }) {
    return ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: FmTheme.light(),
        onGenerateRoute: onGenerateRoute ?? FmRoutes.onGenerateRoute,
        navigatorObservers: observers,
        home: child,
      ),
    );
  }

  group('BUG-01 汇总金额显隐', () {
    testWidgets('流水日汇总与 FmSummaryBar 均遵循全局显隐', (tester) async {
      // FmSummaryBar
      await tester.pumpWidget(
        wrap(
          const Scaffold(
            body: FmSummaryBar(incomeMinor: 120000, expenseMinor: 4760),
          ),
        ),
      );
      expect(find.text('¥1,200.00'), findsOneWidget);
      expect(find.text('¥47.60'), findsOneWidget);

      FmAmountVisibility.setHidden(true);
      await tester.pump();
      expect(find.text(amountHiddenPlaceholder), findsNWidgets(2));

      // 流水页日分组头
      await db.categoryDao.listAll();
      final service = ImportService(db);
      final analysis = await service.analyze(
        bytes: _csvBytes(),
        fileName: 'hidden.csv',
      );
      await service.commit(analysis);

      await tester.pumpWidget(wrap(const TransactionsPage()));
      await tester.pumpAndSettle();
      expect(
        find.text(
          '收入 $amountHiddenPlaceholder  支出 $amountHiddenPlaceholder',
        ),
        findsWidgets,
      );
    });
  });

  group('BUG-04 信用卡三态', () {
    Future<Account> debit() => _seedAccount(
          db,
          id: 'debit',
          name: '平安银行储蓄卡',
          type: 'debit',
          balanceMinor: 100000,
        );

    Future<void> pumpPanel(
      WidgetTester tester, {
      Account? credit,
      void Function(String action)? onAction,
      void Function(Account account)? onOpenAccount,
    }) async {
      _setSurface(tester);
      final debitAccount = await debit();
      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: Center(
              child: FmDualCardArea(
                debitAccount: debitAccount,
                creditAccount: credit,
                onOpenAccount: onOpenAccount ?? (_) {},
                onAction: onAction ?? (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('notBind：未绑定提示与立即绑定入口', (tester) async {
      await pumpPanel(tester);
      expect(find.text('还未添加银行卡'), findsOneWidget);
      expect(find.text('添加一张银行卡即可使用该服务'), findsOneWidget);
      expect(find.text('立即绑定'), findsOneWidget);
    });

    testWidgets('normal：本期账单 + 已还清/未还款 + 账单日还款日', (tester) async {
      var tapped = '';
      final credit = await _seedAccount(
        db,
        id: 'credit',
        name: '平安银行信用卡',
        type: 'credit',
        balanceMinor: -400000,
        creditLimitMinor: 1000000,
        availableMinor: 600000,
        billDay: 5,
        repayDay: 28,
      );
      await pumpPanel(tester, credit: credit, onAction: (a) => tapped = a);
      expect(find.text('本期账单'), findsOneWidget);
      expect(find.text('未还款'), findsOneWidget);
      expect(find.text(formatMinor(400000)), findsOneWidget);
      expect(find.text('账单日 5  还款日 28'), findsOneWidget);
      await tester.tap(find.text('本期账单'));
      await tester.pump();
      expect(tapped, '查看账单');
    });

    testWidgets('notPay：已过还款日 + 还款入口', (tester) async {
      var tapped = '';
      final now = DateTime.now();
      final repayDay = now.day > 1 ? now.day - 1 : 0;
      final credit = await _seedAccount(
        db,
        id: 'credit-due',
        name: '平安银行信用卡',
        type: 'credit',
        balanceMinor: -200000,
        creditLimitMinor: 1000000,
        availableMinor: 800000,
        billDay: 30,
        repayDay: repayDay,
      );
      await pumpPanel(tester, credit: credit, onAction: (a) => tapped = a);
      expect(find.text('已过还款日'), findsOneWidget);
      expect(find.text('还款'), findsOneWidget);
      await tester.tap(find.text('已过还款日'));
      await tester.pump();
      expect(tapped, '还款');
    });
  });

  group('BUG-05 借记卡跳转账户详情', () {
    testWidgets('点击借记卡进入 /accounts/detail 而非账户列表', (tester) async {
      _setSurface(tester);
      final recorder = _RouteRecorder();
      await _seedAccount(
        db,
        id: 'debit-main',
        name: '平安银行储蓄卡',
        type: 'debit',
        balanceMinor: 123400,
      );
      await tester.pumpWidget(
        wrap(
          const HomePage(),
          observers: [recorder],
          // 只验证跳转目标；账户详情页自身渲染由既有页面测试覆盖。
          onGenerateRoute: (settings) {
            if (settings.name == FmRoutes.accountDetail) {
              return CupertinoPageRoute<void>(
                settings: settings,
                builder: (_) => const Scaffold(
                  body: Center(child: Text('账户详情占位')),
                ),
              );
            }
            return FmRoutes.onGenerateRoute(settings);
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('借记卡'));
      await tester.pumpAndSettle();

      expect(find.text('账户详情占位'), findsOneWidget);
      final route = recorder.pushed.last;
      expect(route.settings.name, FmRoutes.accountDetail);
      expect(route.settings.arguments, 'debit-main');
    });
  });

  group('BUG-03 编辑账户保留卡号哈希', () {
    testWidgets('未改动卡号时 number_hash 不被掩码覆盖', (tester) async {
      const full = '6222021234567890';
      await _seedAccount(
        db,
        id: 'a1',
        name: '平安银行储蓄卡',
        type: 'debit',
        balanceMinor: 100000,
        numberMasked: '6222****7890',
        numberHash: sha256Hex(full),
      );

      await tester.pumpWidget(wrap(const AccountEditPage(accountId: 'a1')));
      await tester.pumpAndSettle();
      expect(find.text('编辑账户'), findsOneWidget);

      await tester.tap(find.text('保存'));
      await tester.pump();
      // 保存成功页会 maybePop；测试中页面留在原地并持续 loading 动画，
      // 不能用 pumpAndSettle 等待，改为推进真实异步让写库完成。
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();

      final saved = (await (db.select(db.accountTable)
                ..where((t) => t.id.equals('a1')))
              .getSingle());
      expect(saved.numberHash, sha256Hex(full));
      expect(saved.numberMasked, '6222****7890');

      // 让 FmToast 的自动关闭计时器走完，避免遗留 pending timer。
      await tester.pump(const Duration(seconds: 3));
    });
  });

  group('BUG-81 清空本地数据二次确认', () {
    testWidgets('两步确认后才返回 true，首次取消返回 false', (tester) async {
      bool? result;
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => Center(
              child: CupertinoButton(
                onPressed: () async {
                  result = await confirmClearLocalData(context);
                },
                child: const Text('清空'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('清空'));
      await tester.pumpAndSettle();
      expect(find.text('清空本地数据'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(result, isFalse);

      await tester.tap(find.text('清空'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('继续'));
      await tester.pumpAndSettle();
      expect(find.text('请再次确认清空'), findsOneWidget);
      await tester.tap(find.text('清空').last);
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });
  });

  group('BUG-12 解析中遮罩', () {
    testWidgets('三计数器常显，超过 3 秒才显示百分比并可取消', (tester) async {
      var cancelled = false;
      final started = DateTime.now().subtract(const Duration(seconds: 4));
      await tester.pumpWidget(
        wrap(
          ImportParsingView(
            startedAt: started,
            progress: const ImportProgress(
              read: 5,
              ok: 4,
              failed: 1,
              skipped: 0,
              total: 10,
            ),
            onCancel: () => cancelled = true,
          ),
        ),
      );
      expect(find.text('正在解析文件...'), findsOneWidget);
      expect(find.text('已读取行'), findsOneWidget);
      expect(find.text('有效行'), findsOneWidget);
      expect(find.text('异常行'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);

      await tester.tap(find.text('取消'));
      await tester.pump();
      expect(cancelled, isTrue);

      // 释放周期计时器
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
