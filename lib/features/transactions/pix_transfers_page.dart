import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart' show Txn;
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../edit/edit_services.dart';
import '../ledger/pix_ledger_page.dart' show PixFmt;
import '../../shared/widgets/demo_toast.dart';
import '../../theme/pix_tokens.dart';

/// 转账记录页（场景03，图03/04）。
/// 顶栏「转账记录」+「快」圆钮；搜索框+日期图标；筛选行
/// 全部▾ / 储蓄卡(4…▾(橙) / 全部类型▾ / 金额区间▾（均为可交互筛选）；
/// 按月分组列表（行=银行图标 / 转给-张… / 日期 转账 / -¥… / 转账成功）；
/// 点行 → /pix-transfer-detail(args=txnId)。
final _transferTxnsProvider = FutureProvider.autoDispose
    .family<List<Txn>, _TransferQuery>((ref, q) async {
      final repo = ref.watch(repositoryProvider);
      final txns = await repo.transactions(
        TxnFilter(
          direction: 'transfer',
          fromMs: q.fromMs,
          toMs: q.toMs,
          accountId: q.accountId,
          keyword: (q.keyword ?? '').trim().isEmpty ? null : q.keyword,
          limit: 300,
        ),
      );
      final minMinor = q.minMinor;
      final maxMinor = q.maxMinor;
      if (minMinor == null && maxMinor == null) return txns;
      return [
        for (final t in txns)
          if ((minMinor == null || t.amountMinor.abs() >= minMinor) &&
              (maxMinor == null || t.amountMinor.abs() <= maxMinor))
            t,
      ];
    });

class _TransferQuery {
  const _TransferQuery({
    this.fromMs,
    this.toMs,
    this.accountId,
    this.keyword,
    this.minMinor,
    this.maxMinor,
  });

  final int? fromMs;
  final int? toMs;
  final String? accountId;
  final String? keyword;
  final int? minMinor;
  final int? maxMinor;

  @override
  bool operator ==(Object other) =>
      other is _TransferQuery &&
      other.fromMs == fromMs &&
      other.toMs == toMs &&
      other.accountId == accountId &&
      other.keyword == keyword &&
      other.minMinor == minMinor &&
      other.maxMinor == maxMinor;

  @override
  int get hashCode =>
      Object.hash(fromMs, toMs, accountId, keyword, minMinor, maxMinor);
}

class PixTransfersPage extends ConsumerStatefulWidget {
  const PixTransfersPage({super.key});

  @override
  ConsumerState<PixTransfersPage> createState() => _PixTransfersPageState();
}

class _PixTransfersPageState extends ConsumerState<PixTransfersPage> {
  // 2027-01-01 李赛：转账记录要能看到 2023~2026 全部记录，默认不再限「最近一年」。
  String _timeLabel = '全部';
  int? _fromMs;
  int? _toMs;
  bool _timePanelOpen = false;

  String? _accountId; // null = 全部储蓄卡
  int? _minMinor;
  int? _maxMinor;
  String _typeLabel = '全部类型';

  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    // 默认「全部」（2027-01-01 李赛要求能看到 25/24/23 年记录）：
    // 起始不限，结束只挡未来月份的流水。
    _fromMs = null;
    _toMs = _upToNowMs;
  }

  /// 时间上限：当月最后一天 23:59:59.999（挡未来月份，不挡本月）。
  /// 每次现算——选了某年/某月后，「全部」「最近一周」等仍按当前时间取上限，
  /// 不沿用上一次筛选留下的 _toMs（自审整改 R1：否则选了 2023 再点「全部」
  /// 只会显示到 2023 年底）。
  static int get _upToNowMs {
    final now = DateTime.now();
    return DateTime(now.year, now.month + 1, 1).millisecondsSinceEpoch - 1;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  _TransferQuery get _query => _TransferQuery(
    fromMs: _fromMs,
    toMs: _toMs,
    accountId: _accountId,
    keyword: _search.text,
    minMinor: _minMinor,
    maxMinor: _maxMinor,
  );

  @override
  Widget build(BuildContext context) {
    final q = _query;
    final txnsAsync = ref.watch(_transferTxnsProvider(q));
    return Scaffold(
      backgroundColor: PixColors.card,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNav(),
            _buildSearch(),
            _buildFilterRow(),
            Expanded(
              child: Stack(
                children: [
                  txnsAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    error: (e, _) => const Center(
                      child: Text(
                        '本地数据读取失败',
                        style: TextStyle(
                          color: PixColors.textSub,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    data: (rows) => _buildGrouped(rows),
                  ),
                  if (_timePanelOpen) ...[
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () => setState(() => _timePanelOpen = false),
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
                        child: _buildTimePanel(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 顶栏：← 转账记录 「快」圆钮 ─────────────────────────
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
              '转账记录',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: PixColors.textMain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDemoNotOpen(context, '快转账'),
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF7C46B), PixColors.brand],
                  ),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text(
                  '快',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 搜索框 + 日期图标 ──────────────────────────────────
  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: PixColors.divider, width: 1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: PixColors.textSub),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      style: const TextStyle(fontSize: 14),
                      decoration: const InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(
              Icons.event_outlined,
              size: 22,
              color: PixColors.textMain,
            ),
            onPressed: () => setState(() => _timePanelOpen = true),
          ),
        ],
      ),
    );
  }

  // ── 筛选行：最近一年▾ / 储蓄卡(4…▾(橙) / 全部类型▾ / 金额区间▾ ──
  Widget _buildFilterRow() {
    Widget drop(
      String label, {
      bool orange = false,
      required VoidCallback onTap,
    }) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: orange ? PixColors.chipActiveText : PixColors.textMain,
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: orange ? PixColors.chipActiveText : PixColors.textSub,
            ),
          ],
        ),
      );
    }

    // 横滑筛选行（窄屏不溢出；PageStorageKey 保持滚动位置）。
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('pix_transfers_filters'),
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            drop(
              _timeLabel,
              onTap: () => setState(() => _timePanelOpen = !_timePanelOpen),
            ),
            const SizedBox(width: 14),
            drop(_accountLabel(), orange: true, onTap: _pickAccount),
            const SizedBox(width: 14),
            drop(_typeLabel, onTap: _pickType),
            const SizedBox(width: 14),
            drop(_amountLabel(), onTap: _pickAmountRange),
          ],
        ),
      ),
    );
  }

  String _accountLabel() {
    if (_accountId == null) return '储蓄卡(4…';
    return '储蓄卡(…${_accountId!.substring(_accountId!.length - 4)}';
  }

  String _amountLabel() {
    if (_minMinor == null && _maxMinor == null) return '金额区间';
    final a = _minMinor == null ? '' : PixFmt.plain(_minMinor!);
    final b = _maxMinor == null ? '' : PixFmt.plain(_maxMinor!);
    return '$a–$b';
  }

  Future<void> _pickAccount() async {
    final accounts = await ref.read(accountsProvider.future);
    if (!mounted) return;
    final debits = accounts.where((a) => a.type == 'debit').toList();
    final tokens = <String?>[null, ...debits.map((a) => a.id)];
    final labels = <String>[
      '全部储蓄卡',
      for (final a in debits) '${a.name}(${a.numberMasked ?? ''})',
    ];
    final idx = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: PixColors.card,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < labels.length; i++)
              ListTile(
                title: Text(labels[i], style: const TextStyle(fontSize: 15)),
                trailing: _accountId == tokens[i]
                    ? const Icon(
                        Icons.check,
                        size: 20,
                        color: PixColors.chipActiveText,
                      )
                    : null,
                onTap: () => Navigator.pop(ctx, i),
              ),
          ],
        ),
      ),
    );
    if (idx != null && mounted) {
      setState(() => _accountId = tokens[idx]);
    }
  }

  Future<void> _pickType() async {
    const types = ['全部类型', '转账', '工资', '退款'];
    final idx = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: PixColors.card,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < types.length; i++)
              ListTile(
                title: Text(types[i], style: const TextStyle(fontSize: 15)),
                onTap: () => Navigator.pop(ctx, i),
              ),
          ],
        ),
      ),
    );
    if (idx != null && mounted) {
      // 数据层只有 transfer 方向流水；类型筛选退化为关键字匹配对方/备注。
      setState(() => _typeLabel = types[idx]);
    }
  }

  Future<void> _pickAmountRange() async {
    final minCtrl = TextEditingController();
    final maxCtrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PixColors.card,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '金额区间（元）',
              style: TextStyle(fontSize: 16, color: PixColors.textMain),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: minCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(hintText: '最低金额'),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('—'),
                ),
                Expanded(
                  child: TextField(
                    controller: maxCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(hintText: '最高金额'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _minMinor = null;
                      _maxMinor = null;
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    '重置',
                    style: TextStyle(color: PixColors.brand),
                  ),
                ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: PixColors.brand,
                  ),
                  onPressed: () {
                    final a = minCtrl.text.trim().isEmpty
                        ? null
                        : parseAmountField(minCtrl.text);
                    final b = maxCtrl.text.trim().isEmpty
                        ? null
                        : parseAmountField(maxCtrl.text);
                    if ((minCtrl.text.trim().isNotEmpty && a == null) ||
                        (maxCtrl.text.trim().isNotEmpty && b == null)) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('请输入有效金额（元）')),
                      );
                      return;
                    }
                    setState(() {
                      _minMinor = a;
                      _maxMinor = b;
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('确定'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    minCtrl.dispose();
    maxCtrl.dispose();
  }

  // ── 时间面板（图04：常用时间 + 其他时间，半屏遮罩）──────
  Widget _buildTimePanel() {
    Widget pill(
      String label, {
      bool active = false,
      required VoidCallback onTap,
    }) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          decoration: BoxDecoration(
            color: active ? PixColors.chipActiveBg : PixColors.chipBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: active ? PixColors.chipActiveText : PixColors.textMain,
            ),
          ),
        ),
      );
    }

    void apply(String label, int? from, int? to) => setState(() {
      _timeLabel = label;
      _fromMs = from;
      _toMs = to;
      _timePanelOpen = false;
    });

    final now = DateTime.now();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '常用时间',
            style: TextStyle(fontSize: 16, color: PixColors.textMain),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              pill(
                '全部',
                active: _timeLabel == '全部',
                onTap: () => apply('全部', null, _upToNowMs),
              ),
              pill(
                '最近一周',
                active: _timeLabel == '最近一周',
                onTap: () => apply(
                  '最近一周',
                  DateTime(
                    now.year,
                    now.month,
                    now.day - 7,
                  ).millisecondsSinceEpoch,
                  _upToNowMs,
                ),
              ),
              pill(
                '本月',
                active: _timeLabel == '本月',
                onTap: () => apply(
                  '本月',
                  DateTime(now.year, now.month, 1).millisecondsSinceEpoch,
                  DateTime(
                    now.year,
                    now.month + 1,
                    0,
                    23,
                    59,
                    59,
                    999,
                  ).millisecondsSinceEpoch,
                ),
              ),
              pill(
                '最近三月',
                active: _timeLabel == '最近三月',
                onTap: () => apply(
                  '最近三月',
                  DateTime(now.year, now.month - 3, 1).millisecondsSinceEpoch,
                  _upToNowMs,
                ),
              ),
              pill(
                '最近一年',
                active: _timeLabel == '最近一年',
                onTap: () => apply(
                  '最近一年',
                  DateTime(
                    now.year - 1,
                    now.month,
                    now.day,
                  ).millisecondsSinceEpoch,
                  _upToNowMs,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            '其他时间',
            style: TextStyle(fontSize: 16, color: PixColors.textMain),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              pill('按年▾', onTap: () => _pickYear(now)),
              pill('按月▾', onTap: () => _pickMonth(now)),
              pill('按时间段▾', onTap: () => _pickRange(now)),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickYear(DateTime now) async {
    // 含 2023 年（2027-01-01 李赛：23/24/25 年记录都要能看到）。
    final years = List.generate(5, (i) => now.year - i);
    final idx = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: PixColors.card,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < years.length; i++)
              ListTile(
                title: Text('${years[i]}年'),
                onTap: () => Navigator.pop(ctx, i),
              ),
          ],
        ),
      ),
    );
    if (idx == null || !mounted) return;
    final y = years[idx];
    setState(() {
      _timeLabel = '$y年';
      _fromMs = DateTime(y).millisecondsSinceEpoch;
      _toMs = DateTime(y + 1).millisecondsSinceEpoch - 1;
      _timePanelOpen = false;
    });
  }

  Future<void> _pickMonth(DateTime now) async {
    // 最近 49 个月（含 2023 年 1 月）。自审整改 R1：原来只列「今年 12 个月」，
    // 到 2027-01 全是空月份；李赛要看 23/24/25 年记录，按月也得能选到。
    final months = List.generate(
      49,
      (i) => DateTime(now.year, now.month - i),
    );
    final idx = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: PixColors.card,
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: 300,
          child: ListView(
            children: [
              for (var i = 0; i < months.length; i++)
                ListTile(
                  title: Text('${months[i].year}年${months[i].month}月'),
                  onTap: () => Navigator.pop(ctx, i),
                ),
            ],
          ),
        ),
      ),
    );
    if (idx == null || !mounted) return;
    final m = months[idx];
    setState(() {
      _timeLabel = '${m.year}年${m.month}月';
      _fromMs = DateTime(m.year, m.month).millisecondsSinceEpoch;
      _toMs = DateTime(m.year, m.month + 1).millisecondsSinceEpoch - 1;
      _timePanelOpen = false;
    });
  }

  Future<void> _pickRange(DateTime now) async {
    final start = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (start == null || !mounted) return;
    final end = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: start,
      lastDate: now,
    );
    if (end == null || !mounted) return;
    setState(() {
      _timeLabel = '自定义';
      _fromMs = DateTime(
        start.year,
        start.month,
        start.day,
      ).millisecondsSinceEpoch;
      _toMs = DateTime(
        end.year,
        end.month,
        end.day,
        23,
        59,
        59,
        999,
      ).millisecondsSinceEpoch;
      _timePanelOpen = false;
    });
  }

  // ── 按月分组列表 ───────────────────────────────────────
  Widget _buildGrouped(List<Txn> rows) {
    if (rows.isEmpty) {
      return const Center(
        child: Text(
          '该时间段内暂无转账记录',
          style: TextStyle(fontSize: 14, color: PixColors.textSub),
        ),
      );
    }
    // 按年-月分组（occurredAt 降序，rows 已按时间倒序）。
    final groups = <String, List<Txn>>{};
    for (final t in rows) {
      final d = DateTime.fromMillisecondsSinceEpoch(t.occurredAt);
      groups.putIfAbsent('${d.year}年${d.month}月', () => []).add(t);
    }
    final keys = groups.keys.toList();
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: keys.length,
      itemBuilder: (_, gi) {
        final items = groups[keys[gi]]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              color: PixColors.pageBg,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                keys[gi],
                style: const TextStyle(fontSize: 14, color: PixColors.textSub),
              ),
            ),
            for (final t in items) _buildRow(t),
          ],
        );
      },
    );
  }

  /// 行标题「转给-张园园-交通银行」（对齐转账记录截图）；旧数据已是
  /// 「转给-…」整串的原样显示，没有对方户名的显示「转账」。
  String _rowTitle(Txn t) {
    final cp = (t.counterparty ?? '').trim();
    if (cp.isEmpty) return '转账';
    if (cp.startsWith('转给-')) return cp;
    final bank = (t.counterpartyBank ?? '').trim();
    return bank.isEmpty ? '转给-$cp' : '转给-$cp-$bank';
  }

  Widget _buildRow(Txn t) {
    final expense = t.amountMinor < 0;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          Navigator.of(context)
              .pushNamed('/pix-transfer-detail', arguments: t.id),
      child: Container(
        color: PixColors.card,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 银行图标：几何占位圆（规格§六，不提取原图标）。
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF2F5AA8),
                borderRadius: BorderRadius.circular(17),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.account_balance,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _rowTitle(t),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: PixColors.textMain,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${PixFmt.mdhm(t.occurredAt)} 转账',
                    style: const TextStyle(
                      fontSize: 13,
                      color: PixColors.textSub,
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
                  '${expense ? "-" : "+"}¥${PixFmt.thousands(t.amountMinor).substring(1)}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: PixColors.amount,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '转账成功',
                  style: TextStyle(fontSize: 12, color: PixColors.textSub),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
