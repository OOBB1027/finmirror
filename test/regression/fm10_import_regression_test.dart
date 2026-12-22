import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/core/encoding.dart';
import 'package:finmirror/core/sha256.dart';
import 'package:finmirror/core/text_norm.dart';
import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/import/import_parser.dart';
import 'package:finmirror/data/import/import_service.dart';
import 'package:finmirror/data/import/import_temp_store.dart';
import 'package:finmirror/data/import/import_worker.dart';
import 'package:finmirror/data/import/row_mapper.dart';
import 'package:finmirror/data/models/import_models.dart';
import 'package:finmirror/data/services/balance_service.dart';
import 'package:finmirror/features/settings/security_gate.dart';
import 'package:finmirror/shared/widgets/fm_amount_text.dart';

const String _headers =
    '交易时间,交易类型,收支方向,金额,账户号,账户名称,对方户名,对方账号,备注,分类,币种,余额';

Uint8List _csv(List<String> rows) =>
    Uint8List.fromList(utf8.encode('$_headers\n${rows.join('\n')}\n'));

const String _rowA =
    '2026-11-01 10:00:00,消费,支出,10.00,6222021234567890,平安银行储蓄卡,便利店,,早餐,餐饮,CNY,100.00';
const String _rowB =
    '2026-11-02 12:00:00,消费,支出,20.00,6222021234567890,平安银行储蓄卡,餐厅,,午餐,餐饮,CNY,80.00';

void main() {
  group('BUG-06 导入上限', () {
    test('超过 20 MB 直接拒绝且不解析', () {
      final bytes = Uint8List(ImportService.maxFileBytes + 1);
      expect(
        () => ImportService.buildStage(bytes: bytes, fileName: 'big.csv'),
        throwsA(
          isA<ImportParseException>()
              .having((e) => e.code, 'code', ImportErrorCode.tooLarge),
        ),
      );
    });

    test('超过 200,000 行直接拒绝', () {
      final buffer = StringBuffer('交易时间,金额\n');
      for (var i = 0; i <= ImportService.maxRows; i++) {
        buffer.write('2026-11-01,1.00\n');
      }
      final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
      expect(
        () => ImportService.buildStage(bytes: bytes, fileName: 'rows.csv'),
        throwsA(
          isA<ImportParseException>()
              .having((e) => e.code, 'code', ImportErrorCode.tooManyRows),
        ),
      );
    });
  });

  group('BUG-07 编码兜底', () {
    test('不可信字节抛 UNSUPPORTED_ENCODING 而不是静默接受', () {
      // 0x81 0x30 0x81 0x30 为 GB18030 四字节段，解码后大量替换字符。
      final bytes = Uint8List.fromList(
        List.generate(400, (i) => [0x81, 0x30, 0x81, 0x36][i % 4]),
      );
      expect(
        () => decodeAuto(bytes),
        throwsA(isA<UnsupportedEncodingException>()),
      );
      expect(
        () => ImportService.buildStage(bytes: bytes, fileName: 'bad.csv'),
        throwsA(
          isA<ImportParseException>().having(
            (e) => e.code,
            'code',
            ImportErrorCode.unsupportedEncoding,
          ),
        ),
      );
    });
  });

  group('BUG-08 错误明细脱敏', () {
    test('错误 detail 不保留明文金额/时间且截断 200 字', () {
      const mapper = RowMapper();
      const mapping = FieldMapping({
        SystemField.occurredAt: 0,
        SystemField.amount: 1,
      });

      final amountErrors = <ImportRowError>[];
      final badAmount = mapper.map(
        const RawRow(
          lineNo: 2,
          cells: ['2026-11-01 10:00:00', '12345678901234567890abc'],
        ),
        mapping,
        errorsOut: amountErrors,
      );
      expect(badAmount, isNull);
      expect(amountErrors.single.code, ImportErrorCode.badAmount);
      final amountDetail = amountErrors.single.detail!;
      expect(amountDetail, isNot(contains('1234567890')));
      expect(amountDetail.runes.length, lessThanOrEqualTo(200));

      final timeErrors = <ImportRowError>[];
      final badTime = mapper.map(
        const RawRow(
          lineNo: 3,
          cells: ['2026-99-99 99:99:99', '12.00'],
        ),
        mapping,
        errorsOut: timeErrors,
      );
      expect(badTime, isNull);
      expect(timeErrors.single.code, ImportErrorCode.badTime);
      final timeDetail = timeErrors.single.detail!;
      expect(timeDetail, isNot(contains('2026-99-99')));
      expect(timeDetail.runes.length, lessThanOrEqualTo(200));

      expect(redactDetail('x' * 300).runes.length, 200);
    });
  });

  group('BUG-09 外币剔除', () {
    test('月度/分类/资产/余额回填均跳过非 CNY', () {
      final txns = [
        const TxnSnapshot(
          amountMinor: -10000,
          direction: 'expense',
          occurredAtMs: 100,
          currency: 'CNY',
        ),
        const TxnSnapshot(
          amountMinor: -5000,
          direction: 'expense',
          occurredAtMs: 100,
          currency: 'USD',
        ),
      ];
      final monthly = BalanceCalculator.monthly(
        txns,
        monthStartMs: 0,
        monthEndMs: 200,
      );
      expect(monthly.expenseMinor, 10000);

      final shares = BalanceCalculator.categoryShares(txns);
      expect(shares.single.expenseMinor, 10000);

      final assets = BalanceCalculator.assets([
        const AccountSnapshot(
          id: 'a1',
          type: 'debit',
          balanceMinor: 100000,
          currency: 'CNY',
        ),
        const AccountSnapshot(
          id: 'a2',
          type: 'debit',
          balanceMinor: 50000,
          currency: 'USD',
        ),
      ]);
      expect(assets.totalAssetsMinor, 100000);

      final latest = BalanceCalculator.balanceFromLatest(
        txns: [
          const TxnSnapshotWithBalance(
            occurredAtMs: 100,
            balanceAfterMinor: 1000,
            currency: 'CNY',
          ),
          const TxnSnapshotWithBalance(
            occurredAtMs: 200,
            balanceAfterMinor: 500,
            currency: 'USD',
          ),
        ],
      );
      expect(latest, 1000);
    });
  });

  group('BUG-10 / FM9-02 重复计数与 unchanged', () {
    late AppDatabase db;
    late ImportService service;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.categoryDao.listAll();
      service = ImportService(db);
    });

    tearDown(() => db.close());

    test('文件内重复计入跳过、跨批次冲突记 DUP_HISTORY', () async {
      final bytes = _csv([_rowA, _rowA, _rowB]);
      final first = await service.analyze(bytes: bytes, fileName: 'dup.csv');
      expect(first.fileDuplicates, hasLength(1));
      expect(first.errors, isEmpty);

      final r1 = await service.commit(first);
      expect(r1.rowOk, 2);
      expect(r1.rowSkip, 1);
      expect(r1.rowFail, 0);
      expect(r1.status, ImportBatchStatus.success);

      final batch1 = (await db.importDao.batchById(r1.batchId))!;
      expect(batch1.rowSkip, 1);
      expect(batch1.rowFail, 0);
      final errors1 = await db.importDao.errorsOfBatch(r1.batchId);
      expect(
        errors1.where((e) => e.code == ImportErrorCode.dupInFile).length,
        1,
      );
      expect(errors1.where((e) => e.code == ImportErrorCode.dupHistory).length,
          0);

      // 同文件再次导入：全部为历史冲突 → 0 新增，状态 unchanged。
      final second = await service.analyze(bytes: bytes, fileName: 'dup.csv');
      final r2 = await service.commit(second);
      expect(r2.rowOk, 0);
      expect(r2.rowSkip, 3);
      expect(r2.rowFail, 0);
      expect(r2.status, ImportBatchStatus.unchanged);

      final errors2 = await db.importDao.errorsOfBatch(r2.batchId);
      expect(
        errors2.where((e) => e.code == ImportErrorCode.dupHistory).length,
        2,
      );
    });
  });

  group('BUG-11 通用 CSV 映射步', () {
    final complete = FieldMapping({
      for (final field in SystemField.values)
        field: field.required ? 0 : null,
    });

    test('启发式已完整命中时通用 CSV 仍需映射；标准模板不需要', () {
      expect(
        ImportService.requiresMappingPrompt(
          ImportFormat.csvGeneric,
          complete,
        ),
        isTrue,
      );
      expect(
        ImportService.requiresMappingPrompt(
          ImportFormat.csvStandard,
          complete,
        ),
        isFalse,
      );
      expect(
        ImportService.requiresMappingPrompt(
          ImportFormat.csvStandard,
          const FieldMapping(<SystemField, int?>{}),
        ),
        isTrue,
      );
    });
  });

  group('BUG-12 后台解析与临时副本', () {
    test('isolate 解析返回完整结果', () async {
      final job = await ImportParseJob.start(
        bytes: _csv([_rowA, _rowB]),
        fileName: 'iso.csv',
      );
      final stage = await job.result;
      expect(stage, isNotNull);
      expect(stage!.mapped.okCount, 2);
      expect(stage.parse.rowTotal, 2);
    });

    test('取消返回 null', () async {
      final buffer = StringBuffer('交易时间,金额\n');
      for (var i = 0; i < 50000; i++) {
        buffer.write('2026-11-01 10:00:00,1.00\n');
      }
      final job = await ImportParseJob.start(
        bytes: Uint8List.fromList(utf8.encode(buffer.toString())),
        fileName: 'cancel.csv',
      );
      job.cancel();
      expect(await job.result, isNull);
    });

    test('临时副本在结束/取消后删除', () async {
      final temp = ImportTempCopy();
      final file = await temp.create(_csv([_rowA]), 'temp.csv');
      expect(file.existsSync(), isTrue);
      await temp.dispose();
      expect(file.existsSync(), isFalse);
      expect(file.parent.existsSync(), isFalse);
    });
  });

  group('BUG-02 显隐状态恢复', () {
    test('冷启动从 amount_hidden / privacy_mode 恢复', () {
      FmAmountVisibility.restorePreferences(const {
        FmAmountVisibility.settingKey: '1',
        'privacy_mode': '0',
      });
      expect(FmAmountVisibility.hidden.value, isTrue);
      expect(FmAmountVisibility.privacyLocked.value, isFalse);

      FmAmountVisibility.restorePreferences(const {'privacy_mode': '1'});
      expect(FmAmountVisibility.hidden.value, isFalse);
      expect(FmAmountVisibility.privacyLocked.value, isTrue);

      FmAmountVisibility.restorePreferences(const {});
      expect(FmAmountVisibility.hidden.value, isFalse);
      expect(FmAmountVisibility.privacyLocked.value, isFalse);
    });
  });

  group('BUG-13 手势验证策略', () {
    test('加盐哈希校验与 5 次失败锁 60 秒', () {
      expect(
        SecurityAttempts.verify(
          code: '1234',
          salt: 's1',
          hash: sha256Hex('s1:1234'),
        ),
        isTrue,
      );
      expect(
        SecurityAttempts.verify(
          code: '0000',
          salt: 's1',
          hash: sha256Hex('s1:1234'),
        ),
        isFalse,
      );
      expect(
        SecurityAttempts.verify(code: '1234', salt: '', hash: 'x'),
        isFalse,
      );

      var count = 0;
      var lockUntil = 0;
      for (var i = 0; i < SecurityAttempts.maxFailures; i++) {
        final outcome = SecurityAttempts.nextFailure(
          failCount: count,
          nowMs: 1000,
        );
        count = outcome.failCount;
        lockUntil = outcome.lockUntilMs;
      }
      expect(count, 0);
      expect(lockUntil, 1000 + SecurityAttempts.lockDuration.inMilliseconds);
      expect(
        SecurityAttempts.isLocked(lockUntilMs: lockUntil, nowMs: 1000),
        isTrue,
      );
      expect(
        SecurityAttempts.isLocked(
          lockUntilMs: lockUntil,
          nowMs: lockUntil + 1,
        ),
        isFalse,
      );
    });
  });
}
