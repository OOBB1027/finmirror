import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/data/repository.dart';
import 'package:finmirror/features/edit/edit_pin_service.dart';
import 'package:finmirror/features/edit/edit_pin_setup_page.dart';
import 'package:finmirror/features/edit/edit_pin_verify_page.dart';

/// 口令门禁（SCENARIOS-SPEC §三）：无口令引导设置；口令错 5 次锁定；
/// 错口令进不了编辑。Service 层 + requestAmountEditUnlock 门禁函数各测。
void main() {
  late AppDatabase db;
  late FmRepository repo;
  late EditPinService svc;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = FmRepository(db);
    await db.categoryDao.listAll();
    svc = EditPinService(repo);
  });

  tearDown(() => db.close());

  Future<Map<String, String>> settings() => repo.settings();

  group('EditPinService', () {
    test('初始无口令；setPin 后 hasPin 为真且只存加盐哈希', () async {
      expect(await svc.hasPin(), isFalse);
      await svc.setPin('246810');
      expect(await svc.hasPin(), isTrue);
      final s = await settings();
      // 明文不落库，只存 sha256 哈希与盐。
      expect(s[EditPinKeys.hash], isNotNull);
      expect(s[EditPinKeys.hash], isNot(contains('246810')));
      expect(s[EditPinKeys.salt]!.isNotEmpty, isTrue);
    });

    test('口令正确通过并清零计数；口令错误累计', () async {
      await svc.setPin('13579');
      expect(await svc.verify('13579'), isTrue);
      expect(await svc.verify('000000'), isFalse);
      final s = await settings();
      expect(s[EditPinKeys.failCount], '1');
      expect(await svc.verify('13579'), isTrue);
      expect((await settings())[EditPinKeys.failCount], '0');
    });

    test('错 5 次锁定：锁定期内正确口令也拒绝', () async {
      await svc.setPin('13579');
      for (var i = 0; i < 5; i++) {
        expect(await svc.verify('000000'), isFalse, reason: '第 ${i + 1} 次');
      }
      final s = await settings();
      final lockUntil = int.parse(s[EditPinKeys.lockUntil]!);
      expect(lockUntil > DateTime.now().millisecondsSinceEpoch, isTrue);
      // 锁定期间即使口令正确也进不去（编辑页不可达）。
      expect(await svc.verify('13579'), isFalse);
    });
  });

  group('requestAmountEditUnlock（门禁函数）', () {
    Widget harness() => ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            routes: {
              '/edit-pin-setup': (_) => const EditPinSetupPage(),
              '/edit-pin-verify': (_) => const EditPinVerifyPage(),
            },
            home: const _GateButton(),
          ),
        );

    testWidgets('无口令 → 引导到口令设置页，返回 false', (tester) async {
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      await tester.tap(find.text('进入编辑'));
      await tester.pumpAndSettle();
      // 引导到口令设置页；门禁返回要等设置页关闭。
      expect(find.text('设置编辑口令'), findsOneWidget);
      expect(find.text('GATE:false'), findsNothing);
      // 设置页用的是自定义返回箭头（非 Cupertino 返回钮），直接点它。
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pumpAndSettle();
      expect(find.text('GATE:false'), findsOneWidget);
    });

    testWidgets('有口令：进 6 位数字键盘页；口令错不进编辑（页面留在原地）',
        (tester) async {
      await svc.setPin('13579');
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      await tester.tap(find.text('进入编辑'));
      await tester.pumpAndSettle();
      // 契约 §三.1 / §六·补.4：数字键盘页，不再是文本框对话框。
      expect(find.text('验证编辑口令'), findsOneWidget);
      expect(find.byType(CupertinoTextField), findsNothing);
      expect(find.byType(EditPinVerifyPage), findsOneWidget);

      // 连续错 4 次：键盘页仍在、错误提示、未进入编辑页。
      for (var i = 0; i < 4; i++) {
        await typePin(tester, '000000');
        await tester.tap(find.text('验证'));
        await tester.pumpAndSettle();
      }
      expect(find.text('口令错误，请重试'), findsOneWidget);
      expect(find.text('设置编辑口令'), findsNothing);

      // 取消后返回 false，仍未进入编辑。
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(find.text('GATE:false'), findsOneWidget);
      expect(find.text('设置编辑口令'), findsNothing);
    });

    testWidgets('有口令：口令正确 → 返回 true（可进入编辑）', (tester) async {
      await svc.setPin('13579');
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      await tester.tap(find.text('进入编辑'));
      await tester.pumpAndSettle();
      await typePin(tester, '13579');
      await tester.tap(find.text('验证'));
      await tester.pumpAndSettle();
      expect(find.text('GATE:true'), findsOneWidget);
    });

    testWidgets('错 5 次后锁定：第 5 次起正确口令也进不去', (tester) async {
      await svc.setPin('13579');
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      await tester.tap(find.text('进入编辑'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await typePin(tester, '000000');
        await tester.tap(find.text('验证'));
        await tester.pumpAndSettle();
      }
      // 已锁定：即便输入正确口令也失败。
      await typePin(tester, '13579');
      await tester.tap(find.text('验证'));
      await tester.pumpAndSettle();
      expect(find.text('口令错误，请重试'), findsOneWidget);
      expect(find.text('设置编辑口令'), findsNothing);
      final s = await settings();
      expect(int.parse(s[EditPinKeys.lockUntil]!) >
          DateTime.now().millisecondsSinceEpoch, isTrue);
    });
  });
}

/// 在数字键盘页按顺序点击口令数字（每个数字只有一个键）。
Future<void> typePin(WidgetTester tester, String pin) async {
  for (final d in pin.split('')) {
    await tester.tap(find.text(d));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

class _GateButton extends ConsumerStatefulWidget {
  const _GateButton();

  @override
  ConsumerState<_GateButton> createState() => _GateButtonState();
}

class _GateButtonState extends ConsumerState<_GateButton> {
  bool? _result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TextButton(
            onPressed: () async {
              final ok = await requestAmountEditUnlock(context, ref);
              if (mounted) setState(() => _result = ok);
            },
            child: const Text('进入编辑'),
          ),
          if (_result != null) Text('GATE:$_result'),
        ],
      ),
    );
  }
}
