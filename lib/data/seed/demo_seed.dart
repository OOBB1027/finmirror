/// 内置演示数据（v4，2027-01-01）：按李赛给的平安银行流水 CSV 重排。
///
/// - 工资 24 笔（2025-01 ~ 2026-12，每月 12 号，合计 403,930.00）：金额按
///   `平安银行流水_2025-2026.csv`；CSV 没时间 → 统一 20:00（11-12 保留截图真
///   时间 20:34:20 与真流水号）；李赛 2027-01-01 定「工资每月 12 号到账，
///   不要有其它日期，金额不要按截图来，按照 CSV 来」；
/// - 报销 4 笔（2026-05/06/11/12 的 15 号，合计 13,285.49）：CSV 里的报销收入，
///   分类「报销」（演示自定义分类 demo_cat_reimburse）；
/// - 转账 50 笔，全部只转给张园园（2026 按 CSV 14 笔、2025 按 CSV 12 笔、
///   2024/2023 各补 12 笔，每月 12 号 16000、偶尔 15000）——李赛 2027-01-01 定
///   「只能有给张园园转账的记录，其他人的一律不要出现」「25 年、24 年、23 年的
///   转账记录也要有」；2026-01 CSV 与截图都没有转账 → 不编；
/// - 真实消费 11 笔（含 1 笔退款，来自 `00-场景01` 明细截图）；
/// - 居家消费（另编，10 个日常分类）：李赛 2026-12-31 定「真实的消费可以进明细，
///   还要编造这类明细，不能出现电影、游戏」——不含娱乐/电影/游戏任何消费；
/// - 账户「平安储蓄卡」余额 283.54（28354 分）——李赛 2027-01-01 定
///   「我的资产金额改为 283.54」（此前 v3 是 1,020.78）；
/// - 不再写逐笔余额（txn 表 balanceAfterMinor 全为空）：李赛 2026-12-31 定
///   「都不显示余额，也不要有余额这个字段」——库列保留给导入/编辑逻辑用；
/// - 截图/CSV 没有的流水号 / 银联指令号 / 对方卡号按固定规则编（同一结构位数）：
///   李赛 2026-12-31 定「编吧」；有截图真值的原样保留；
/// - 演示库写入时预置编辑口令（只存盐 + 哈希，不存明文；李赛 2027-01-01 定
///   「编辑的口令改为1027」）；用户自己的库不动；
/// - 版本 4：旧的 v1/v2/v3 演示库（只有演示账户 + demo- 开头流水）启动时自动清掉
///   换新；只要有一条不是 demo- 开头的流水（用户自己记的账），就什么都不动。
library;

import 'package:drift/drift.dart';

import '../../core/fingerprint.dart';
import '../../core/sha256.dart';
import '../db/app_database.dart';

/// 种子版本标记（写入 app_settings）。版本号变化才会重新考虑补种 / 换数据。
const String demoSeedSettingKey = 'demo_seed_version';
const String demoSeedVersion = '4';

const String demoAccountId = 'acct-demo-pingan';
const String demoAccountName = '平安储蓄卡';
const String demoAccountNumberMasked = '**** 4468';
const String demoAccountInstitution = '平安银行';

/// 账户余额（分）：283.54。李赛 2027-01-01 定「我的资产金额改为 283.54」。
const int demoAccountBalanceMinor = 28354;

/// 演示库预置的编辑口令（只存盐 + 哈希，与 EditPinKeys 同名键）。
/// 与 lib/features/edit/edit_pin_service.dart 的 EditPinKeys 保持一致；
/// 数据层不依赖页面层所以直接写字面量。
const String _demoEditPinSaltKey = 'editpin.salt';
const String _demoEditPinHashKey = 'editpin.hash';
const String _demoEditPinFailCountKey = 'editpin.fail_count';
const String _demoEditPinLockUntilKey = 'editpin.lock_until';

/// 演示库编辑口令的固定盐（16 位 hex，与 EditPinService.setPin 同格式）。
const String _demoEditPinSalt = 'fmdemo0303a17c2e';

/// 演示库编辑口令明文（李赛 2027-01-01 定）。只用于算哈希，不落文档/日志。
const String _demoEditPinCode = '1027';

// ── 演示用自定义分类（isSystem=0，只随演示数据写入，不动 13 个系统分类）──
const String demoCatFood = 'demo_cat_food';
const String demoCatOnline = 'demo_cat_online';
const String demoCatParenting = 'demo_cat_parenting';
const String demoCatMarket = 'demo_cat_market';
const String demoCatHealth = 'demo_cat_health';
const String demoCatDaily = 'demo_cat_daily';
const String demoCatCulture = 'demo_cat_culture';
const String demoCatTravel = 'demo_cat_travel';
const String demoCatTopup = 'demo_cat_topup';
const String demoCatFashion = 'demo_cat_fashion';
const String demoCatRefund = 'demo_cat_refund';
const String demoCatTransfer = 'demo_cat_transfer';
const String demoCatReimburse = 'demo_cat_reimburse';

class DemoCategorySeed {
  const DemoCategorySeed(
    this.id,
    this.name,
    this.kind,
    this.icon,
    this.colorIndex,
    this.sortOrder,
  );

  final String id;
  final String name;

  /// expense | income
  final String kind;
  final String icon;
  final int colorIndex;
  final int sortOrder;
}

/// 演示数据的自定义分类（参考 App 明细截图里的分类名）。
const List<DemoCategorySeed> demoCategories = [
  DemoCategorySeed(demoCatFood, '餐饮美食', 'expense', 'restaurant', 1, 21),
  DemoCategorySeed(demoCatOnline, '网络购物', 'expense', 'shopping_bag', 3, 22),
  DemoCategorySeed(demoCatParenting, '亲子', 'expense', 'child_care', 5, 23),
  DemoCategorySeed(demoCatMarket, '商超便利', 'expense', 'store', 2, 24),
  DemoCategorySeed(demoCatHealth, '健康', 'expense', 'hospital', 6, 25),
  DemoCategorySeed(demoCatDaily, '日常生活', 'expense', 'home', 4, 26),
  DemoCategorySeed(demoCatCulture, '文教娱乐', 'expense', 'school', 7, 27),
  DemoCategorySeed(demoCatTravel, '出行', 'expense', 'commute', 2, 28),
  DemoCategorySeed(demoCatTopup, '充值缴费', 'expense', 'phone', 8, 29),
  DemoCategorySeed(demoCatFashion, '服饰美容', 'expense', 'checkroom', 5, 30),
  DemoCategorySeed(demoCatRefund, '退款', 'income', 'assignment_return', 12, 31),
  DemoCategorySeed(demoCatTransfer, '转给他人', 'expense', 'swap', 11, 32),
  DemoCategorySeed(demoCatReimburse, '报销', 'income', 'receipt_long', 9, 33),
];

class DemoTxnSeed {
  const DemoTxnSeed({
    required this.time,
    required this.amountMinor,
    required this.direction,
    required this.categoryId,
    required this.counterparty,
    this.counterpartyAcct,
    this.counterpartyBank,
    this.serialNo,
    this.unionpayNo,
    this.note,
  });

  /// 本地时间 'YYYY-MM-DD HH:mm' 或 'YYYY-MM-DD HH:mm:ss'。
  final String time;

  /// 有符号金额（分）：收入 / 退款 > 0，支出 / 转账 < 0。
  final int amountMinor;

  /// income | expense | transfer | refund
  final String direction;

  /// 分类表 id（系统分类如 salary / shopping，或 [demoCategories] 里的 demo_cat_*）。
  final String categoryId;

  /// 对方户名（工资 = 公司名；转账 = 收款人名；消费 = 商户名）。
  final String counterparty;
  final String? counterpartyAcct;
  final String? counterpartyBank;
  final String? serialNo;
  final String? unionpayNo;

  /// 用户备注：这批数据全空（分类名从分类表取，不再塞 note）。
  final String? note;
}

/// 本地时间字符串 → 毫秒时间戳（秒缺省为 0）。
int demoOccurredAtMs(String time) {
  final p = time.split(RegExp(r'[- :]')).map(int.parse).toList();
  final sec = p.length > 5 ? p[5] : 0;
  return DateTime(p[0], p[1], p[2], p[3], p[4], sec).millisecondsSinceEpoch;
}

// ── 编号的固定格式（与截图真号位数一致）────────────────────────

/// 确定性数字串（LCG）：截图没有的流水号 / 银联指令号 / 对方卡号用。
String demoFakeDigits(int seed, int length) {
  var x = (seed * 2654435761 + 1013904223) & 0x7fffffff;
  final b = StringBuffer();
  for (var i = 0; i < length; i++) {
    x = (x * 1103515245 + 12345) & 0x7fffffff;
    b.write((x >> 16) % 10);
  }
  return b.toString();
}

String _yyMMdd(String time) => time.substring(2, 10).replaceAll('-', '');

/// 银行流水号 22 位 = 872080 + 年月日 + 10 位；
/// 截图真号 8720802611126608776434（11-12 20:34 工资）就是这个结构。
String _fabBankSerial(String time, int seed) =>
    '872080${_yyMMdd(time)}${demoFakeDigits(seed, 10)}';

/// 转账流水号 31 位 = 年月日 + 116 + 0000000 + 15 位；
/// 截图真号 2611131160000000473458938080526（11-13 21:47 转账）就是这个结构。
String _fabTransferSerial(String time, int seed) =>
    '${_yyMMdd(time)}1160000000${demoFakeDigits(seed, 15)}';

/// 银联指令号 21 位 = 601 + 18 位；截图真号 601847515026882943766。
String _fabUpi(int seed) => '601${demoFakeDigits(seed, 18)}';

/// 对方卡号掩码（卡号本身截图未给，按统一格式编）。
String _fabAcct(int seed) => '1102 **** **** ${demoFakeDigits(seed, 4)}';

// ── 工资 24 笔（CSV，收入，分类「工资」，全部每月 12 号）───────────
// CSV 时间为空 → 统一 20:00；2026-11-12 保留截图真时间 20:34:20（金额按 CSV
// 改 16,160.00，原截图 16,050.50 作废）。

const String _salaryCounterparty = '智新控制系统有限公司';
const String _salaryCounterpartyAcct = '1500 **** **** 4307';
const String _salaryCounterpartyBank = '平安银行';

const List<(String, int)> _salaryRows = [
  ('2025-01-12 20:00', 1770000),
  ('2025-02-12 20:00', 1744000),
  ('2025-03-12 20:00', 1735000),
  ('2025-04-12 20:00', 1715000),
  ('2025-05-12 20:00', 1709000),
  ('2025-06-12 20:00', 1694000),
  ('2025-07-12 20:00', 1671000),
  ('2025-08-12 20:00', 1663000),
  ('2025-09-12 20:00', 1644000),
  ('2025-10-12 20:00', 1633000),
  ('2025-11-12 20:00', 1611000),
  ('2025-12-12 20:00', 1580000),
  ('2026-01-12 20:00', 1770000),
  ('2026-02-12 20:00', 1750000),
  ('2026-03-12 20:00', 1738000),
  ('2026-04-12 20:00', 1722000),
  ('2026-05-12 20:00', 1712000),
  ('2026-06-12 20:00', 1704000),
  ('2026-07-12 20:00', 1680000),
  ('2026-08-12 20:00', 1667000),
  ('2026-09-12 20:00', 1648000),
  ('2026-10-12 20:00', 1637000),
  ('2026-11-12 20:34:20', 1616000),
  ('2026-12-12 20:00', 1580000),
];

/// 2026-11-12 20:34 那笔（截图有秒 :20、有流水号真值）。
const String _salaryRealSerialTime = '2026-11-12 20:34:20';
const String _salaryRealSerial = '8720802611126608776434';

final List<DemoTxnSeed> demoSalaryTransactions = [
  for (var i = 0; i < _salaryRows.length; i++)
    DemoTxnSeed(
      time: _salaryRows[i].$1,
      amountMinor: _salaryRows[i].$2,
      direction: 'income',
      categoryId: 'salary',
      counterparty: _salaryCounterparty,
      counterpartyAcct: _salaryCounterpartyAcct,
      counterpartyBank: _salaryCounterpartyBank,
      serialNo: _salaryRows[i].$1 == _salaryRealSerialTime
          ? _salaryRealSerial
          : _fabBankSerial(_salaryRows[i].$1, 101 + i),
    ),
];

// ── 报销 4 笔（CSV 收入行，分类「报销」，对方同工资公司）─────────
// CSV 时间为空 → 统一 15:00（CSV 备注：日期按当月 15 日占位）。

const List<(String, int)> _reimburseRows = [
  ('2026-05-15 15:00', 399000),
  ('2026-06-15 15:00', 127752),
  ('2026-11-15 15:00', 529259),
  ('2026-12-15 15:00', 272538),
];

final List<DemoTxnSeed> demoReimburseTransactions = [
  for (var i = 0; i < _reimburseRows.length; i++)
    DemoTxnSeed(
      time: _reimburseRows[i].$1,
      amountMinor: _reimburseRows[i].$2,
      direction: 'income',
      categoryId: demoCatReimburse,
      counterparty: _salaryCounterparty,
      counterpartyAcct: _salaryCounterpartyAcct,
      counterpartyBank: _salaryCounterpartyBank,
      serialNo: _fabBankSerial(_reimburseRows[i].$1, 151 + i),
    ),
];

// ── 转账 50 笔（全部只转给张园园，分类「转给他人」）───────────────

const String _zhangCounterparty = '张园园';
const String _zhangCounterpartyAcct = '6222620610030430920';
const String _zhangCounterpartyBank = '交通银行';

/// 2026 年 14 笔：CSV 逐笔（金额 / 日期 / 时间与 CSV、截图一致）。
const List<(String, int)> _transferToZhangRows = [
  ('2026-02-22 12:31', -1600000),
  ('2026-03-16 12:11', -3030000),
  ('2026-04-13 19:55', -1600000),
  ('2026-05-15 11:48', -1600000),
  ('2026-06-15 16:29', -1600000),
  ('2026-07-15 22:08', -1700000),
  ('2026-08-13 20:07', -1600000),
  ('2026-08-13 20:08', -100000),
  ('2026-09-14 17:18', -1000000),
  ('2026-09-22 21:29', -531400),
  ('2026-10-13 12:14', -1000000),
  ('2026-11-13 21:47', -1100000),
  // 12-11 两笔同一分钟：列表按时间倒序，−1,000 在上（更晚），补秒区分。
  ('2026-12-11 17:56:12', -1000000),
  ('2026-12-11 17:56:41', -100000),
];

/// 2025 年 12 笔：CSV 金额（全 12 号，CSV 无时间 → 编 19~22 点）。
const List<int> _transfer2025Amounts = [
  1580000, 1536000, 1590000, 1525000, 1568000, 1512000,
  1594000, 1548000, 1576000, 1531000, 1585000, 1550000,
];

/// 2024 年 12 笔（李赛 2027-01-01 定：每月 12 号 16000，偶尔 15000）。
const List<int> _transfer2024Amounts = [
  1600000, 1600000, 1500000, 1600000, 1600000, 1600000,
  1500000, 1600000, 1600000, 1600000, 1500000, 1600000,
];

/// 2023 年 12 笔（同 2024 口径）。
const List<int> _transfer2023Amounts = [
  1600000, 1500000, 1600000, 1600000, 1500000, 1600000,
  1600000, 1600000, 1500000, 1600000, 1600000, 1600000,
];

/// 每月 12 号的转账时间（编：19:00 ~ 22:59 之间按 idx 变化，确定性）。
String _monthlyTransferTime(int year, int month, int idx) {
  final hh = 19 + idx % 4;
  final mn = (idx * 17 + 7) % 60;
  return '$year-${month.toString().padLeft(2, '0')}-12 '
      '$hh:${mn.toString().padLeft(2, '0')}';
}

/// 2026-11-13 21:47 那笔（截图有流水号 + 银联指令号真值）。
const String _transferRealTime = '2026-11-13 21:47';
const String _transferRealSerial = '2611131160000000473458938080526';
const String _transferRealUpi = '601847515026882943766';

DemoTxnSeed _zhangTransfer(
  String time,
  int amountMinor,
  int serialSeed,
  int upiSeed,
) =>
    DemoTxnSeed(
      time: time,
      amountMinor: amountMinor,
      direction: 'transfer',
      categoryId: demoCatTransfer,
      counterparty: _zhangCounterparty,
      counterpartyAcct: _zhangCounterpartyAcct,
      counterpartyBank: _zhangCounterpartyBank,
      serialNo: time == _transferRealTime
          ? _transferRealSerial
          : _fabTransferSerial(time, serialSeed),
      unionpayNo:
          time == _transferRealTime ? _transferRealUpi : _fabUpi(upiSeed),
    );

final List<DemoTxnSeed> demoTransferTransactions = [
  for (var i = 0; i < _transferToZhangRows.length; i++)
    _zhangTransfer(
      _transferToZhangRows[i].$1,
      _transferToZhangRows[i].$2,
      201 + i,
      301 + i,
    ),
  // 2026-01 无转账：CSV 与截图都没有 → 不编。
  for (var i = 0; i < 12; i++)
    _zhangTransfer(
      _monthlyTransferTime(2025, i + 1, i),
      -_transfer2025Amounts[i],
      1200 + i,
      2200 + i,
    ),
  for (var i = 0; i < 12; i++)
    _zhangTransfer(
      _monthlyTransferTime(2024, i + 1, i),
      -_transfer2024Amounts[i],
      1100 + i,
      2100 + i,
    ),
  for (var i = 0; i < 12; i++)
    _zhangTransfer(
      _monthlyTransferTime(2023, i + 1, i),
      -_transfer2023Amounts[i],
      1000 + i,
      2000 + i,
    ),
];

// ── 真实消费 11 笔（00-场景01 明细截图；卡号/流水号截图没给 → 编）──

const List<(String, int, String, String, String, String)> _realConsumptionRows = [
  // (时间, 金额分, 方向, 分类, 对方户名, 对方银行)
  ('2026-07-14 20:51', -3198, 'expense', demoCatHealth, '网银在线-武汉益丰大药房-优甲乐', '中国建设银行'),
  ('2026-07-14 23:14', -4900, 'expense', demoCatCulture, '抖音支付-影视飓风知识服务旗舰店', '中国工商银行'),
  ('2026-07-15 11:38', -1638, 'expense', demoCatOnline, '网银在线-京东商城-蔡林记91', '中国建设银行'),
  ('2026-07-15 22:37', -2841, 'expense', demoCatParenting, '网银在线-京东商城-Babycare京东自营旗舰店', '中国建设银行'),
  ('2026-07-15 22:41', -1390, 'expense', demoCatParenting, '网银在线-贝肽斯京东自营旗舰店', '中国建设银行'),
  ('2026-07-16 00:10', -36000, 'expense', demoCatDaily, '支付宝-关开表', '中国银行'),
  ('2026-12-07 12:01', -1246, 'expense', demoCatFood, '网银在线-清真兰州牛肉拉面62-牛肉面', '中国建设银行'),
  ('2026-12-07 12:01', 1246, 'refund', demoCatRefund, '退款-网银在线-清真兰州牛肉拉面62-牛肉面', '中国建设银行'),
  ('2026-12-07 12:02', -1326, 'expense', demoCatFood, '网银在线-清真兰州牛肉拉面62-牛肉面', '中国建设银行'),
  ('2026-12-07 17:55', -28800, 'expense', demoCatCulture, '支付宝-消费-黄书洋', '中国银行'),
  ('2026-12-08 13:46', -300, 'expense', demoCatMarket, '支付宝-武汉开发区(汉南区)鸿晟越自选商场', '中国银行'),
];

final List<DemoTxnSeed> demoRealConsumptionTransactions = [
  for (var i = 0; i < _realConsumptionRows.length; i++)
    DemoTxnSeed(
      time: _realConsumptionRows[i].$1,
      amountMinor: _realConsumptionRows[i].$2,
      direction: _realConsumptionRows[i].$3,
      categoryId: _realConsumptionRows[i].$4,
      counterparty: _realConsumptionRows[i].$5,
      counterpartyBank: _realConsumptionRows[i].$6,
      counterpartyAcct: _fabAcct(401 + i),
      serialNo: _fabBankSerial(_realConsumptionRows[i].$1, 451 + i),
    ),
];

// ── 居家消费（编造，2025-06 ~ 2026-12-10）───────────────────────
// 李赛 2026-12-31：「真实的消费可以进明细，还要编造这类明细（银行卡消费频繁），
// 但不能出现电影、游戏啥的，我是居家好男人」。只含以下 10 个日常分类。

class DemoMerchant {
  const DemoMerchant(
    this.categoryId,
    this.counterparty,
    this.bank,
    this.minMinor,
    this.maxMinor,
  );

  final String categoryId;
  final String counterparty;
  final String bank;
  final int minMinor;
  final int maxMinor;
}

const List<DemoMerchant> _householdMerchants = [
  // 餐饮美食
  DemoMerchant(demoCatFood, '网银在线-蔡林记热干面-武汉经开区店', '中国建设银行', 1200, 3800),
  DemoMerchant(demoCatFood, '支付宝-老乡鸡(武汉沌口店)', '中国银行', 1800, 5200),
  DemoMerchant(demoCatFood, '支付宝-沙县小吃(经开万达店)', '中国银行', 900, 2800),
  DemoMerchant(demoCatFood, '网银在线-美团外卖-张亮麻辣烫', '中国建设银行', 1500, 4600),
  DemoMerchant(demoCatFood, '支付宝-瑞幸咖啡(东风大道店)', '中国银行', 990, 2900),
  DemoMerchant(demoCatFood, '网银在线-蜜雪冰城(万达店)', '中国建设银行', 600, 1800),
  DemoMerchant(demoCatFood, '支付宝-大米先生(沌口店)', '中国银行', 1500, 3600),
  DemoMerchant(demoCatFood, '支付宝-绝味鸭脖(沌口店)', '中国银行', 800, 3200),
  // 网络购物
  DemoMerchant(demoCatOnline, '网银在线-京东商城-京东京造自营旗舰店', '中国建设银行', 2900, 19900),
  DemoMerchant(demoCatOnline, '支付宝-淘宝网-居家百货专营店', '中国银行', 1900, 15900),
  DemoMerchant(demoCatOnline, '支付宝-拼多多-百亿补贴', '中国银行', 990, 8900),
  DemoMerchant(demoCatOnline, '网银在线-京东商城-小米京东自营旗舰店', '中国建设银行', 3900, 25900),
  DemoMerchant(demoCatOnline, '支付宝-唯品会自营', '中国银行', 4900, 19900),
  // 亲子
  DemoMerchant(demoCatParenting, '网银在线-京东商城-Babycare京东自营旗舰店', '中国建设银行', 3900, 19900),
  DemoMerchant(demoCatParenting, '网银在线-贝肽斯京东自营旗舰店', '中国建设银行', 2900, 15900),
  DemoMerchant(demoCatParenting, '支付宝-孩子王(武汉沌口店)', '中国银行', 4900, 29900),
  DemoMerchant(demoCatParenting, '网银在线-京东商城-帮宝适京东自营旗舰店', '中国建设银行', 5900, 19900),
  DemoMerchant(demoCatParenting, '支付宝-爱婴室母婴店', '中国银行', 3900, 25900),
  DemoMerchant(demoCatParenting, '网银在线-京东商城-安踏儿童京东自营旗舰店', '中国建设银行', 9900, 29900),
  // 商超便利
  DemoMerchant(demoCatMarket, '支付宝-中百仓储(沌口店)', '中国银行', 2500, 15900),
  DemoMerchant(demoCatMarket, '支付宝-武商量贩(经开店)', '中国银行', 1800, 12900),
  DemoMerchant(demoCatMarket, '支付宝-Today今天便利店', '中国银行', 500, 4500),
  DemoMerchant(demoCatMarket, '支付宝-中百罗森便利店', '中国银行', 600, 5200),
  DemoMerchant(demoCatMarket, '网银在线-永辉超市(经开万达店)', '中国建设银行', 2500, 16900),
  // 健康
  DemoMerchant(demoCatHealth, '网银在线-武汉益丰大药房-优甲乐', '中国建设银行', 1800, 9800),
  DemoMerchant(demoCatHealth, '支付宝-老百姓大药房(沌口店)', '中国银行', 1200, 8800),
  DemoMerchant(demoCatHealth, '支付宝-同济堂大药房', '中国银行', 1500, 6800),
  DemoMerchant(demoCatHealth, '支付宝-社区卫生服务中心-儿童保健', '中国银行', 3000, 12800),
  // 日常生活
  DemoMerchant(demoCatDaily, '支付宝-菜鸟驿站-快递代收', '中国银行', 500, 3500),
  DemoMerchant(demoCatDaily, '支付宝-巷子理发店', '中国银行', 2500, 6800),
  DemoMerchant(demoCatDaily, '支付宝-布兰奇干洗店', '中国银行', 1500, 6900),
  DemoMerchant(demoCatDaily, '支付宝-小区物业服务中心', '中国银行', 8000, 19900),
  // 充值缴费
  DemoMerchant(demoCatTopup, '支付宝-中国移动-话费充值', '中国银行', 5000, 20000),
  DemoMerchant(demoCatTopup, '支付宝-国家电网-电费', '中国银行', 8000, 20000),
  DemoMerchant(demoCatTopup, '支付宝-武汉市天然气有限公司-燃气费', '中国银行', 3000, 12000),
  DemoMerchant(demoCatTopup, '支付宝-中国电信-宽带续费', '中国银行', 6000, 12000),
  // 文教娱乐（书店 / 童书 / 讲故事，不含电影游戏）
  DemoMerchant(demoCatCulture, '支付宝-新华书店(沌口店)', '中国银行', 2900, 12800),
  DemoMerchant(demoCatCulture, '支付宝-当当网-童书旗舰店', '中国银行', 2500, 9900),
  DemoMerchant(demoCatCulture, '支付宝-凯叔讲故事-年卡', '中国银行', 9900, 19900),
  DemoMerchant(demoCatCulture, '抖音支付-番茄图书旗舰店', '中国工商银行', 1900, 8900),
  // 出行
  DemoMerchant(demoCatTravel, '支付宝-滴滴出行', '中国银行', 800, 6800),
  DemoMerchant(demoCatTravel, '支付宝-武汉地铁-乘车码', '中国银行', 200, 1200),
  DemoMerchant(demoCatTravel, '支付宝-哈啰单车', '中国银行', 150, 600),
  DemoMerchant(demoCatTravel, '支付宝-中石化-沌口加油站', '中国银行', 15000, 30800),
  DemoMerchant(demoCatTravel, '支付宝-停车缴费-经开万达', '中国银行', 500, 3600),
  // 服饰美容
  DemoMerchant(demoCatFashion, '支付宝-优衣库(经开万达店)', '中国银行', 7900, 29900),
  DemoMerchant(demoCatFashion, '支付宝-海澜之家(沌口店)', '中国银行', 9900, 29900),
  DemoMerchant(demoCatFashion, '支付宝-屈臣氏(沌口店)', '中国银行', 2900, 12900),
  DemoMerchant(demoCatFashion, '支付宝-名创优品(经开万达店)', '中国银行', 1500, 6900),
];

int _nextLcg(int x) => (x * 1103515245 + 12345) & 0x7fffffff;

String _householdKey(DemoTxnSeed s) =>
    '${demoOccurredAtMs(s.time) ~/ 60000}|${s.amountMinor}|${s.counterparty}';

/// 生成居家消费：2025-06 ~ 2026-12，每月 6~8 笔，金额偏小额；
/// 2026-12 只到 12-10（12-11 之后不再消费）。
List<DemoTxnSeed> _buildHouseholdTransactions() {
  final out = <DemoTxnSeed>[];
  final used = <String>{
    for (final s in [
      ...demoSalaryTransactions,
      ...demoTransferTransactions,
      ...demoRealConsumptionTransactions,
    ])
      _householdKey(s),
  };
  var seed = 20260601;
  var serialSeed = 9000;
  String two(int n) => n.toString().padLeft(2, '0');

  var year = 2025;
  var month = 6;
  while (year < 2026 || (year == 2026 && month <= 12)) {
    final maxDay = (year == 2026 && month == 12)
        ? 10
        : DateTime(year, month + 1, 0).day;
    seed = _nextLcg(seed);
    final count = 6 + (seed >> 16) % 3; // 每月 6~8 笔
    for (var k = 0; k < count; k++) {
      seed = _nextLcg(seed);
      final m = _householdMerchants[(seed >> 8) % _householdMerchants.length];
      seed = _nextLcg(seed);
      final day = 1 + (seed >> 10) % maxDay;
      seed = _nextLcg(seed);
      var hour = 7 + (seed >> 12) % 15; // 07:00 ~ 21:59
      seed = _nextLcg(seed);
      var minute = (seed >> 8) % 60;
      seed = _nextLcg(seed);
      final raw = (seed >> 8) % 100;
      // 平方取样 → 金额偏小额，像日常刷卡。
      final span = m.maxMinor - m.minMinor + 1;
      final amountMinor = -(m.minMinor + (span * raw * raw) ~/ 10000);

      DemoTxnSeed row;
      while (true) {
        final time =
            '$year-${two(month)}-${two(day)} ${two(hour)}:${two(minute)}';
        serialSeed++;
        row = DemoTxnSeed(
          time: time,
          amountMinor: amountMinor,
          direction: 'expense',
          categoryId: m.categoryId,
          counterparty: m.counterparty,
          counterpartyAcct: _fabAcct(serialSeed),
          counterpartyBank: m.bank,
          serialNo: _fabBankSerial(time, serialSeed + 5000),
        );
        if (used.add(_householdKey(row))) break;
        // 撞了（同分钟同商户同金额）→ 分钟顺延。
        minute = (minute + 1) % 60;
        if (minute == 0) hour = (hour + 1) % 24;
      }
      out.add(row);
    }
    month++;
    if (month > 12) {
      month = 1;
      year++;
    }
  }
  return out;
}

final List<DemoTxnSeed> demoFabricatedTransactions =
    _buildHouseholdTransactions();

/// 全量演示流水：工资 24 + 报销 4 + 转账 50 + 真实消费 11 + 居家消费（编）。
final List<DemoTxnSeed> demoTransactions = [
  ...demoSalaryTransactions,
  ...demoReimburseTransactions,
  ...demoTransferTransactions,
  ...demoRealConsumptionTransactions,
  ...demoFabricatedTransactions,
];

String _directionLabel(String direction) => switch (direction) {
  'income' => '收入',
  'refund' => '退款',
  'transfer' => '转账',
  _ => '消费',
};

/// 空库 / 旧演示库时写入 v4 演示数据；有用户自己的流水则不动，只记标记。
///
/// 由 [AppDatabase] 的 beforeOpen 调用（仅正式库，测试库默认不调用）。
Future<void> seedDemoDataIfNeeded(AppDatabase db) async {
  final seeded = await db.settingsDao.get(demoSeedSettingKey);
  if (seeded == demoSeedVersion) return;

  final now = DateTime.now().millisecondsSinceEpoch;
  final accounts = await db.accountDao.listAll(includeArchived: true);
  final txns = await db.txnDao.allActive();
  final isEmpty = accounts.isEmpty && txns.isEmpty;
  // v1 演示库：账户只有演示那一个，流水全是 demo- 开头（12-29 照参考 App 写的 80 笔）。
  final isOldDemo =
      !isEmpty &&
      accounts.every((a) => a.id == demoAccountId) &&
      txns.every((t) => t.id.startsWith('demo-'));
  if (!isEmpty && !isOldDemo) {
    // 用户自己的账：不删不覆盖，只记标记。
    await db.settingsDao.set(demoSeedSettingKey, demoSeedVersion, now);
    return;
  }

  final sorted = [...demoTransactions]..sort((a, b) {
    final byTime = demoOccurredAtMs(a.time).compareTo(
      demoOccurredAtMs(b.time),
    );
    if (byTime != 0) return byTime;
    final byAmount = a.amountMinor.compareTo(b.amountMinor);
    return byAmount != 0 ? byAmount : a.counterparty.compareTo(b.counterparty);
  });

  final companions = <TxnTableCompanion>[];
  final seenFingerprint = <String>{};
  var seq = 0;
  for (final s in sorted) {
    final occurredAt = demoOccurredAtMs(s.time);
    final fingerprint = buildFingerprint(
      accountKey: demoAccountId,
      occurredAtMs: occurredAt,
      amountMinor: s.amountMinor,
      counterparty: s.counterparty,
      note: s.note,
    );
    if (!seenFingerprint.add(fingerprint)) continue; // 撞指纹就跳过，防唯一索引冲突
    seq++;
    companions.add(
      TxnTableCompanion.insert(
        id: 'demo-${seq.toString().padLeft(4, '0')}',
        accountId: demoAccountId,
        occurredAt: occurredAt,
        amountMinor: s.amountMinor,
        direction: s.direction,
        type: Value(_directionLabel(s.direction)),
        counterparty: Value(s.counterparty),
        counterpartyAcct: Value(s.counterpartyAcct),
        counterpartyBank: Value(s.counterpartyBank),
        serialNo: Value(s.serialNo),
        unionpayNo: Value(s.unionpayNo),
        note: Value(s.note),
        categoryId: Value(s.categoryId),
        source: 'import',
        fingerprint: fingerprint,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  final categoryCompanions = [
    for (final c in demoCategories)
      CategoryTableCompanion.insert(
        id: c.id,
        name: c.name,
        kind: c.kind,
        icon: c.icon,
        colorIndex: c.colorIndex,
        sortOrder: Value(c.sortOrder),
        isSystem: const Value(0),
      ),
  ];

  await db.batch((b) {
    b.insertAll(
      db.categoryTable,
      categoryCompanions,
      mode: InsertMode.insertOrIgnore,
    );
    if (!isEmpty) {
      // 重置 v1/v2 演示库：先删旧演示流水（外键），再删旧演示账户。
      b.deleteWhere(db.txnTable, (t) => t.id.like('demo-%'));
      b.deleteWhere(db.accountTable, (a) => a.id.equals(demoAccountId));
    }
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

  // 演示库预置编辑口令（只存盐 + 哈希，与 EditPinService 同口径）；清失败计数/锁定。
  await db.settingsDao.set(_demoEditPinSaltKey, _demoEditPinSalt, now);
  await db.settingsDao.set(
    _demoEditPinHashKey,
    sha256Hex('$_demoEditPinSalt:$_demoEditPinCode'),
    now,
  );
  await db.settingsDao.set(_demoEditPinFailCountKey, '0', now);
  await db.settingsDao.set(_demoEditPinLockUntilKey, '0', now);
}
