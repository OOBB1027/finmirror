import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/data/db/app_database.dart';
import 'package:finmirror/data/repository.dart';
import 'package:finmirror/features/edit/edit_pin_service.dart';
import 'package:finmirror/features/edit/edit_services.dart';

/// 独立评审 r2 证据测试：只信代码/数据库断言，不信开发自述。
/// R2-1 = r1 修复后新发现的回归缺口（转账行编辑符号翻转）。
/// R2-2 = r1 已修项（口令 5 次锁定阈值）的回归锁定。
void main() {
  group('R2-1 转账行编辑符号（走查 rev2_s5 发现）', () {
    test('转账行改金额：UI 保存路径 editSignedAmount 应保持出款为负', () {
      // 走查复现：种子转账行 amountMinor=-1100000（出款）。
      // 编辑页加载为 abs()=11000.00，走查者输入 12000.00（正数），方向仍选「转账」。
      // 保存走 editSignedAmount(1200000, 'transfer') → 期望仍是出款 -1200000。
      final minor = parseAmountField('12000.00')!;
      final signed = editSignedAmount(minor, 'transfer');
      expect(
        signed,
        -1200000,
        reason: '转账是出款流水，编辑后必须保持负号；'
            '当前 core/money.dart applyDirectionSign 的 transfer 分支原样返回正数，'
            '导致符号翻转、余额链反向平移'
            '（走查 rev2_s5_09：-11000→+12000、余额 31297.15→54297.15，'
            '实际应只 +1000 元差值）。',
      );
    });

    test('repository 层：转账行按 UI 路径改金额后仍为负、级联方向正确', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = FmRepository(db);
      await db.accountDao.upsert(AccountTableCompanion.insert(
        id: 'a1',
        name: '平安储蓄卡',
        type: 'debit',
        balanceMinor: const Value(3099369),
        createdAt: 0,
        updatedAt: 0,
      ));
      // 复刻演示库 txn-scen-12/13/14：工资 + 转账出款 -11000 + 消费 -303.46
      Future<void> txn(String id, int amount, int ms, int bal,
              {String dir = 'expense'}) =>
          db.txnDao.insertOne(TxnTableCompanion.insert(
            id: id,
            accountId: 'a1',
            occurredAt: ms,
            amountMinor: amount,
            direction: dir,
            balanceAfterMinor: Value(bal),
            source: 'import',
            fingerprint: 'fp-$id',
            createdAt: 0,
            updatedAt: 0,
          ));
      await txn('t12', 1605050, 1000, 4229715, dir: 'income');
      await txn('t13', -1100000, 2000, 3129715, dir: 'transfer');
      await txn('t14', -30346, 3000, 3099369);

      // UI 保存路径：editSignedAmount(parse('12000.00'), 'transfer') → editTxnAmount。
      final signed = editSignedAmount(parseAmountField('12000.00')!, 'transfer');
      await repo.editTxnAmount('t13',
          newAmountMinor: signed, direction: 'transfer');

      final t13 = (await repo.txnById('t13'))!;
      expect(t13.amountMinor, -1200000, reason: '转账改金额后必须仍为出款（负）');
      // 出款 11000 元 → 12000 元：该笔多支出 1000 元 → 其后各笔余额 -100000。
      expect(t13.balanceAfterMinor, 3029715);
      expect((await repo.txnById('t14'))!.balanceAfterMinor, 2999369);
      await db.close();
    });
  });

  group('R2-2 口令 5 次锁定阈值（规格 §三.2）回归锁定', () {
    test('连续 5 次失败后锁定，锁定期内正确口令也被拒', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = FmRepository(db);
      await db.categoryDao.listAll();
      final svc = EditPinService(repo);
      await svc.setPin('123456');
      for (var i = 0; i < 5; i++) {
        expect(await svc.verify('000000'), isFalse, reason: '第 ${i + 1} 次错误口令');
      }
      // 第 5 次后应已锁定：即使口令正确也拒绝。
      expect(await svc.verify('123456'), isFalse,
          reason: '5 次失败后应锁定；阈值若变化需走契约变更记录');
      await db.close();
    });
  });
}
