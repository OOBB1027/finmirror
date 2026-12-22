// FM-11 独立复测用例（QA 侧重新构造断言，不复用 FM-10 回归用例）。
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/encoding.dart';
import 'package:finmirror/core/money.dart';
import 'package:finmirror/core/periods.dart';
import 'package:finmirror/core/sha256.dart';
import 'package:finmirror/core/text_norm.dart';
import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/import/import_parser.dart';
import 'package:finmirror/data/import/import_service.dart';
import 'package:finmirror/data/import/import_temp_store.dart';
import 'package:finmirror/data/import/import_worker.dart';
import 'package:finmirror/data/import/row_mapper.dart';
import 'package:finmirror/data/models/import_models.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/data/repository.dart';
import 'package:finmirror/features/accounts/account_edit_page.dart';
import 'package:finmirror/features/home/home_page.dart';
import 'package:finmirror/features/home/home_widgets.dart';
import 'package:finmirror/features/settings/security_gate.dart';
import 'package:finmirror/features/transactions/transactions_page.dart';
import 'package:finmirror/router/fm_router.dart';
import 'package:finmirror/shared/widgets/fm_amount_text.dart';
import 'package:finmirror/shared/widgets/fm_clear_data.dart';
import 'package:finmirror/shared/widgets/fm_section_header.dart';
import 'package:finmirror/theme/fm_theme.dart';

const String _headers =
    '交易时间,交易类型,收支方向,金额,账户号,账户名称,对方户名,对方账号,备注,分类,币种,余额';

Uint8List _csv(List<String> rows) =>
    Uint8List.fromList(utf8.encode('$_headers\n${rows.join('\n')}\n'));

void _setSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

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
  String currency = 'CNY',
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
      currency: Value(currency),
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
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BUG-06 导入上限', () {
    test('20 MB 上限触发 TOO_LARGE', () {
      final bytes = Uint8List(ImportService.maxFileBytes + 1);
      expect(
        () => ImportService.buildStage(bytes: bytes, fileName: 'big.csv'),
        throwsA(
          isA<ImportParseException>()
              .having((e) => e.code, 'code', ImportErrorCode.tooLarge),
        ),
      );
    });

    test('200,000 行上限触发 TOO_MANY_ROWS', () {
      final buffer = StringBuffer('$_headers\n');
      for (var i = 0; i <= ImportService.maxRows; i++) {
        buffer.write('2026-11-01,消费,支出,1.00,1,卡片甲,,,备注,餐饮,CNY,0\n');
      }
      expect(
        () => ImportService.buildStage(
          bytes: Uint8List.fromList(utf8.encode(buffer.toString())),
          fileName: 'rows.csv',
        ),
        throwsA(
          isA<ImportParseException>()
              .having((e) => e.code, 'code', ImportErrorCode.tooManyRows),
        ),
      );
    });
  });

  group('BUG-07 编码兜底可失败且不误伤合法 GBK', () {
    test('二进制/控制字符字节流抛 UNSUPPORTED_ENCODING', () {
      final random = Uint8List.fromList(
        List.generate(3000, (i) => (i * 37 + 11) % 256),
      );
      final pngLike = Uint8List.fromList([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
        ...List.filled(2000, 0x00),
        ...List.filled(200, 0xFF),
      ]);
      for (final bytes in [random, pngLike]) {
        expect(() => decodeAuto(bytes), throwsA(isA<UnsupportedEncodingException>()));
      }
    });

    test('合法 GBK 中文不误报', () {
      // “交易时间”的 GBK 字节 + ASCII 数字/逗号
      final bytes = Uint8List.fromList([
        0xBD, 0xBB, 0xD2, 0xD7, 0xCA, 0xB1, 0xBC, 0xE4,
        ...utf8.encode(',amount\n2026-11-01,1.00\n'),
      ]);
      final decoded = decodeAuto(bytes);
      expect(decoded.text, contains('交易时间'));
      expect(decoded.encoding, 'gbk');
    });
  });

  group('BUG-08 错误明细脱敏与截断', () {
    test('detail 不含 4 位以上连续明文数字且 <=200 rune', () {
      const mapper = RowMapper();
      const mapping = FieldMapping({
        SystemField.occurredAt: 0,
        SystemField.amount: 1,
      });
      final errors = <ImportRowError>[];
      mapper.map(
        const RawRow(
          lineNo: 2,
          cells: ['2026-11-01 10:00:00', '9999.99abc'],
        ),
        mapping,
        errorsOut: errors,
      );
      final detail = errors.single.detail!;
      print('BAD_AMOUNT detail => $detail');
      expect(RegExp(r'\d{4,}').hasMatch(detail), isFalse);
      expect(detail.runes.length <= 200, isTrue);

      final timeErrors = <ImportRowError>[];
      mapper.map(
        const RawRow(
          lineNo: 3,
          cells: ['2026-13-40 25:61:70', '12.00'],
        ),
        mapping,
        errorsOut: timeErrors,
      );
      final timeDetail = timeErrors.single.detail!;
      print('BAD_TIME detail => $timeDetail');
      expect(RegExp(r'\d{4,}').hasMatch(timeDetail), isFalse);
      expect(timeDetail.runes.length <= 200, isTrue);

      expect(redactDetail('9' * 400).runes.length, 200);
    });

    test('残余修复：千分位金额与短日期分量已整体掩码', () {
      final amount = redactDetail('金额格式无法识别：1,234.56abc');
      final time = redactDetail('交易时间无法识别：2026/13/01 10:00');
      print('RESIDUAL_AMOUNT => $amount');
      print('RESIDUAL_TIME => $time');
      // 修复后：任意数字字符（含千分位金额、月/日/时分量）不再明文落库。
      expect(RegExp(r'\d').hasMatch(amount), isFalse);
      expect(RegExp(r'\d').hasMatch(time), isFalse);
      expect(amount, startsWith('金额格式无法识别：'));
      expect(time, startsWith('交易时间无法识别：'));
      expect(amount.runes.length <= 200, isTrue);
      expect(time.runes.length <= 200, isTrue);
    });
  });

  group('BUG-09 外币剔除', () {
    late AppDatabase db;
    late ImportService service;
    late FmRepository repo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.categoryDao.listAll();
      service = ImportService(db);
      repo = FmRepository(db);
    });

    tearDown(() => db.close());

    test('外币流水不进收支统计、不进资产、不回填本币余额', () async {
      final bytes = _csv(const [
        '2026-11-01 10:00:00,工资,收入,100.00,6222021234567890,平安银行储蓄卡,公司,,11月,工资,CNY,1000.00',
        '2026-11-06 10:00:00,消费,支出,20.00,6222021234567890,平安银行储蓄卡,海外店,,美元消费,餐饮,USD,999999.00',
        '2026-11-05 10:00:00,消费,支出,10.00,6222021234567891,美元账户,海外店,,美元消费,餐饮,USD,500.00',
      ]);
      final analysis = await service.analyze(bytes: bytes, fileName: 'fx.csv');
      final result = await service.commit(analysis);
      expect(result.rowFail, 0);

      final accounts = await repo.accounts();
      expect(accounts, hasLength(2));
      final cny = accounts.firstWhere((a) => a.numberMasked == '6222****7890');
      final usd = accounts.firstWhere((a) => a.numberMasked == '6222****7891');
      expect(cny.currency, 'CNY');
      expect(usd.currency, 'USD');
      // 更新更晚的 USD 余额不得回填到 CNY 账户
      expect(cny.balanceMinor, 100000);
      // 余额回填仅取 CNY：外币账户自身余额不回填（P3 观察，不阻塞 P1）
      expect(usd.balanceMinor, 0);

      final assets = await repo.assetSummary();
      expect(assets.totalAssetsMinor, 100000);

      final summary = await repo.monthlySummary(const MonthRange(2026, 11));
      expect(summary.incomeMinor, 10000);
      expect(summary.expenseMinor, 0);

      final stats = await repo.categoryStats(const MonthRange(2026, 11));
      expect(stats.any((s) => s.categoryId == 'food'), isFalse);
      expect(await db.txnDao.countActive(), 3);
    });
  });

  group('BUG-10 跳过/失败计数口径', () {
    late AppDatabase db;
    late ImportService service;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.categoryDao.listAll();
      service = ImportService(db);
    });

    tearDown(() => db.close());

    test('文件内重复记 skip、跨批次记 DUP_HISTORY、0 新增为 unchanged', () async {
      const a =
          '2026-11-01 10:00:00,消费,支出,10.00,6222021234567890,平安银行储蓄卡,便利店,,早餐,餐饮,CNY,100.00';
      const b =
          '2026-11-02 12:00:00,消费,支出,20.00,6222021234567890,平安银行储蓄卡,餐厅,,午餐,餐饮,CNY,80.00';
      final bytes = _csv(const [a, a, b]);
      final first = await service.analyze(bytes: bytes, fileName: 'dup.csv');
      final r1 = await service.commit(first);
      expect(r1.rowOk, 2);
      expect(r1.rowSkip, 1);
      expect(r1.rowFail, 0);
      expect(r1.status, ImportBatchStatus.success);

      final e1 = await db.importDao.errorsOfBatch(r1.batchId);
      expect(e1.where((e) => e.code == ImportErrorCode.dupInFile).length, 1);
      expect(e1.where((e) => e.code == ImportErrorCode.dupHistory).length, 0);

      final r2 = await service.commit(
        await service.analyze(bytes: bytes, fileName: 'dup2.csv'),
      );
      expect(r2.rowOk, 0);
      expect(r2.rowSkip, 3);
      expect(r2.rowFail, 0);
      expect(r2.status, ImportBatchStatus.unchanged);
      final e2 = await db.importDao.errorsOfBatch(r2.batchId);
      expect(e2.where((e) => e.code == ImportErrorCode.dupHistory).length, 2);
    });
  });

  group('BUG-11 通用 CSV 强制映射步', () {
    final complete = FieldMapping({
      for (final field in SystemField.values)
        field: field.required ? 0 : null,
    });

    test('通用 CSV 完整启发式仍需映射，标准模板免映射', () {
      expect(
        ImportService.requiresMappingPrompt(ImportFormat.csvGeneric, complete),
        isTrue,
      );
      expect(
        ImportService.requiresMappingPrompt(ImportFormat.csvStandard, complete),
        isFalse,
      );
    });
  });

  group('BUG-12 后台解析/取消/临时副本', () {
    test('isolate 解析返回行数，取消返回 null，临时副本删除', () async {
      final job = await ImportParseJob.start(
        bytes: _csv(const [
          '2026-11-01 10:00:00,消费,支出,10.00,6222021234567890,平安银行储蓄卡,便利店,,早餐,餐饮,CNY,100.00',
        ]),
        fileName: 'iso.csv',
      );
      final stage = await job.result;
      expect(stage, isNotNull);
      expect(stage!.parse.rowTotal, 1);
      expect(stage.mapped.okCount, 1);

      final buffer = StringBuffer('$_headers\n');
      for (var i = 0; i < 60000; i++) {
        buffer.write('2026-11-01 10:00:00,消费,支出,1.00,1,卡片甲,,,备注,餐饮,CNY,0\n');
      }
      final slow = await ImportParseJob.start(
        bytes: Uint8List.fromList(utf8.encode(buffer.toString())),
        fileName: 'cancel.csv',
      );
      slow.cancel();
      expect(await slow.result, isNull);

      final temp = ImportTempCopy();
      final file = await temp.create(
        Uint8List.fromList(utf8.encode('x')),
        'temp.csv',
      );
      expect(file.existsSync(), isTrue);
      await temp.dispose();
      expect(file.existsSync(), isFalse);
    });
  });

  group('BUG-13 冷启动门禁 + 失败锁定（UI 级）', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() => db.close());

    Widget host({required Widget child}) => ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: FmTheme.light(),
            home: SecurityGateHost(child: child),
          ),
        );

    testWidgets('launch_verify 开 + 已设手势 → 冷启动拦截全部页面', (tester) async {
      final repo = FmRepository(db);
      await repo.setSetting('launch_verify', '1');
      await repo.setSetting('security.gesture_salt', 'salt1');
      await repo.setSetting('security.gesture_hash', sha256Hex('salt1:1234'));

      await tester.pumpWidget(host(child: const Text('主页内容')));
      await tester.pumpAndSettle();
      expect(find.text('验证手势密码'), findsOneWidget);
      expect(find.text('主页内容'), findsNothing);
      expect(find.text('验证'), findsOneWidget);
    });

    testWidgets('正确密码解锁后放行', (tester) async {
      final repo = FmRepository(db);
      await repo.setSetting('launch_verify', '1');
      await repo.setSetting('security.gesture_salt', 'salt1');
      await repo.setSetting('security.gesture_hash', sha256Hex('salt1:1234'));

      await tester.pumpWidget(host(child: const Text('主页内容')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(CupertinoTextField), '1234');
      await tester.tap(find.text('验证'));
      await tester.pumpAndSettle();
      expect(find.text('主页内容'), findsOneWidget);
      expect(find.text('验证手势密码'), findsNothing);
    });

    testWidgets('连续 5 次错误 → 锁定 60 秒且无绕过入口', (tester) async {
      final repo = FmRepository(db);
      await repo.setSetting('launch_verify', '1');
      await repo.setSetting('security.gesture_salt', 'salt1');
      await repo.setSetting('security.gesture_hash', sha256Hex('salt1:1234'));

      await tester.pumpWidget(host(child: const Text('主页内容')));
      await tester.pumpAndSettle();
      for (var i = 1; i <= 5; i++) {
        await tester.enterText(find.byType(CupertinoTextField), '0000');
        await tester.tap(find.text('验证'));
        await tester.pumpAndSettle();
      }
      expect(find.text('连续失败 5 次，已锁定 60 秒'), findsOneWidget);
      expect(find.text('已锁定'), findsOneWidget);
      expect(find.text('主页内容'), findsNothing);
      final settings = await repo.settings();
      expect(int.parse(settings['security.lock_until']!), greaterThan(0));
    });
  });

  group('BUG-01 汇总/分组头金额随显隐切换', () {
    testWidgets('FmSummaryBar 脱敏；日分组头支出不重复取负', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FmSummaryBar(incomeMinor: 120000, expenseMinor: 4760),
          ),
        ),
      );
      expect(find.text('¥1,200.00'), findsOneWidget);
      expect(find.text('¥47.60'), findsOneWidget);

      FmAmountVisibility.setHidden(true);
      await tester.pump();
      expect(find.text(amountHiddenPlaceholder), findsNWidgets(2));
      FmAmountVisibility.setHidden(false);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.categoryDao.listAll();
      final service = ImportService(db);
      final analysis = await service.analyze(
        bytes: _csv(const [
          '2026-11-03 12:30:00,消费,支出,35.60,6222021234567890,平安银行储蓄卡,便利店,,午餐,餐饮,CNY,11952.40',
          '2026-11-03 08:10:00,消费,支出,12.00,6222021234567890,平安银行储蓄卡,咖啡店,,早餐,餐饮,CNY,11988.00',
        ]),
        fileName: 'day.csv',
      );
      await service.commit(analysis);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(theme: FmTheme.light(), home: const TransactionsPage()),
        ),
      );
      await tester.pumpAndSettle();
      // FM9-01 双负号：日汇总支出为绝对值 ¥47.60；交易行单负号，无 “--¥” 叠加。
      expect(find.text('收入 ¥0.00  支出 ¥47.60'), findsOneWidget);
      expect(find.textContaining('--¥'), findsNothing);
      expect(find.textContaining('-¥-'), findsNothing);
      await db.close();
    });
  });

  group('BUG-02 显隐持久化恢复', () {
    test('restorePreferences 读取 amount_hidden / privacy_mode', () {
      FmAmountVisibility.restorePreferences(const {
        FmAmountVisibility.settingKey: '1',
        'privacy_mode': '1',
      });
      expect(FmAmountVisibility.hidden.value, isTrue);
      expect(FmAmountVisibility.privacyLocked.value, isTrue);
      expect(FmAmountVisibility.effectiveHidden, isTrue);
      FmAmountVisibility.restorePreferences(const {});
      expect(FmAmountVisibility.effectiveHidden, isFalse);
    });

    test('切换写入的键与恢复读取的键一致', () {
      expect(FmAmountVisibility.settingKey, 'amount_hidden');
    });
  });

  group('BUG-03 编辑账户保留 number_hash', () {
    testWidgets('未改卡号保存后哈希与掩码不变', (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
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
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: FmTheme.light(),
            home: const AccountEditPage(accountId: 'a1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      final saved = await (db.select(db.accountTable)
            ..where((t) => t.id.equals('a1')))
          .getSingle();
      expect(saved.numberHash, sha256Hex(full));
      expect(saved.numberMasked, '6222****7890');
      await tester.pump(const Duration(seconds: 3));
      await db.close();
    });
  });

  group('BUG-04 信用卡三态', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() => db.close());

    Future<void> pumpPanel(WidgetTester tester, {Account? credit}) async {
      _setSurface(tester);
      final debit = await _seedAccount(
        db,
        id: 'debit',
        name: '平安银行储蓄卡',
        type: 'debit',
        balanceMinor: 100000,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: FmTheme.light(),
            home: Scaffold(
              body: Center(
                child: FmDualCardArea(
                  debitAccount: debit,
                  creditAccount: credit,
                  onOpenAccount: (_) {},
                  onAction: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('未绑定态', (tester) async {
      await pumpPanel(tester);
      expect(find.text('还未添加银行卡'), findsOneWidget);
      expect(find.text('立即绑定'), findsOneWidget);
    });

    testWidgets('正常态：本期账单/可用额度/账单日还款日', (tester) async {
      final credit = await _seedAccount(
        db,
        id: 'c1',
        name: '平安银行信用卡',
        type: 'credit',
        balanceMinor: -400000,
        creditLimitMinor: 1000000,
        availableMinor: 600000,
        billDay: 5,
        repayDay: 28,
      );
      await pumpPanel(tester, credit: credit);
      expect(find.text('本期账单'), findsOneWidget);
      expect(find.text('未还款'), findsOneWidget);
      expect(find.text('账单日 5  还款日 28'), findsOneWidget);
      expect(find.text('可用额度'), findsOneWidget);
    });

    testWidgets('逾期态：已用额度>0 且过还款日', (tester) async {
      final now = DateTime.now();
      final credit = await _seedAccount(
        db,
        id: 'c2',
        name: '平安银行信用卡',
        type: 'credit',
        balanceMinor: -200000,
        creditLimitMinor: 1000000,
        availableMinor: 800000,
        billDay: 30,
        repayDay: now.day > 1 ? now.day - 1 : 0,
      );
      await pumpPanel(tester, credit: credit);
      expect(find.text('已过还款日'), findsOneWidget);
      expect(find.text('还款'), findsOneWidget);
    });

    testWidgets('已还清（零用额）不误报逾期', (tester) async {
      final now = DateTime.now();
      final credit = await _seedAccount(
        db,
        id: 'c3',
        name: '平安银行信用卡',
        type: 'credit',
        balanceMinor: 0,
        creditLimitMinor: 1000000,
        availableMinor: 1000000,
        billDay: 30,
        repayDay: now.day > 1 ? now.day - 1 : 0,
      );
      await pumpPanel(tester, credit: credit);
      expect(find.text('已过还款日'), findsNothing);
      expect(find.text('已还清'), findsOneWidget);
    });
  });

  group('BUG-05 借记卡进账户详情', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() => db.close());

    testWidgets('点击借记卡 → /accounts/detail?debit id', (tester) async {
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
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: FmTheme.light(),
            navigatorObservers: [recorder],
            onGenerateRoute: (settings) {
              if (settings.name == FmRoutes.accountDetail) {
                return CupertinoPageRoute<void>(
                  settings: settings,
                  builder: (_) =>
                      const Scaffold(body: Center(child: Text('账户详情占位'))),
                );
              }
              return FmRoutes.onGenerateRoute(settings);
            },
            home: const HomePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('借记卡'));
      await tester.pumpAndSettle();
      expect(find.text('账户详情占位'), findsOneWidget);
      expect(recorder.pushed.last.settings.name, FmRoutes.accountDetail);
      expect(recorder.pushed.last.settings.arguments, 'debit-main');
    });
  });

  group('BUG-81 清空范围与统一确认', () {
    late AppDatabase db;
    late FmRepository repo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.categoryDao.listAll();
      repo = FmRepository(db);
    });

    tearDown(() => db.close());

    test('清空删除账户/流水/批次/规则，保留分类与设置', () async {
      await _seedAccount(db, id: 'a1', name: '手工账户', type: 'debit');
      final service = ImportService(db);
      final analysis = await service.analyze(
        bytes: _csv(const [
          '2026-11-01 10:00:00,消费,支出,10.00,6222021234567890,平安银行储蓄卡,便利店,,早餐,餐饮,CNY,100.00',
        ]),
        fileName: 'clear.csv',
      );
      await service.commit(analysis);
      await repo.setSetting('amount_hidden', '1');

      expect((await repo.accounts(includeArchived: true)).length, 2);
      expect(await db.txnDao.countActive(), 1);
      expect((await repo.importBatches()).length, 1);

      await repo.clearAllData();

      expect(await repo.accounts(includeArchived: true), isEmpty);
      expect(await db.txnDao.countActive(), 0);
      expect(await repo.importBatches(), isEmpty);
      expect((await repo.categories()).isNotEmpty, isTrue);
      expect((await repo.settings())['amount_hidden'], '1');
    });

    testWidgets('两步确认：首次取消 false，二次确认 true', (tester) async {
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: FmTheme.light(),
          home: Builder(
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
      await tester.tap(find.text('清空').last);
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });
  });
}
