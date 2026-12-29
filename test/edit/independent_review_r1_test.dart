// 独立评审 r1 专用：直接对 finmirror.sqlite 演示库的副本跑口令服务、
// editTxnAmount 级联、AmountEditImport 三态计数，断言全部走真实行数据。
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/import/amount_edit_import.dart';
import 'package:finmirror/data/models/import_models.dart';
import 'package:finmirror/data/repository.dart';
import 'package:finmirror/features/edit/edit_pin_service.dart';

// 2026-12-29：App 改为空库启动时写入内置演示数据（80 笔 mockData 流水），
// 原 15 笔场景演示库（txn-scen-00..14 / acct-4468-demo）挪到此处保留，
// 本评审测试的数据源改指向它；断言未改。
const realDb = r'D:/Users/Documents/finmirror-demo-15rows-20261229.sqlite';

void main() {
  const acct = 'acct-4468-demo';

  group('独立复核：口令门禁（真实库副本）', () {
    late File copy;
    late AppDatabase db;
    late FmRepository repo;
    late EditPinService svc;

    setUp(() async {
      copy = File('${realDb}_reviewcopy');
      if (copy.existsSync()) copy.deleteSync();
      File(realDb).copySync(copy.path);
      db = AppDatabase.forTesting(NativeDatabase(copy));
      repo = FmRepository(db);
      await db.categoryDao.listAll();
      svc = EditPinService(repo);
    });
    tearDown(() async {
      await db.close();
      if (copy.existsSync()) copy.deleteSync();
    });

    test('真实库初始无口令；设置后只存加盐哈希；错误口令进不去', () async {
      expect(await svc.hasPin(), isFalse, reason: '演示库不应预置口令');
      await svc.setPin('446810');
      expect(await svc.hasPin(), isTrue);
      final s = await repo.settings();
      final hash = s[EditPinKeys.hash]!;
      expect(hash, isNot(contains('446810')));
      expect(hash.length, 64);
      expect(s[EditPinKeys.salt]!.isNotEmpty, isTrue);
      // 错误口令拒绝，且写入失败计数（真实 app_settings 行）。
      expect(await svc.verify('000000'), isFalse);
      expect((await repo.settings())[EditPinKeys.failCount], '1');
      expect(await svc.verify('446810'), isTrue);
      expect((await repo.settings())[EditPinKeys.failCount], '0');
    });

    test('错 5 次锁定，锁定期内正确口令也拒绝', () async {
      await svc.setPin('446810');
      for (var i = 0; i < 5; i++) {
        expect(await svc.verify('111111'), isFalse, reason: '第 ${i + 1} 次');
      }
      expect(await svc.verify('446810'), isFalse, reason: '锁定期内');
      final s = await repo.settings();
      expect(int.parse(s[EditPinKeys.lockUntil]!),
          greaterThan(DateTime.now().millisecondsSinceEpoch));
    });
  });

  group('独立复核：改一笔金额后行级级联（真实库副本）', () {
    late File copy;
    late AppDatabase db;
    late FmRepository repo;

    setUp(() async {
      copy = File('${realDb}_reviewcopy2');
      if (copy.existsSync()) copy.deleteSync();
      File(realDb).copySync(copy.path);
      db = AppDatabase.forTesting(NativeDatabase(copy));
      repo = FmRepository(db);
      await db.categoryDao.listAll();
    });
    tearDown(() async {
      await db.close();
      if (copy.existsSync()) copy.deleteSync();
    });

    test('txn-scen-13 改金额 -11000→-9000：其后平移 +200，账户对平', () async {
      final before = await (db.select(db.accountTable)
            ..where((t) => t.id.equals(acct)))
          .getSingle();
      final balBefore = before.balanceMinor; // 3099369
      final t12 = await repo.txnById('txn-scen-12');
      final t13 = await repo.txnById('txn-scen-13');
      final t14 = await repo.txnById('txn-scen-14');
      expect(t13!.amountMinor, -1100000);
      expect(t12!.balanceAfterMinor, 4229715);
      expect(t14!.balanceAfterMinor, 3099369);

      final delta =
          await repo.editTxnAmount('txn-scen-13', newAmountMinor: -900000);
      expect(delta, 200000);

      final t12b = await repo.txnById('txn-scen-12');
      final t13b = await repo.txnById('txn-scen-13');
      final t14b = await repo.txnById('txn-scen-14');
      expect(t12b!.balanceAfterMinor, 4229715, reason: '该笔之前不动');
      expect(t13b!.balanceAfterMinor, 3329715, reason: '自身 +200000');
      expect(t14b!.balanceAfterMinor, 3299369, reason: '其后 +200000');
      final after = await (db.select(db.accountTable)
            ..where((t) => t.id.equals(acct)))
          .getSingle();
      expect(after.balanceMinor, balBefore + 200000);
      // 总资产（账户表求和口径）同步：所有账户余额之和 = 各账户最新余额。
      final accounts = await db.accountDao.listAll(includeArchived: true);
      expect(accounts.singleWhere((a) => a.id == acct).balanceMinor, 3299369);
    });
  });

  group('独立复核：导入改金额三态计数 + 级联（真实库副本）', () {
    late File copy;
    late AppDatabase db;
    late FmRepository repo;
    late AmountEditImport engine;

    setUp(() async {
      copy = File('${realDb}_reviewcopy3');
      if (copy.existsSync()) copy.deleteSync();
      File(realDb).copySync(copy.path);
      db = AppDatabase.forTesting(NativeDatabase(copy));
      repo = FmRepository(db);
      await db.categoryDao.listAll();
      engine = AmountEditImport(db);
    });
    tearDown(() async {
      await db.close();
      if (copy.existsSync()) copy.deleteSync();
    });

    test('更新1（真实行 txn-scen-14）/插入1/失败1，链与账户对平', () async {
      final t14 = await repo.txnById('txn-scen-14');
      expect(t14!.amountMinor, -30346);
      // 用真实存储的对方户名/账户名字符串构造 CSV（匹配键=同日+同对方；
      // 账户按名称解析，演示库的卡号哈希不可逆推）。
      final cp = t14.counterparty!;
      final accName = (await (db.select(db.accountTable)
              ..where((t) => t.id.equals(acct)))
          .getSingle())
          .name;
      const header = '交易时间,交易类型,收支方向,金额,账户号,账户名称,对方户名,'
          '对方账号,备注,分类,币种';
      final csv = [
        header,
        // 匹配 txn-scen-14（2026-11-15 19:30, 同对方）：303.46 → 353.46（-50.00）
        '2026-11-15 19:30,消费,支出,353.46,,$accName,$cp,,,商超,CNY',
        // 未匹配 → 插入（11-20 在链尾之后）
        '2026-11-20 12:00,消费,支出,100.00,,$accName,评审新增对方,,,购物,CNY',
        // 解析失败
        '2026-11-21 09:00,消费,支出,abc,,$accName,失败行,,,其他,CNY',
      ].join('\n');
      final r = await engine.commit(
        bytes: Uint8List.fromList(utf8.encode('$csv\n')),
        fileName: 'review_amount_edit.csv',
      );
      expect(r.updated, 1);
      expect(r.inserted, 1);
      expect(r.failed, 1);

      final t14b = await repo.txnById('txn-scen-14');
      expect(t14b!.amountMinor, -35346, reason: '303.46→353.46 即 -5000 分');
      expect(t14b.balanceAfterMinor, 3094369, reason: '链尾自平移 -5000');
      // 账户余额 = 最新一笔（插入行 11-20）：3094369-10000
      final acc = await (db.select(db.accountTable)
            ..where((t) => t.id.equals(acct)))
          .getSingle();
      expect(acc.balanceMinor, 3084369);
      final inserted = (await repo.transactions(const TxnFilter(
              accountId: acct, limit: 200)))
          .firstWhere((t) => t.counterparty == '评审新增对方');
      expect(inserted.source, 'import');
      expect(inserted.balanceAfterMinor, 3084369);
      expect(inserted.importBatchId, r.batchId);
      // 批次计数：rowOk=新增 rowSkip=更新 rowFail=失败
      final batch = (await db.importDao.batchById(r.batchId))!;
      expect(batch.rowOk, 1);
      expect(batch.rowSkip, 1);
      expect(batch.rowFail, 1);
      final errors = await db.importDao.errorsOfBatch(r.batchId);
      expect(errors.any((e) => e.code == ImportErrorCode.badAmount), isTrue);
    });
  });
}
