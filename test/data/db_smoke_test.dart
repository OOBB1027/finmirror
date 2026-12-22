import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/models/import_models.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    // 触发建表与种子（drift 在首次查询时执行 onCreate）。
    await db.categoryDao.listAll();
  });

  tearDown(() => db.close());

  group('DDL 与种子', () {
    test('7 张表与关键索引全部创建', () async {
      final rows = await db
          .customSelect("SELECT name FROM sqlite_master WHERE type IN ('table','index')")
          .get();
      final names = rows.map((r) => r.read<String>('name')).toSet();
      expect(
        names,
        containsAll([
          'account',
          'category',
          'txn',
          'import_batch',
          'import_error',
          'category_rule',
          'app_settings',
          'uq_txn_fingerprint',
          'idx_txn_time',
          'idx_txn_account_time',
          'idx_txn_category_time',
          'uq_category_name',
        ]),
      );
    });

    test('系统分类种子 13 条', () async {
      final categories = await db.categoryDao.listAll();
      expect(categories, hasLength(13));
      expect(categories.first.id, 'food');
      expect(categories.last.id, 'other_income');
      expect(categories.every((c) => c.isSystem == 1), isTrue);
    });
  });

  group('AccountDao', () {
    test('新增、按名称/号码哈希查询、改余额、归档', () async {
      await db.accountDao.upsert(
        AccountTableCompanion.insert(
          id: 'a1',
          name: '平安银行储蓄卡',
          numberMasked: const Value('6222****7890'),
          numberHash: const Value('HASH1'),
          type: 'debit',
          createdAt: 1000,
          updatedAt: 1000,
        ),
      );
      expect((await db.accountDao.listAll()).single.name, '平安银行储蓄卡');
      expect((await db.accountDao.findByNumberHash('HASH1'))?.id, 'a1');
      expect((await db.accountDao.findByName('平安银行储蓄卡'))?.id, 'a1');

      await db.accountDao.updateBalance('a1', 123456, 2000);
      final row = (await db.accountDao.listAll()).single;
      expect(row.balanceMinor, 123456);
      expect(row.updatedAt, 2000);

      await db.accountDao.setArchived('a1', true, 3000);
      expect(await db.accountDao.listAll(), isEmpty);
      expect(await db.accountDao.listAll(includeArchived: true), hasLength(1));
    });
  });

  group('ImportDao', () {
    test('批次创建 → 结算 → 错误明细 → 最近批次', () async {
      await db.importDao.createBatch(
        ImportBatchTableCompanion.insert(
          id: 'b1',
          fileName: 'a.csv',
          fileHash: 'sha',
          fileSize: 10,
          format: 'csv_standard',
          rowTotal: 2,
          rowOk: 0,
          rowSkip: 0,
          rowFail: 0,
          startedAt: 1,
          status: ImportBatchStatus.running.value,
        ),
      );
      await db.importDao.finishBatch(
        'b1',
        rowOk: 1,
        rowSkip: 0,
        rowFail: 1,
        statusValue: ImportBatchStatus.partial,
        finishedAt: 2,
        strategy: 'skip',
      );
      final batch = (await db.importDao.recentBatches()).single;
      expect(batch.status, 'partial');
      expect(batch.strategy, 'skip');
      expect(batch.finishedAt, 2);

      await db.importDao.insertErrors([
        ImportErrorTableCompanion.insert(
          id: 'e1',
          batchId: 'b1',
          lineNo: 3,
          code: ImportErrorCode.badAmount,
          detail: const Value('金额格式无法识别：abc'),
        ),
      ]);
      expect((await db.importDao.errorsOfBatch('b1')).single.code, 'BAD_AMOUNT');
    });
  });

  group('TxnDao', () {
    TxnTableCompanion txn(String id, String fp, {int amount = -100, int at = 1}) =>
        TxnTableCompanion.insert(
          id: id,
          accountId: 'a1',
          occurredAt: at,
          amountMinor: amount,
          direction: 'expense',
          source: 'import',
          fingerprint: fp,
          createdAt: 1,
          updatedAt: 1,
        );

    test('插入/查询/范围/软删/计数', () async {
      await db.accountDao.upsert(
        AccountTableCompanion.insert(
          id: 'a1',
          name: '现金',
          type: 'cash',
          createdAt: 1,
          updatedAt: 1,
        ),
      );
      await db.importDao.createBatch(
        ImportBatchTableCompanion.insert(
          id: 'b1',
          fileName: 'a.csv',
          fileHash: 'sha',
          fileSize: 10,
          format: 'csv_standard',
          rowTotal: 2,
          rowOk: 0,
          rowSkip: 0,
          rowFail: 0,
          startedAt: 1,
          status: 'running',
        ),
      );
      await db.txnDao.insertOne(txn('t1', 'FP1', at: 1000));
      await db.txnDao.insertOne(
        TxnTableCompanion.insert(
          id: 't2',
          accountId: 'a1',
          occurredAt: 2000,
          amountMinor: -200,
          direction: 'expense',
          source: 'import',
          importBatchId: const Value('b1'),
          fingerprint: 'FP2',
          createdAt: 1,
          updatedAt: 1,
        ),
      );

      expect(await db.txnDao.findByFingerprint('FP1'), isNotNull);
      expect(await db.txnDao.existingFingerprints(['FP1', 'FP2', 'NONE']), {'FP1', 'FP2'});
      expect((await db.txnDao.range(fromMs: 0, toMs: 5000)).length, 2);
      expect((await db.txnDao.range(fromMs: 1500, toMs: 5000)).single.id, 't2');
      expect(await db.txnDao.countActive(), 2);

      await db.txnDao.softDeleteBatch('b1', 999);
      expect(await db.txnDao.countActive(), 1);
      expect((await db.txnDao.allActive()).single.id, 't1');
    });

    test('唯一指纹索引阻止重复插入', () async {
      await db.accountDao.upsert(
        AccountTableCompanion.insert(
          id: 'a1',
          name: '现金',
          type: 'cash',
          createdAt: 1,
          updatedAt: 1,
        ),
      );
      await db.txnDao.insertOne(txn('t1', 'FP1'));
      await expectLater(
        db.txnDao.insertOne(txn('t2', 'FP1')),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('SettingsDao', () {
    test('读写与全量读取', () async {
      expect(await db.settingsDao.get('amount_hidden'), isNull);
      await db.settingsDao.set('amount_hidden', '1', 100);
      expect(await db.settingsDao.get('amount_hidden'), '1');
      await db.settingsDao.set('theme', 'light', 101);
      expect(await db.settingsDao.all(), {
        'amount_hidden': '1',
        'theme': 'light',
      });
    });
  });
}
