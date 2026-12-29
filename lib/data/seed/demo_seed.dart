/// 内置演示数据：逐笔取自参考 App（PersonalFinanceApp）的
/// `src/data/mockData.ts`（2026-12-29）。
///
/// - 80 笔收支（2026-01-01 ~ 2026-08-15），金额/日期/分类/描述与参考 App 一致；
/// - 1 个账户「平安储蓄卡」，余额 786.35（= 参考 App assetSummary.totalAssets）；
/// - 参考 App 的流水没有逐笔余额字段，且其金额本身不足以推出非负的逐笔余额
///   （如 8 月工资 16,030.35 当月房租 3,500 + 转出 16,000），所以演示流水
///   不写 balanceAfterMinor（账本行不显示「余额」），只保留账户余额 786.35；
/// - 仅在本地库为空（无账户、无流水、未写过种子标记）时写入，已有数据不覆盖。
library;

import 'package:drift/drift.dart';

import '../../core/fingerprint.dart';
import '../db/app_database.dart';

/// 种子版本标记（写入 app_settings）。版本号变化时才会重新考虑补种。
const String demoSeedSettingKey = 'demo_seed_version';
const String demoSeedVersion = '1';

const String demoAccountId = 'acct-demo-pingan';
const String demoAccountName = '平安储蓄卡';
const String demoAccountNumberMasked = '**** 4468';
const String demoAccountInstitution = '平安银行';

/// 账户余额（分）：786.35（参考 App assetSummary.totalAssets / 活期余额）。
const int demoAccountBalanceMinor = 78635;

/// 参考 App 的中文分类名 → FinMirror 系统分类 id。
const Map<String, String> demoCategoryIds = {
  '工资': 'salary',
  '报销': 'other_income',
  '住房': 'housing',
  '转账': 'transfer',
  '餐饮': 'food',
  '交通': 'transport',
  '通讯': 'communication',
  '购物': 'shopping',
  '娱乐': 'entertainment',
  '医疗': 'medical',
  '教育': 'education',
};

class DemoTxnSeed {
  const DemoTxnSeed(
    this.id,
    this.type,
    this.category,
    this.amountMinor,
    this.date,
    this.description,
  );

  /// 参考 App 的 id（t0801 等），入库时加 `demo-` 前缀。
  final String id;

  /// income | expense（参考 App 口径）
  final String type;

  /// 中文分类名（见 [demoCategoryIds]）
  final String category;

  /// 正数，单位分
  final int amountMinor;

  /// YYYY-MM-DD
  final String date;

  /// 参考 App 的描述，作为对方户名展示
  final String description;
}

/// 80 笔演示流水（顺序与 mockData.ts 一致：8 月 → 1 月）。
const List<DemoTxnSeed> demoTransactions = [
  // ── 8 月（13 笔）──
  DemoTxnSeed('t0801', 'income', '工资', 1603035, '2026-08-12', '8月工资'),
  DemoTxnSeed('t0802', 'income', '报销', 127752, '2026-08-14', '报销'),
  DemoTxnSeed('t0803', 'expense', '住房', 350000, '2026-08-12', '房租'),
  DemoTxnSeed('t0804', 'expense', '转账', 1600000, '2026-08-12', '转账给交通银行'),
  DemoTxnSeed('t0805', 'expense', '转账', 100000, '2026-08-13', '转账给交通银行'),
  DemoTxnSeed('t0806', 'expense', '转账', 30787, '2026-08-12', '剩余转至微信'),
  DemoTxnSeed('t0807', 'expense', '餐饮', 5200, '2026-08-15', '午餐外卖'),
  DemoTxnSeed('t0808', 'expense', '交通', 20000, '2026-08-13', '地铁充值'),
  DemoTxnSeed('t0809', 'expense', '通讯', 9900, '2026-08-10', '手机话费'),
  DemoTxnSeed('t0810', 'expense', '餐饮', 7800, '2026-08-08', '聚餐'),
  DemoTxnSeed('t0811', 'expense', '购物', 35600, '2026-08-06', '超市购物'),
  DemoTxnSeed('t0812', 'expense', '交通', 3500, '2026-08-04', '打车'),
  DemoTxnSeed('t0813', 'expense', '娱乐', 16800, '2026-08-02', '电影票'),
  // ── 7 月（16 笔）──
  DemoTxnSeed('t0701', 'income', '工资', 1773925, '2026-07-12', '7月工资'),
  DemoTxnSeed('t0702', 'expense', '住房', 350000, '2026-07-12', '房租'),
  DemoTxnSeed('t0703', 'expense', '转账', 1700000, '2026-07-12', '转账给交通银行'),
  DemoTxnSeed('t0704', 'expense', '转账', 73925, '2026-07-12', '剩余转至微信'),
  DemoTxnSeed('t0705', 'expense', '餐饮', 4500, '2026-07-15', '午餐外卖'),
  DemoTxnSeed('t0706', 'expense', '购物', 129900, '2026-07-13', '数码配件'),
  DemoTxnSeed('t0707', 'expense', '交通', 20000, '2026-07-14', '地铁充值'),
  DemoTxnSeed('t0708', 'expense', '娱乐', 12800, '2026-07-11', '电影票'),
  DemoTxnSeed('t0709', 'expense', '通讯', 9900, '2026-07-10', '手机话费'),
  DemoTxnSeed('t0710', 'expense', '餐饮', 8600, '2026-07-09', '聚餐'),
  DemoTxnSeed('t0711', 'expense', '医疗', 35000, '2026-07-08', '体检'),
  DemoTxnSeed('t0712', 'expense', '购物', 56800, '2026-07-06', '超市购物'),
  DemoTxnSeed('t0713', 'expense', '餐饮', 3200, '2026-07-05', '早餐'),
  DemoTxnSeed('t0714', 'expense', '交通', 2800, '2026-07-04', '打车'),
  DemoTxnSeed('t0715', 'expense', '娱乐', 25800, '2026-07-02', '游戏充值'),
  DemoTxnSeed('t0716', 'expense', '转账', 1000000, '2026-07-01', '转账给家人'),
  // ── 6 月（10 笔）──
  DemoTxnSeed('t0601', 'income', '工资', 1670000, '2026-06-12', '6月工资'),
  DemoTxnSeed('t0602', 'expense', '住房', 350000, '2026-06-12', '房租'),
  DemoTxnSeed('t0603', 'expense', '转账', 1600000, '2026-06-12', '转账给交通银行'),
  DemoTxnSeed('t0604', 'expense', '转账', 70000, '2026-06-12', '剩余转至微信'),
  DemoTxnSeed('t0605', 'expense', '购物', 189900, '2026-06-11', '家电'),
  DemoTxnSeed('t0606', 'expense', '餐饮', 120000, '2026-06-10', '本月餐饮汇总'),
  DemoTxnSeed('t0607', 'expense', '交通', 38000, '2026-06-08', '通勤交通'),
  DemoTxnSeed('t0608', 'expense', '教育', 200000, '2026-06-05', '在线课程'),
  DemoTxnSeed('t0609', 'expense', '通讯', 9900, '2026-06-03', '手机话费'),
  DemoTxnSeed('t0610', 'expense', '转账', 700000, '2026-06-01', '转账给家人'),
  // ── 5 月（9 笔）──
  DemoTxnSeed('t0501', 'income', '工资', 1660500, '2026-05-12', '5月工资'),
  DemoTxnSeed('t0502', 'expense', '住房', 350000, '2026-05-12', '房租'),
  DemoTxnSeed('t0503', 'expense', '转账', 1600000, '2026-05-12', '转账给交通银行'),
  DemoTxnSeed('t0504', 'expense', '转账', 60500, '2026-05-12', '剩余转至微信'),
  DemoTxnSeed('t0505', 'expense', '餐饮', 150000, '2026-05-10', '本月餐饮'),
  DemoTxnSeed('t0506', 'expense', '交通', 35000, '2026-05-08', '通勤+出差'),
  DemoTxnSeed('t0507', 'expense', '购物', 220000, '2026-05-05', '服装'),
  DemoTxnSeed('t0508', 'expense', '医疗', 68000, '2026-05-03', '牙科'),
  DemoTxnSeed('t0509', 'expense', '转账', 800000, '2026-05-01', '转账给家人'),
  // ── 4 月（8 笔）──
  DemoTxnSeed('t0401', 'income', '工资', 1630000, '2026-04-12', '4月工资'),
  DemoTxnSeed('t0402', 'expense', '住房', 350000, '2026-04-12', '房租'),
  DemoTxnSeed('t0403', 'expense', '转账', 1600000, '2026-04-12', '转账给交通银行'),
  DemoTxnSeed('t0404', 'expense', '转账', 30000, '2026-04-12', '剩余转至微信'),
  DemoTxnSeed('t0405', 'expense', '餐饮', 135000, '2026-04-10', '本月餐饮'),
  DemoTxnSeed('t0406', 'expense', '购物', 98000, '2026-04-06', '日常用品'),
  DemoTxnSeed('t0407', 'expense', '娱乐', 45000, '2026-04-03', '演唱会门票'),
  DemoTxnSeed('t0408', 'expense', '转账', 900000, '2026-04-01', '转账给家人'),
  // ── 3 月（8 笔）──
  DemoTxnSeed('t0301', 'income', '工资', 1670000, '2026-03-12', '3月工资'),
  DemoTxnSeed('t0302', 'expense', '住房', 350000, '2026-03-12', '房租'),
  DemoTxnSeed('t0303', 'expense', '转账', 1600000, '2026-03-12', '转账给交通银行'),
  DemoTxnSeed('t0304', 'expense', '转账', 70000, '2026-03-12', '剩余转至微信'),
  DemoTxnSeed('t0305', 'expense', '购物', 350000, '2026-03-08', '电子产品'),
  DemoTxnSeed('t0306', 'expense', '餐饮', 160000, '2026-03-05', '本月餐饮'),
  DemoTxnSeed('t0307', 'expense', '交通', 42000, '2026-03-03', '通勤交通'),
  DemoTxnSeed('t0308', 'expense', '转账', 750000, '2026-03-01', '转账给家人'),
  // ── 2 月（8 笔）──
  DemoTxnSeed('t0201', 'income', '工资', 1630000, '2026-02-12', '2月工资'),
  DemoTxnSeed('t0202', 'expense', '购物', 10000, '2026-02-12', '房租'),
  DemoTxnSeed('t0203', 'expense', '转账', 1600000, '2026-02-12', '转账给交通银行'),
  DemoTxnSeed('t0204', 'expense', '转账', 30000, '2026-02-12', '剩余转至微信'),
  DemoTxnSeed('t0205', 'expense', '购物', 42000, '2026-02-08', '春节购物'),
  DemoTxnSeed('t0206', 'expense', '餐饮', 25000, '2026-02-05', '春节聚餐'),
  DemoTxnSeed('t0207', 'expense', '交通', 12000, '2026-02-03', '春运往返'),
  DemoTxnSeed('t0208', 'expense', '转账', 50000, '2026-02-01', '春节红包'),
  // ── 1 月（8 笔）──
  DemoTxnSeed('t0101', 'income', '工资', 1690000, '2026-01-12', '1月工资'),
  DemoTxnSeed('t0102', 'expense', '购物', 35000, '2026-01-12', '房租'),
  DemoTxnSeed('t0103', 'expense', '转账', 1600000, '2026-01-12', '转账给交通银行'),
  DemoTxnSeed('t0104', 'expense', '转账', 90000, '2026-01-12', '剩余转至微信'),
  DemoTxnSeed('t0105', 'expense', '购物', 320000, '2026-01-08', '年货采购'),
  DemoTxnSeed('t0106', 'expense', '餐饮', 180000, '2026-01-05', '本月餐饮'),
  DemoTxnSeed('t0107', 'expense', '娱乐', 68000, '2026-01-03', '元旦出游'),
  DemoTxnSeed('t0108', 'expense', '转账', 800000, '2026-01-01', '转账给家人'),
];

/// 参考 App 的日期 → 本地时间当日 12:00 的毫秒时间戳。
int demoOccurredAtMs(String date) {
  final parts = date.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2], 12).millisecondsSinceEpoch;
}

/// 分类名 → direction：收入 → income；分类「转账」→ transfer；其余 → expense。
String demoDirection(DemoTxnSeed s) {
  if (s.type == 'income') return 'income';
  if (s.category == '转账') return 'transfer';
  return 'expense';
}

String _demoTypeLabel(DemoTxnSeed s) {
  if (s.type == 'income') return '收入';
  if (s.category == '转账') return '转账';
  return '消费';
}

/// 本地库为空时写入内置演示数据；已有数据或已写过种子标记则不动。
///
/// 由 [AppDatabase] 的 beforeOpen 调用（仅正式库，测试库默认不调用）。
Future<void> seedDemoDataIfNeeded(AppDatabase db) async {
  final seeded = await db.settingsDao.get(demoSeedSettingKey);
  if (seeded == demoSeedVersion) return;

  final now = DateTime.now().millisecondsSinceEpoch;
  final accounts = await db.accountDao.listAll(includeArchived: true);
  final txnCount = await db.txnDao.countActive();
  if (accounts.isNotEmpty || txnCount > 0) {
    // 已有用户/演示数据：不覆盖，只记标记，避免下次再检查。
    await db.settingsDao.set(demoSeedSettingKey, demoSeedVersion, now);
    return;
  }

  final sorted = [...demoTransactions]
    ..sort((a, b) {
      final byDate = demoOccurredAtMs(a.date).compareTo(demoOccurredAtMs(b.date));
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });

  final companions = <TxnTableCompanion>[];
  for (final s in sorted) {
    final direction = demoDirection(s);
    final amountMinor =
        s.type == 'income' ? s.amountMinor : -s.amountMinor;
    final occurredAt = demoOccurredAtMs(s.date);
    companions.add(
      TxnTableCompanion.insert(
        id: 'demo-${s.id}',
        accountId: demoAccountId,
        occurredAt: occurredAt,
        amountMinor: amountMinor,
        direction: direction,
        type: Value(_demoTypeLabel(s)),
        counterparty: Value(s.description),
        note: Value(s.category),
        categoryId: Value(demoCategoryIds[s.category]),
        source: 'import',
        fingerprint: buildFingerprint(
          accountKey: demoAccountId,
          occurredAtMs: occurredAt,
          amountMinor: amountMinor,
          counterparty: s.description,
          note: s.category,
        ),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  await db.batch((b) {
    b.insertAll(db.accountTable, [
      AccountTableCompanion.insert(
        id: demoAccountId,
        name: demoAccountName,
        numberMasked: const Value(demoAccountNumberMasked),
        institution: const Value(demoAccountInstitution),
        type: 'debit',
        balanceMinor: const Value(demoAccountBalanceMinor),
        colorIndex: const Value(0),
        sortOrder: const Value(0),
        isArchived: const Value(0),
        createdAt: now,
        updatedAt: now,
      ),
    ]);
    b.insertAll(db.txnTable, companions);
  });
  await db.settingsDao.set(demoSeedSettingKey, demoSeedVersion, now);
}
