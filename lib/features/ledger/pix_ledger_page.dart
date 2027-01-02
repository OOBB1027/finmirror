import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../../data/db/app_database.dart' show Txn, Account, Category;
import '../edit/edit_pin_service.dart';
import '../edit/edit_services.dart';
import '../../shared/widgets/demo_toast.dart';
import '../../shared/widgets/two_finger_long_press.dart';
import '../../theme/pix_tokens.dart';

/// 像素级账本数据源：按方向 + 自定义时间范围 + 账户/来源/分类/金额区间取流水，
/// 并带账户名。仓储层只支持到「方向/时间/账户/分类」，其余（来源、金额区间、
/// 外币、对方关键字、账户类型）在 Dart 侧过滤。演示库 v5 有 619 笔（最近一年
/// 500+ 笔），limit 放到 100000 保证「最近一年」「全部」都不会被截断；
/// 流水量再增大后应下推到 SQL——见 fix-r1.md 待确认项）。
final pixLedgerTxnsProvider = FutureProvider.autoDispose
    .family<List<(Txn, Account)>, PixLedgerQuery>((ref, q) async {
      final repo = ref.watch(repositoryProvider);
      final filter = TxnFilter(
        direction: q.direction,
        fromMs: q.fromMs,
        toMs: q.toMs,
        accountId: q.accountId,
        categoryIds: q.categoryIds,
        limit: 100000,
      );
      final txns = await repo.transactions(filter);
      final accounts = await repo.accounts(includeArchived: true);
      final byId = {for (final a in accounts) a.id: a};
      final rows = <(Txn, Account)>[];
      for (final t in txns) {
        final a =
            byId[t.accountId] ??
            byId.values.firstWhere((a) => a.type == 'debit');
        if (q.source != null && t.source != q.source) continue;
        if (q.accountType != null && a.type != q.accountType) continue;
        if (q.minAmountMinor != null &&
            t.amountMinor.abs() < q.minAmountMinor!) {
          continue;
        }
        if (q.maxAmountMinor != null &&
            t.amountMinor.abs() > q.maxAmountMinor!) {
          continue;
        }
        if (q.foreignOnly && t.currency.toUpperCase() == 'CNY') continue;
        final like = q.counterpartyLike;
        if (like != null && !(t.counterparty ?? '').contains(like)) continue;
        rows.add((t, a));
      }
      return rows;
    });

/// 账本头部的收入/支出合计：与列表同一查询、直接对列表实际行求和。
/// r2 P2-3（评审 r1 遗留）：原先汇总缺省固定过滤到本月而列表缺省不带时间
/// 过滤，出现「本月 收入¥0.00/支出¥0.00 + 列表列全部月份」的误导组合。
/// 现口径：汇总跟随列表实际范围（含方向/账户/分类/金额区间全部条件）。
/// 2027-01-01 李赛：账本默认时间范围改成「最近一年」（近 12 个月，到此刻），
/// 合计与列表同一查询，因此默认显示的就是最近一年的总收入/总支出；
/// 时间面板里的「全部」可切回全量。
final pixLedgerSumsProvider = FutureProvider.autoDispose
    .family<(int, int), PixLedgerQuery>((ref, q) async {
      final rows = await ref.watch(pixLedgerTxnsProvider(q).future);
      var income = 0;
      var expense = 0;
      for (final (t, _) in rows) {
        if (t.currency != 'CNY') continue;
        if (t.amountMinor > 0) {
          income += t.amountMinor;
        } else {
          expense += -t.amountMinor;
        }
      }
      return (income, expense);
    });

/// 账本查询参数（方向 + 时间范围 + 账户/来源/分类/金额区间等）。
class PixLedgerQuery {
  const PixLedgerQuery({
    this.direction,
    this.fromMs,
    this.toMs,
    this.accountId,
    this.source,
    this.accountType,
    this.categoryIds = const <String>{},
    this.minAmountMinor,
    this.maxAmountMinor,
    this.foreignOnly = false,
    this.counterpartyLike,
  });

  final String? direction;
  final int? fromMs;
  final int? toMs;

  /// 具体账户 id（银行卡下拉）。
  final String? accountId;

  /// 'manual' = 手工记账来源；null = 不限。
  final String? source;

  /// 'debit' = 全部储蓄卡；null = 不限账户类型。
  final String? accountType;
  final Set<String> categoryIds;
  final int? minAmountMinor;
  final int? maxAmountMinor;

  /// 外币交易：仅 currency != CNY。
  final bool foreignOnly;

  /// 对方户名包含匹配（「转给自己」等）。
  final String? counterpartyLike;

  @override
  bool operator ==(Object other) =>
      other is PixLedgerQuery &&
      other.direction == direction &&
      other.fromMs == fromMs &&
      other.toMs == toMs &&
      other.accountId == accountId &&
      other.source == source &&
      other.accountType == accountType &&
      other.categoryIds.length == categoryIds.length &&
      other.categoryIds.containsAll(categoryIds) &&
      other.minAmountMinor == minAmountMinor &&
      other.maxAmountMinor == maxAmountMinor &&
      other.foreignOnly == foreignOnly &&
      other.counterpartyLike == counterpartyLike;

  @override
  int get hashCode => Object.hash(
    direction,
    fromMs,
    toMs,
    accountId,
    source,
    accountType,
    Object.hashAllUnordered(categoryIds),
    minAmountMinor,
    maxAmountMinor,
    foreignOnly,
    counterpartyLike,
  );
}

/// 收支账本页 —— 像素级对齐 02/03/04/05/06/08 截图。
/// 结构：导航栏 → 可横滑筛选chips + 银行卡▾/筛选▾ → 月份汇总(时间面板) →
/// 流水行(点按→交易详情；长按→口令门禁后编辑金额) → 右下记账FAB(口令门禁)。
class PixLedgerPage extends ConsumerStatefulWidget {
  const PixLedgerPage({super.key});

  @override
  ConsumerState<PixLedgerPage> createState() => _PixLedgerPageState();
}

enum _LedgerChip { all, income, refund, repayment, shopping, food }

class _PixLedgerPageState extends ConsumerState<PixLedgerPage> {
  _LedgerChip _chip = _LedgerChip.all;
  // 缺省「最近一年」（近 12 个月，到此刻）：李赛 2027-01-01 定「总收入和总支出
  // 金额默认显示最近一年的」；时间面板「全部」可切回全量。标题如实写当前范围。
  String _monthLabel = '最近一年';
  DateTimeRange? _range = _recentYearRange(DateTime.now());
  bool _panelOpen = false;

  /// 「最近一年」口径：与转账页一致——从去年今天 00:00 到此刻（查询把 end
  /// 展开到当天 23:59:59.999）。2027-01-01 当天即 2026-01-01 ~ 2027-01-01。
  static DateTimeRange _recentYearRange(DateTime now) => DateTimeRange(
    start: DateTime(now.year - 1, now.month, now.day),
    end: now,
  );

  // 银行卡▾ 下拉（08 截图）：'all' | 'debit' | 账户id | 'manual'。
  bool _bankPanelOpen = false;
  String _bankToken = 'all';

  // 筛选▾ 面板（06/07 截图）：金额区间 + 分类多选（模态底 sheet）。
  int? _minMinor;
  int? _maxMinor;
  Set<String> _filterCats = const {};
  bool _foreignOnly = false;

  /// 当前生效查询（chips + 时间 + 银行卡 + 筛选面板）。
  PixLedgerQuery get _query {
    int? from;
    int? to;
    if (_range != null) {
      from = _range!.start
          .copyWith(hour: 0, minute: 0, second: 0, millisecond: 0)
          .millisecondsSinceEpoch;
      to = _range!.end
          .copyWith(hour: 23, minute: 59, second: 59, millisecond: 999)
          .millisecondsSinceEpoch;
    }
    final (dir, cats) = switch (_chip) {
      // 截图语境：退款=收入类退款（DB 中 refund 为独立方向）
      _LedgerChip.all => (null, const <String>{}),
      _LedgerChip.income => ('income', const <String>{}),
      _LedgerChip.refund => ('refund', const <String>{}),
      // 「还款」= 真实还款方向 repay（李赛 2027-01-01：「还款怎么显示的是转账
      // 记录，这个不应该有内容」；之前退化成 transfer）。v5 起有 6 笔真实还款
      // （支付宝还款 / 信贷待还款 / 抖音月付），只查 direction = 'repay'，
      // 不会再把转账记录混进来。
      _LedgerChip.repayment => ('repay', const <String>{}),
      // 网购/餐饮 chips 映射到真实分类 id（DB category 表）。
      // 自审整改 R1：演示库的日常消费用的是演示分类（demo_cat_online /
      // demo_cat_food），只查系统分类 id（shopping / food）会是空列表；
      // 两组 id 都带上，用户自己导入的流水（系统分类）也照常命中。
      _LedgerChip.shopping => (null, const {'shopping', 'demo_cat_online'}),
      _LedgerChip.food => (null, const {'food', 'demo_cat_food'}),
    };
    String? accountId;
    String? source;
    String? accountType;
    switch (_bankToken) {
      case 'all':
        break;
      case 'debit':
        accountType = 'debit';
        break;
      case 'manual':
        source = 'manual';
        break;
      default:
        accountId = _bankToken;
    }
    return PixLedgerQuery(
      direction: dir,
      fromMs: from,
      toMs: to,
      accountId: accountId,
      source: source,
      accountType: accountType,
      categoryIds: {...cats, ..._filterCats},
      minAmountMinor: _minMinor,
      maxAmountMinor: _maxMinor,
      foreignOnly: _foreignOnly,
    );
  }

  @override
  Widget build(BuildContext context) {
    // 分类名从分类表取（v2 起不再把 note 当分类名）。
    final cats = ref.watch(categoryMapProvider).value ?? const <String, Category>{};
    return Scaffold(
      backgroundColor: PixColors.pageBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNav(),
            _buildChips(),
            Expanded(
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMonthHeader(),
                      Expanded(child: _buildList(cats)),
                    ],
                  ),
                  if (_bankPanelOpen) ...[
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () => setState(() => _bankPanelOpen = false),
                        child: Container(color: const Color(0x59000000)),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Material(
                        color: PixColors.card,
                        elevation: 8,
                        child: _buildBankPanel(),
                      ),
                    ),
                  ],
                  if (_panelOpen) ...[
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () => setState(() => _panelOpen = false),
                        child: Container(color: const Color(0x59000000)),
                      ),
                    ),
                    Material(
                      color: PixColors.card,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(16),
                      ),
                      elevation: 8,
                      child: _buildTimePanel(),
                    ),
                  ],
                  _buildFab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 导航栏：← 收支账本 🔍 ⋯ ────────────────────────────
  Widget _buildNav() {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: PixColors.textMain,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const Expanded(
            child: Text(
              '收支账本',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: PixColors.textMain,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search, size: 22, color: PixColors.textMain),
            onPressed: () => showDemoNotOpen(context, '搜索'),
          ),
          IconButton(
            icon: const Icon(
              Icons.more_horiz,
              size: 22,
              color: PixColors.textMain,
            ),
            onPressed: () => showDemoNotOpen(context, '更多'),
          ),
        ],
      ),
    );
  }

  // ── 筛选 chips（可左右滑）+ 银行卡▾/筛选▾ ─────────────────
  Widget _buildChips() {
    Widget chip(String label, _LedgerChip c) {
      final active = _chip == c;
      return GestureDetector(
        onTap: () => setState(() => _chip = c),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: active ? PixColors.chipActiveBg : PixColors.chipBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: active ? PixColors.chipActiveText : PixColors.textMain,
            ),
          ),
        ),
      );
    }

    // 规格§一：chips 可左右滑（全部/收入/退款/还款/网购/餐饮…）。
    // PageStorageKey 保证 setState 重建后横向滚动位置不丢（评审 r1 P6）。
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              key: const PageStorageKey<String>('pix_ledger_chips'),
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  chip('全部', _LedgerChip.all),
                  const SizedBox(width: 8),
                  chip('收入', _LedgerChip.income),
                  const SizedBox(width: 8),
                  chip('退款', _LedgerChip.refund),
                  const SizedBox(width: 8),
                  chip('还款', _LedgerChip.repayment),
                  const SizedBox(width: 8),
                  chip('网购', _LedgerChip.shopping),
                  const SizedBox(width: 8),
                  chip('餐饮', _LedgerChip.food),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          _drop(
            '银行卡',
            active: _bankToken != 'all',
            onTap: () => setState(() {
              _bankPanelOpen = !_bankPanelOpen;
              _panelOpen = false;
            }),
          ),
          const SizedBox(width: 10),
          _drop(
            '筛选',
            active:
                _filterCats.isNotEmpty ||
                _minMinor != null ||
                _maxMinor != null,
            onTap: _openFilterSheet,
          ),
        ],
      ),
    );
  }

  Widget _drop(String label, {bool active = false, VoidCallback? onTap}) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? PixColors.chipActiveText : PixColors.textMain,
              ),
            ),
            const Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: PixColors.textSub,
            ),
          ],
        ),
      );

  // ── 银行卡▾ 下拉面板（08 截图）──────────────────────────
  Widget _buildBankPanel() {
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final debits = accounts.where((a) => a.type == 'debit').toList();
    Widget row(String label, String token) {
      final selected = _bankToken == token;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          _bankToken = token;
          _bankPanelOpen = false;
        }),
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      color: selected
                          ? PixColors.chipActiveText
                          : PixColors.textMain,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check,
                    size: 22,
                    color: PixColors.chipActiveText,
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Text(
            _monthLabel,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: PixColors.textMain,
            ),
          ),
        ),
        row('全部银行卡', 'all'),
        row('全部储蓄卡', 'debit'),
        for (final a in debits)
          row(
            // 截图口径「平安储蓄卡(4468)」：取掩码末 4 位数字。
            '${a.name}(${(a.numberMasked ?? '').replaceAll(RegExp(r'[^0-9]'), '')})',
            a.id,
          ),
        row('手工记账', 'manual'),
        const SizedBox(height: 8),
      ],
    );
  }

  // ── 筛选▾ 底部面板（06/07 截图）─────────────────────────
  Future<void> _openFilterSheet() async {
    final cats = await ref.read(categoriesProvider.future);
    if (!mounted) return;
    final expenseCats = cats.where((c) => c.kind == 'expense').toList();
    final incomeCats = cats
        .where((c) => c.kind == 'income' || c.kind == 'both')
        .toList();
    final minCtrl = TextEditingController(
      text: _minMinor == null ? '' : (_minMinor! / 100).toStringAsFixed(2),
    );
    final maxCtrl = TextEditingController(
      text: _maxMinor == null ? '' : (_maxMinor! / 100).toStringAsFixed(2),
    );
    String? pendingDir;
    var pendingCats = Set<String>.from(_filterCats);
    var pendingForeign = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PixColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Widget pill(
            String label, {
            required bool on,
            required VoidCallback onTap,
          }) => GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                color: on ? PixColors.chipActiveBg : PixColors.chipBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: on ? PixColors.chipActiveText : PixColors.textMain,
                ),
              ),
            ),
          );
          Widget section(String title) => Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 10),
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, color: PixColors.textMain),
            ),
          );
          // 常用筛选：能落到真实方向/分类的走真实过滤（工资=salary 等）。
          Widget quickPill(String label, {String? dir, List<String>? cats}) {
            final on =
                (dir != null && pendingDir == dir) ||
                (cats != null && cats.any(pendingCats.contains));
            return Expanded(
              child: Center(
                child: pill(
                  label,
                  on: on,
                  onTap: () => setSheet(() {
                    if (dir != null) {
                      pendingDir = on ? null : dir;
                    } else if (cats != null) {
                      // 一组同义分类 id 一起选/一起取消（系统分类 + 演示分类）。
                      if (on) {
                        pendingCats.removeAll(cats);
                      } else {
                        pendingCats.addAll(cats);
                      }
                    }
                  }),
                ),
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '常用筛选',
                    style: TextStyle(fontSize: 16, color: PixColors.textMain),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      quickPill('收入', dir: 'income'),
                      quickPill('工资', cats: const ['salary']),
                      quickPill('退款', dir: 'refund'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      quickPill('还款', dir: 'repay'),
                      quickPill(
                        '网购',
                        cats: const ['shopping', 'demo_cat_online'],
                      ),
                      quickPill('餐饮', cats: const ['food', 'demo_cat_food']),
                    ],
                  ),
                  section('金额区间'),
                  Row(
                    children: [
                      Expanded(child: _amountField(minCtrl, '最低金额')),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '—',
                          style: TextStyle(color: PixColors.textSub),
                        ),
                      ),
                      Expanded(child: _amountField(maxCtrl, '最高金额')),
                    ],
                  ),
                  section('支出'),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final c in expenseCats)
                        pill(
                          c.name,
                          on: pendingCats.contains(c.id),
                          onTap: () => setSheet(() {
                            if (pendingCats.contains(c.id)) {
                              pendingCats.remove(c.id);
                            } else {
                              pendingCats.add(c.id);
                            }
                          }),
                        ),
                    ],
                  ),
                  section('收入'),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final c in incomeCats)
                        pill(
                          c.name,
                          on: pendingCats.contains(c.id),
                          onTap: () => setSheet(() {
                            if (pendingCats.contains(c.id)) {
                              pendingCats.remove(c.id);
                            } else {
                              pendingCats.add(c.id);
                            }
                          }),
                        ),
                    ],
                  ),
                  section('其他'),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      // 数据层无「转给自己/冻结止付」字段：转给自己按对方户名
                      // 匹配，冻结止付给出明确提示（不留死文字）。
                      pill(
                        '转给自己',
                        on: false,
                        onTap: () => _toast('演示数据中暂无「转给自己」流水'),
                      ),
                      pill(
                        '外币交易',
                        on: pendingForeign,
                        onTap: () =>
                            setSheet(() => pendingForeign = !pendingForeign),
                      ),
                      pill(
                        '冻结止付',
                        on: false,
                        onTap: () => _toast('演示数据中暂无「冻结止付」流水'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setSheet(() {
                            pendingDir = null;
                            pendingCats = {};
                            pendingForeign = false;
                            minCtrl.clear();
                            maxCtrl.clear();
                          }),
                          child: Container(
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: PixColors.brand,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Text(
                              '重置',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: PixColors.brand,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            final minMinor = minCtrl.text.trim().isEmpty
                                ? null
                                : parseAmountField(minCtrl.text);
                            final maxMinor = maxCtrl.text.trim().isEmpty
                                ? null
                                : parseAmountField(maxCtrl.text);
                            if ((minCtrl.text.trim().isNotEmpty &&
                                    minMinor == null) ||
                                (maxCtrl.text.trim().isNotEmpty &&
                                    maxMinor == null)) {
                              _toast('金额区间请输入有效数字（元）');
                              return;
                            }
                            setState(() {
                              _minMinor = minMinor;
                              _maxMinor = maxMinor;
                              _filterCats = {...pendingCats};
                              _foreignOnly = pendingForeign;
                              if (pendingDir != null) {
                                _chip = switch (pendingDir) {
                                  'income' => _LedgerChip.income,
                                  'refund' => _LedgerChip.refund,
                                  'repay' => _LedgerChip.repayment,
                                  _ => _LedgerChip.all,
                                };
                              } else if (_chip == _LedgerChip.all &&
                                  pendingCats.isEmpty) {
                                _chip = _LedgerChip.all;
                              }
                            });
                            Navigator.pop(ctx);
                          },
                          child: Container(
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: PixColors.brand,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Text(
                              '确定',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    minCtrl.dispose();
    maxCtrl.dispose();
  }

  Widget _amountField(TextEditingController c, String hint) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      border: Border.all(color: PixColors.divider, width: 1),
      borderRadius: BorderRadius.circular(22),
    ),
    child: TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(fontSize: 15, color: PixColors.textMain),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: PixColors.textSub),
        border: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
      ),
    ),
  );

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── 月份汇总头 ─────────────────────────────────────────
  Widget _buildMonthHeader() {
    final q = _query;
    final sums = ref.watch(pixLedgerSumsProvider(q)).value ?? (0, 0);
    return Container(
      color: PixColors.pageBg,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  _panelOpen = !_panelOpen;
                  _bankPanelOpen = false;
                }),
                child: Row(
                  children: [
                    Text(
                      _monthLabel,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: PixColors.textMain,
                      ),
                    ),
                    Icon(
                      _panelOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                      size: 24,
                      color: PixColors.textSub,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: PixColors.brand,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Text(
                      '账单',
                      style: TextStyle(fontSize: 14, color: Colors.white),
                    ),
                    Icon(Icons.chevron_right, size: 16, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          // 汇总金额变长（v2 全部月份合计数）或大字号时等比缩小，不溢出。
          Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '收入 ${PixFmt.thousands(sums.$1)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: PixColors.textSub,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Text(
                    '支出 ${PixFmt.thousands(sums.$2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: PixColors.textSub,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.info_outline,
                    size: 14,
                    color: PixColors.textSub,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 流水列表 ───────────────────────────────────────────
  Widget _buildList(Map<String, Category> cats) {
    final q = _query;
    final txnsAsync = ref.watch(pixLedgerTxnsProvider(q));
    return txnsAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => const Center(
        child: Text(
          '本地数据读取失败',
          style: TextStyle(color: PixColors.textSub, fontSize: 14),
        ),
      ),
      data: (rows) {
        if (rows.isEmpty) {
          return const Center(
            child: Text(
              '数据筛选后，没有合法数据\n请选择其他条件筛选',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: PixColors.textSub),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 110),
          itemCount: rows.length,
          separatorBuilder: (_, _) => Container(
            margin: const EdgeInsets.only(left: 48),
            color: PixColors.divider,
            height: 0.5,
          ),
          itemBuilder: (_, i) => _buildRow(rows[i].$1, rows[i].$2, cats),
        );
      },
    );
  }

  // ── 流水行手势：点按→交易详情；双指长按→口令门禁后编辑金额 ──
  // 2026-12-22 李赛定：单指长按改为双指长按（契约 §六·补.5），
  // 避免滚动/误触时长按误入口令门禁。
  Widget _buildRow(Txn t, Account a, Map<String, Category> cats) {
    final expense = t.amountMinor < 0;
    final amt = PixFmt.plain(t.amountMinor);
    return TwoFingerLongPress(
      onTap: () =>
          Navigator.of(context).pushNamed('/pix-txn-detail', arguments: t.id),
      onTwoFingerLongPress: () => _editWithGate(t.id),
      child: Container(
        color: PixColors.card,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 28, child: _catIcon(t)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title(t, cats),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      color: PixColors.textMain,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _sub(t, a, cats),
                    style: const TextStyle(
                      fontSize: 13,
                      color: PixColors.textSub,
                      height: 1.55,
                    ),
                  ),
                  Text(
                    PixFmt.mdhm(t.occurredAt),
                    style: const TextStyle(
                      fontSize: 13,
                      color: PixColors.textSub,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${expense ? "-" : "+"}$amt',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: PixColors.amount,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 双指长按行：先过口令门禁（无口令引导设置页），通过后进入金额编辑表单。
  Future<void> _editWithGate(String txnId) async {
    final ok = await requestAmountEditUnlock(context, ref);
    if (!ok || !mounted) return;
    await Navigator.of(context).pushNamed('/edit-txn', arguments: txnId);
    if (!mounted) return;
    invalidateData(ref);
  }

  /// 行标题（对齐 07 截图 / 00-场景01 明细截图）：
  /// 收入行 → 分类名（「工资」）；转账行 → 「转给-户名-银行」；
  /// 支出 / 退款行 → 对方户名原样。2026-12-31 李赛定：行内不再显示余额。
  String _title(Txn t, Map<String, Category> cats) {
    final cp = (t.counterparty ?? '').trim();
    if (t.direction == 'income') {
      final name = cats[t.categoryId]?.name ?? '';
      if (name.isNotEmpty) return name;
      return cp.isNotEmpty ? cp : '交易';
    }
    if (cp.isEmpty) return '交易';
    if (t.direction == 'transfer' && !cp.startsWith('转给-')) {
      final bank = (t.counterpartyBank ?? '').trim();
      return bank.isEmpty ? '转给-$cp' : '转给-$cp-$bank';
    }
    return cp;
  }

  /// 副标题：「分类名(储蓄卡4468)」——半角括号，对齐截图。
  String _sub(Txn t, Account a, Map<String, Category> cats) =>
      '${_catName(t, cats)}(${_acctLabel(a)})';

  /// 账户标签：类型 + 卡号末 4 位（如「储蓄卡4468」）。
  String _acctLabel(Account a) {
    final typeLabel = switch (a.type) {
      'debit' => '储蓄卡',
      'credit' => '信用卡',
      'internet' => '互联网账户',
      'cash' => '现金',
      _ => '账户',
    };
    final digits = (a.numberMasked ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? typeLabel : '$typeLabel$digits';
  }

  /// 分类名：分类表按 categoryId 取；v1 旧演示数据没 categoryId → 退回 note；
  /// 都没有 → 「其他」。
  String _catName(Txn t, Map<String, Category> cats) {
    final name = cats[t.categoryId]?.name;
    if (name != null && name.isNotEmpty) return name;
    final note = t.note;
    if (note != null && note.isNotEmpty) return note;
    return '其他';
  }

  Widget _catIcon(Txn t) {
    final ic = switch (t.direction) {
      'income' => Icons.receipt_long_outlined,
      'refund' => Icons.assignment_return_outlined,
      'transfer' => Icons.swap_horiz,
      'repay' => Icons.credit_score_outlined,
      _ => Icons.shopping_bag_outlined,
    };
    return Icon(ic, size: 20, color: PixColors.textMain);
  }

  // ── 时间范围面板（04 截图）─────────────────────────────
  Widget _buildTimePanel() {
    Widget pill(String label, {VoidCallback? onTap, bool wide = false}) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 20 : 22,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: PixColors.chipBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 15, color: PixColors.textMain),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                _monthLabel,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: PixColors.textMain,
                ),
              ),
              const Icon(
                Icons.arrow_drop_up,
                size: 24,
                color: PixColors.textSub,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            '常用时间选择',
            style: TextStyle(fontSize: 16, color: PixColors.textMain),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              pill('全部', onTap: () => _applyPreset('全部')),
              pill('上月', onTap: () => _applyPreset('上月')),
              pill('最近3个月', onTap: () => _applyPreset('最近3个月')),
              pill('最近半年', onTap: () => _applyPreset('最近半年')),
              pill('最近一年', onTap: () => _applyPreset('最近一年')),
              pill('按月', wide: true),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            '自定义时间',
            style: TextStyle(fontSize: 16, color: PixColors.textMain),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _dateField(_range?.start ?? DateTime.now())),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('—', style: TextStyle(color: PixColors.textSub)),
              ),
              Expanded(child: _dateField(_range?.end ?? DateTime.now())),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _panelOpen = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: PixColors.brand,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '确定',
                    style: TextStyle(fontSize: 15, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dateField(DateTime d) => GestureDetector(
    onTap: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: d,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );
      if (picked != null) {
        if (!mounted) return;
        setState(() {
          _range = DateTimeRange(start: _range?.start ?? picked, end: picked);
          _monthLabel = '自定义';
        });
      }
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: PixColors.divider, width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              PixFmt.ymd(d),
              style: const TextStyle(fontSize: 15, color: PixColors.textMain),
            ),
          ),
          const Icon(Icons.arrow_drop_down, size: 18, color: PixColors.textSub),
        ],
      ),
    ),
  );

  void _applyPreset(String label) {
    final now = DateTime.now();
    setState(() {
      _range = switch (label) {
        '全部' => null,
        '上月' => DateTimeRange(
          start: DateTime(now.year, now.month - 1, 1),
          end: DateTime(now.year, now.month, 0),
        ),
        '最近3个月' => DateTimeRange(
          start: DateTime(now.year, now.month - 2, 1),
          end: DateTime(now.year, now.month + 1, 0),
        ),
        '最近半年' => DateTimeRange(
          start: DateTime(now.year, now.month - 5, 1),
          end: DateTime(now.year, now.month + 1, 0),
        ),
        '最近一年' => _recentYearRange(now),
        _ => _range,
      };
      _monthLabel = label;
      _panelOpen = false;
    });
  }

  // ── FAB 记账：先过口令门禁，再进新建表单（new:<debit 账户>）──
  Widget _buildFab() {
    return Positioned(
      right: 20,
      bottom: 36,
      child: GestureDetector(
        onTap: _addEntryWithGate,
        child: Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: PixColors.card,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 8)],
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, size: 24, color: PixColors.textMain),
              Text(
                '记账',
                style: TextStyle(fontSize: 12, color: PixColors.textMain),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addEntryWithGate() async {
    final ok = await requestAmountEditUnlock(context, ref);
    if (!ok || !mounted) return;
    final accounts = await ref.read(accountsProvider.future);
    if (!mounted) return;
    final debit = accounts.where((a) => a.type == 'debit').toList();
    if (debit.isEmpty) {
      _toast('暂无可记账的储蓄卡账户');
      return;
    }
    await Navigator.of(
      context,
    ).pushNamed('/edit-txn', arguments: '$editTxnNewPrefix${debit.first.id}');
    if (!mounted) return;
    invalidateData(ref);
  }
}

/// 像素页格式化工具。
abstract final class PixFmt {
  static String plain(int minor) => (minor.abs() / 100.0).toStringAsFixed(2);

  /// ¥17,865.14 样式（截图 02）。
  static String thousands(int minor) {
    final v = minor.abs() / 100.0;
    final s = v.toStringAsFixed(2);
    final dot = s.indexOf('.');
    final intPart = s.substring(0, dot);
    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      buf.write(intPart[i]);
      final remain = intPart.length - 1 - i;
      if (remain > 0 && remain % 3 == 0) buf.write(',');
    }
    return '¥$buf.${s.substring(dot + 1)}';
  }

  static String mdhm(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  static String ymd(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }
}
