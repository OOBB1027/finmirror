import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/money.dart';
import 'package:finmirror/core/periods.dart';
import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/import/import_service.dart';
import 'package:finmirror/data/models/import_models.dart';
import 'package:finmirror/data/providers.dart';
import 'package:finmirror/data/repository.dart';
import 'package:finmirror/features/home/home_page.dart';
import 'package:finmirror/features/settings/backup_action.dart';
import 'package:finmirror/features/statistics/statistics_page.dart';
import 'package:finmirror/features/transactions/transactions_page.dart';
import 'package:finmirror/shared/widgets/fm_amount_text.dart';
import 'package:finmirror/theme/fm_theme.dart';

/// 端到端验收：导入 → 存储 → 展示 → 统计 → 导出。
/// 样例数据内嵌，避免透明加密驱动影响磁盘夹具读取。
const String _csvSample = '''
交易时间,交易类型,收支方向,金额,账户号,账户名称,对方户名,对方账号,备注,分类,币种,余额
2026-11-02 08:00:00,工资,收入,12000.00,6222021234567890,平安银行储蓄卡,某某科技有限公司,,11月工资,工资,CNY,12000.00
2026-11-03 08:10:00,消费,支出,12.00,6222021234567890,平安银行储蓄卡,瑞幸咖啡,,早餐,餐饮,CNY,11988.00
2026-11-03 12:30:00,消费,支出,35.60,6222021234567890,平安银行储蓄卡,全家便利店,,午餐,餐饮,CNY,11952.40
2026-11-05 08:15:00,消费,支出,6.00,6222021234567890,平安银行储蓄卡,滴滴出行,,通勤,交通,CNY,11946.40
2026-11-08 20:00:00,消费,支出,288.00,6222021234567890,平安银行储蓄卡,京东商城,,日用品,购物,CNY,11658.40
2026-11-12 09:00:00,转账,转账,-500.00,6222021234567890,平安银行储蓄卡,同名账户,,转出,转账,CNY,11158.40
2026-11-15 18:45:00,消费,支出,128.50,6222021234567890,平安银行储蓄卡,海底捞,,聚餐,餐饮,CNY,11029.90
2026-11-18 10:00:00,退款,退款,35.60,6222021234567890,平安银行储蓄卡,全家便利店,,退款,餐饮,CNY,11065.50
''';

const String _ofxSample = '''
OFXHEADER:100
DATA:OFXSGML
VERSION:102
SECURITY:NONE
ENCODING:UTF-8
CHARSET:NONE
COMPRESSION:NONE
OLDFILEUID:NONE
NEWFILEUID:NONE

<OFX>
<BANKMSGSRSV1>
<STMTTRNRS>
<TRNUID>FINMIRROR-2026-11
<STATUS>
<CODE>0
<SEVERITY>INFO
</STATUS>
<STMTRS>
<CURDEF>CNY
<BANKACCTFROM>
<BANKID>307
<ACCTID>6222021234567890
<ACCTTYPE>CHECKING
</BANKACCTFROM>
<BANKTRANLIST>
<DTSTART>20261101000000[+8:CST]
<DTEND>20261130235959[+8:CST]
<STMTTRN>
<TRNTYPE>DEBIT
<DTPOSTED>20261120100000[+8:CST]
<TRNAMT>-88.00
<FITID>20261120001
<NAME>星河电影院
<MEMO>电影票
</STMTTRN>
<STMTTRN>
<TRNTYPE>CREDIT
<DTPOSTED>20261121083000[+8:CST]
<TRNAMT>200.00
<FITID>20261121001
<NAME>平安银行
<MEMO>储蓄利息
</STMTTRN>
</BANKTRANLIST>
<LEDGERBAL>
<BALAMT>11065.50
<DTASOF>20261121120000[+8:CST]
</LEDGERBAL>
</STMTRS>
</STMTTRNRS>
</BANKMSGSRSV1>
</OFX>
''';

Uint8List _csvBytes() => Uint8List.fromList(utf8.encode(_csvSample));
Uint8List _ofxBytes() => Uint8List.fromList(utf8.encode(_ofxSample));

/// XLSX 样例：与 CSV/OFX 同构标准模板 + 余额列。
Uint8List _xlsxBytes() {
  final excel = Excel.createExcel();
  final sheet = excel['Sheet1'];
  const headers = [
    '交易时间', '交易类型', '收支方向', '金额', '账户号', '账户名称',
    '对方户名', '对方账号', '备注', '分类', '币种', '余额',
  ];
  sheet.appendRow([for (final h in headers) TextCellValue(h)]);
  final rows = [
    ['2026-11-21 09:00:00', '工资', '收入', '3000.00', '6222021234567890',
      '平安银行储蓄卡', '某某科技有限公司', '', '11月绩效', '工资', 'CNY', '3000.00'],
    ['2026-11-22 12:00:00', '消费', '支出', '66.00', '6222021234567890',
      '平安银行储蓄卡', '美团外卖', '', '午餐', '餐饮', 'CNY', '2934.00'],
  ];
  for (final r in rows) {
    sheet.appendRow([for (final c in r) TextCellValue(c)]);
  }
  return Uint8List.fromList(excel.save()!);
}

void _setSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  late AppDatabase db;
  late ImportService service;
  late FmRepository repo;

  setUp(() async {
    FmAmountVisibility.hidden.value = false;
    FmAmountVisibility.privacyLocked.value = false;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.categoryDao.listAll();
    service = ImportService(db);
    repo = FmRepository(db);
  });

  tearDown(() => db.close());

  Future<ImportCommitResult> importFile(
    Uint8List bytes,
    String fileName, {
    ImportStrategy strategy = ImportStrategy.skip,
  }) async {
    final analysis = await service.analyze(bytes: bytes, fileName: fileName);
    return service.commit(analysis, strategy: strategy);
  }

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(theme: FmTheme.light(), home: page),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Case 1 CSV 全链路', () {
    test('导入 → drift → 流水数据 → 按日分组', () async {
      final r = await importFile(_csvBytes(), 'sample_statement.csv');
      expect(r.rowOk, 8);
      expect(r.rowFail, 0);
      expect(r.accountsCreated, 1);
      expect(r.status, ImportBatchStatus.success);

      final txns = await repo.transactions(const TxnFilter(limit: 200));
      expect(txns, hasLength(8));
      expect(txns.map((t) => t.direction).toSet(),
          {'income', 'expense', 'transfer', 'refund'});

      // 与流水页 _groupByDay 同一判据：本地日界线
      final groups = <List<Txn>>[];
      for (final t in txns) {
        if (groups.isEmpty ||
            !isSameLocalDay(groups.last.first.occurredAt, t.occurredAt)) {
          groups.add([t]);
        } else {
          groups.last.add(t);
        }
      }
      expect(groups, hasLength(7));
      final doubleDay = groups.singleWhere((g) => g.length == 2);
      expect(formatDayHeader(doubleDay.first.occurredAt), contains('11月03日'));
      final doubleExpense = doubleDay
          .where((t) => t.direction != 'transfer' && t.amountMinor < 0)
          .fold<int>(0, (sum, t) => sum - t.amountMinor);
      expect(doubleExpense, 4760);

      // 余额回填：取时间最大的一条 balance_after
      final account = (await repo.accounts()).single;
      expect(account.balanceMinor, 1106550);
    });

    testWidgets('流水页渲染日分组头与当日汇总', (tester) async {
      _setSurface(tester);
      await importFile(_csvBytes(), 'sample_statement.csv');
      await pumpPage(tester, const TransactionsPage());

      final dayLabel = formatDayHeader(
        DateTime(2026, 11, 3, 12, 30).millisecondsSinceEpoch,
      );
      expect(find.text(dayLabel), findsOneWidget);
      // BUG-01 修复：支出金额不再被重复取负。
      expect(find.text('收入 ¥0.00  支出 ¥47.60'), findsOneWidget);
      expect(find.text('交易明细'), findsOneWidget);
    });
  });

  group('Case 2 XLSX 全链路', () {
    Future<void> seedCashAccount() => db.accountDao.upsert(
          AccountTableCompanion.insert(
            id: 'acct-cash',
            name: '现金钱包',
            type: 'cash',
            balanceMinor: const Value(500000),
            createdAt: 1,
            updatedAt: 1,
          ),
        );

    test('导入 → 账户余额落库 → 总资产聚合', () async {
      final r = await importFile(_xlsxBytes(), 'sample_statement.xlsx');
      expect(r.rowOk, 2);
      expect(r.rowFail, 0);

      final account = (await repo.accounts()).single;
      expect(account.name, '平安银行储蓄卡');
      expect(account.balanceMinor, 293400);

      await seedCashAccount();
      final summary = await repo.assetSummary();
      expect(summary.totalAssetsMinor, 793400);
      expect(summary.totalLiabilitiesMinor, 0);
      expect(summary.netWorthMinor, 793400);
    });

    testWidgets('首页资产卡展示聚合值', (tester) async {
      _setSurface(tester);
      await importFile(_xlsxBytes(), 'sample_statement.xlsx');
      await seedCashAccount();
      await pumpPage(tester, const HomePage());

      expect(find.text('总资产'), findsOneWidget);
      expect(find.text(formatMinor(793400)), findsWidgets);
      expect(find.text(amountHiddenPlaceholder), findsNothing);
    });
  });

  group('Case 3 OFX 去重', () {
    test('重复导入同文件 0 新增，批次记录完整', () async {
      final r1 = await importFile(_ofxBytes(), 'sample_statement.ofx');
      expect(r1.rowOk, 2);
      expect(r1.status, ImportBatchStatus.success);
      expect(await db.txnDao.countActive(), 2);

      final firstBatch = (await db.importDao.batchById(r1.batchId))!;
      expect(firstBatch.format, 'ofx');
      expect(firstBatch.rowTotal, 2);
      expect(firstBatch.rowOk, 2);

      final analysis = await service.analyze(
        bytes: _ofxBytes(),
        fileName: 'sample_statement.ofx',
      );
      expect(analysis.conflictCount, 2);

      final r2 = await service.commit(analysis, strategy: ImportStrategy.skip);
      expect(r2.rowOk, 0);
      expect(r2.rowSkip, 2);
      expect(r2.accountsCreated, 0);
      expect(await db.txnDao.countActive(), 2);
      expect((await repo.accounts()), hasLength(1));
      // 现状：全部冲突跳过记为 success，与 _batchStatus 注释「部分导入」不一致（P3 观察）
      // FM9-02：0 新增且全部因历史冲突跳过 → unchanged。
      expect(r2.status, ImportBatchStatus.unchanged);

      final batches = await repo.importBatches();
      expect(batches, hasLength(2));
      expect(batches.first.id, r2.batchId);
      expect(batches.first.rowOk, 0);
      expect(batches.first.rowSkip, 2);
      expect(batches.first.fileHash, firstBatch.fileHash);
    });
  });

  group('Case 4 统计一致性', () {
    test('月度收支 / 分类占比与流水明细一致', () async {
      await importFile(_csvBytes(), 'sample_statement.csv');
      const month = MonthRange(2026, 11);
      final summary = await repo.monthlySummary(month);
      final txns = await repo.txnsOfMonth(month);

      var income = 0;
      var expense = 0;
      for (final t in txns) {
        if (t.direction == 'transfer') continue;
        if (t.amountMinor > 0) income += t.amountMinor;
        if (t.amountMinor < 0) expense += -t.amountMinor;
      }
      expect(summary.incomeMinor, income);
      expect(summary.expenseMinor, expense);
      expect(summary.incomeMinor, 1203560);
      expect(summary.expenseMinor, 47010);

      final stats = await repo.categoryStats(month);
      expect(stats.map((s) => s.categoryId).toSet(),
          {'food', 'transport', 'shopping'});
      expect(
        stats.fold<int>(0, (sum, s) => sum + s.amountMinor),
        summary.expenseMinor,
      );
      expect(
        stats.fold<double>(0, (sum, s) => sum + s.share),
        closeTo(1.0, 1e-9),
      );

      final food = stats.firstWhere((s) => s.categoryId == 'food');
      var directFood = 0;
      for (final t in txns) {
        if (t.categoryId == 'food' && t.direction != 'transfer' && t.amountMinor < 0) {
          directFood += -t.amountMinor;
        }
      }
      expect(food.amountMinor, directFood);
      expect(food.amountMinor, 17610);
      expect(food.count, 3);

      final trend = await repo.monthTrend(month, months: 6);
      final current = trend.last;
      expect(current.month, month);
      expect(current.incomeMinor, summary.incomeMinor);
      expect(current.expenseMinor, summary.expenseMinor);
    });

    testWidgets('统计页月度收支与数据一致', (tester) async {
      _setSurface(tester);
      await importFile(_csvBytes(), 'sample_statement.csv');
      await pumpPage(tester, const StatisticsPage());

      expect(find.text('收支统计'), findsWidgets);
      if (MonthRange.of(DateTime.now()).sameAs(const MonthRange(2026, 11))) {
        expect(find.text(formatMinor(1203560)), findsWidgets);
        expect(find.text(formatMinor(47010)), findsWidgets);
      }
    });
  });

  group('Case 5 导出备份', () {
    test('JSON 可解析、字段可回读且与库内一致', () async {
      await importFile(_csvBytes(), 'sample_statement.csv');
      await repo.setSetting('theme', 'light');

      final accounts = await repo.accounts(includeArchived: true);
      final txns = await repo.allActiveTxns();
      final payload = buildBackupPayload(
        accounts: accounts,
        txns: txns,
        settings: await repo.settings(),
        exportedAt: 1234567890,
      );

      final encoded = const JsonEncoder.withIndent('  ').convert(payload);
      final decoded = jsonDecode(encoded) as Map<String, dynamic>;
      expect(decoded['schema'], 'finmirror.backup.v1');
      expect(decoded['exportedAt'], 1234567890);
      expect(decoded['settings'], {'theme': 'light'});
      expect(decoded['accounts'], hasLength(1));
      expect(decoded['transactions'], hasLength(8));

      final account = (decoded['accounts'] as List).single as Map<String, dynamic>;
      expect(account['balanceMinor'], 1106550);
      final rows = (decoded['transactions'] as List).cast<Map<String, dynamic>>();
      expect(rows.every((t) => t['accountId'] == account['id']), isTrue);
      expect(rows.map((t) => t['fingerprint']).toSet(), hasLength(8));
      expect(
        rows.fold<int>(0, (sum, t) => sum + (t['amountMinor'] as int)),
        1106550,
      );
      expect(rows.where((t) => t['counterparty'] == '全家便利店'), hasLength(2));
      expect(rows, hasLength(await db.txnDao.countActive()));

      expect(jsonDecode(jsonEncode(decoded)), decoded);
    });
  });
}
