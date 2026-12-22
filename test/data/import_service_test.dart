import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/categories.dart';
import 'package:finmirror/core/sha256.dart';
import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/import/import_service.dart';
import 'package:finmirror/data/models/import_models.dart';

import '../support/fixtures.dart';

Uint8List fixture(String name) => fixtureBytes(name);

Uint8List csv(String text) =>
    Uint8List.fromList(utf8.encode(text));

void main() {
  late AppDatabase db;
  late ImportService service;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.categoryDao.listAll(); // 触发建表 + 分类种子
    service = ImportService(db);
  });

  tearDown(() => db.close());

  group('analyze（步骤 1–3）', () {
    test('解析 + 映射 + 冲突检测，不改库', () async {
      final a = await service.analyze(
        bytes: fixture('standard_utf8.csv'),
        fileName: 'standard_utf8.csv',
      );
      expect(a.parse.format, ImportFormat.csvStandard);
      expect(a.mapping.isComplete, isTrue);
      expect(a.mapped.transactions, hasLength(4));
      expect(a.errors, hasLength(1));
      expect(a.errors.single.code, ImportErrorCode.badAmount);
      expect(a.conflictCount, 0);
      expect(a.accountCount, 1);
      expect(a.canCommit, isTrue);
      expect(a.fileHash, sha256HexBytes(fixture('standard_utf8.csv')));
      expect(await db.txnDao.countActive(), 0);
      expect(await db.accountDao.listAll(includeArchived: true), isEmpty);
    });

    test('未知扩展名按内容嗅探', () {
      expect(
        service.parseFile(fixture('sample.ofx'), 'statement.txt'),
        isA<ParseResult>(),
      );
      expect(
        service.parseFile(fixture('sample.ofx'), 'noext').format,
        ImportFormat.ofx,
      );
    });

    test('必填字段缺失时不可提交', () async {
      final a = await service.analyze(
        bytes: csv('日期,备注\n2026-11-14,午餐\n'),
        fileName: 'weird.csv',
      );
      expect(a.mapping.isComplete, isFalse);
      expect(a.mapping.missingRequired, contains(SystemField.amount));
      expect(a.canCommit, isFalse);
      expect(
        () => service.commit(a),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('commit：首次导入', () {
    test('写库、账户创建、分类推断、批次与错误明细', () async {
      final a = await service.analyze(
        bytes: fixture('standard_utf8.csv'),
        fileName: 'standard_utf8.csv',
      );
      final r = await service.commit(a);

      expect(r.rowOk, 4);
      expect(r.rowSkip, 0);
      expect(r.rowFail, 1);
      expect(r.accountsCreated, 1);
      expect(r.status, ImportBatchStatus.partial);

      expect(await db.txnDao.countActive(), 4);
      final account = (await db.accountDao.listAll()).single;
      expect(account.name, '平安银行储蓄卡');
      expect(account.numberMasked, '6222****7890');
      expect(account.numberHash, sha256Hex('6222021234567890'));

      final txns = await db.txnDao.allActive();
      expect(
        txns.map((t) => t.categoryId).toSet(),
        {'food', 'salary', 'shopping', 'transport'},
      );
      expect(txns.every((t) => t.currency == 'CNY'), isTrue);
      expect(txns.every((t) => t.source == 'import'), isTrue);

      final batch = (await db.importDao.batchById(r.batchId))!;
      expect(batch.rowTotal, 5);
      expect(batch.rowOk, 4);
      expect(batch.rowFail, 1);
      expect(batch.status, 'partial');
      expect(batch.strategy, 'skip');
      expect(batch.encoding, 'utf-8');
      expect(batch.format, 'csv_standard');

      final errors = await db.importDao.errorsOfBatch(r.batchId);
      expect(errors.single.code, ImportErrorCode.badAmount);
      expect(errors.single.lineNo, 6);
    });

    test('余额回填取最新一条 balance_after', () async {
      final a = await service.analyze(
        bytes: csv(
          '交易时间,交易类型,收支方向,金额,账户号,账户名称,对方户名,对方账号,备注,分类,币种,余额\n'
          '2026-11-14 10:23:00,消费,支出,35.60,6222021234567890,平安银行储蓄卡,全家便利店,,午餐,餐饮,CNY,9980.00\n'
          '2026-11-15 09:00:00,消费,支出,20.00,6222021234567890,平安银行储蓄卡,地铁,,通勤,,CNY,9960.00\n',
        ),
        fileName: 'balance.csv',
      );
      expect(a.mapping.isComplete, isTrue);
      final r = await service.commit(a);
      expect(r.rowOk, 2);
      final account = (await db.accountDao.listAll()).single;
      expect(account.balanceMinor, 996000);
    });

    test('无卡号同名归并；无账户信息归入未指定账户', () async {
      final sameName = await service.analyze(
        bytes: csv(
          '交易时间,收支方向,金额,账户名称,备注\n'
          '2026-11-14 10:00:00,支出,10.00,平安银行储蓄卡,A\n'
          '2026-11-14 11:00:00,支出,20.00,平安银行储蓄卡,B\n',
        ),
        fileName: 'name_only.csv',
      );
      final r1 = await service.commit(sameName);
      expect(r1.accountsCreated, 1);
      expect((await db.accountDao.listAll()).single.balanceMinor, 0);

      final noAccount = await service.analyze(
        bytes: csv(
          '交易时间,收支方向,金额,备注\n'
          '2026-11-14 12:00:00,支出,5.00,无账户\n',
        ),
        fileName: 'no_account.csv',
      );
      final r2 = await service.commit(noAccount);
      expect(r2.accountsCreated, 1);
      final unspecified =
          (await db.accountDao.listAll()).firstWhere(
        (a) => a.id == unspecifiedAccountId,
      );
      expect(unspecified.name, unspecifiedAccountName);
    });
  });

  group('冲突策略', () {
    Future<ImportAnalysis> analyzeAgain() => service.analyze(
          bytes: fixture('standard_utf8.csv'),
          fileName: 'standard_utf8.csv',
        );

    test('skip：重复行全部跳过，不改动已有流水', () async {
      await service.commit(await service.analyze(
        bytes: fixture('standard_utf8.csv'),
        fileName: 'standard_utf8.csv',
      ));

      final a = await analyzeAgain();
      expect(a.conflictCount, 4);

      final r = await service.commit(a, strategy: ImportStrategy.skip);
      expect(r.rowSkip, 4);
      expect(r.rowOk, 0);
      expect(r.rowFail, 1);
      expect(r.status, ImportBatchStatus.partial);
      expect(await db.txnDao.countActive(), 4);
    });

    test('overwrite：保留原 id，不新增流水', () async {
      await service.commit(await service.analyze(
        bytes: fixture('standard_utf8.csv'),
        fileName: 'standard_utf8.csv',
      ));
      final before = await db.txnDao.allActive();
      final beforeIds = before.map((t) => t.id).toSet();

      final r = await service.commit(
        await analyzeAgain(),
        strategy: ImportStrategy.overwrite,
      );
      expect(r.rowOk, 4);
      expect(r.rowSkip, 0);

      final after = await db.txnDao.allActive();
      expect(after, hasLength(4));
      expect(after.map((t) => t.id).toSet(), beforeIds);
      expect(
        after.every((t) => t.updatedAt >= before.first.updatedAt),
        isTrue,
      );
    });

    test('keep：重复行追加保留副本，指纹带 #keep 后缀', () async {
      await service.commit(await service.analyze(
        bytes: fixture('standard_utf8.csv'),
        fileName: 'standard_utf8.csv',
      ));

      final r = await service.commit(
        await analyzeAgain(),
        strategy: ImportStrategy.keep,
      );
      expect(r.rowOk, 4);

      final txns = await db.txnDao.allActive();
      expect(txns, hasLength(8));
      expect(
        txns.where((t) => t.fingerprint.endsWith('#keep1')),
        hasLength(4),
      );
      expect(
        txns.map((t) => t.fingerprint).toSet(),
        hasLength(8),
      );
    });
  });

  group('事务性', () {
    test('提交后批次状态可查询，错误明细与批次绑定', () async {
      final a = await service.analyze(
        bytes: fixture('standard_utf8.csv'),
        fileName: 'standard_utf8.csv',
      );
      final r = await service.commit(a);
      final batches = await db.importDao.recentBatches();
      expect(batches.single.id, r.batchId);
      expect(r.errors, isNotEmpty);
      expect(r.errors.first.message, '金额格式无法识别：abc');
    });
  });
}
