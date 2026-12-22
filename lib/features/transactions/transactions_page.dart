import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/periods.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../../router/fm_router.dart';
import '../../shared/widgets/fm_amount_text.dart';
import '../../shared/widgets/fm_async_builder.dart';
import '../../shared/widgets/fm_bottom_sheet.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_chip.dart';
import '../../shared/widgets/fm_dialog.dart';
import '../../shared/widgets/fm_empty_state.dart';
import '../../shared/widgets/fm_nav_bar.dart';
import '../../shared/widgets/fm_section_header.dart';
import '../../shared/widgets/fm_skeleton.dart';
import '../../shared/widgets/fm_transaction_row.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import '../accounts/account_widgets.dart';
import 'transaction_detail_sheet.dart';

enum TxnDatePreset { all, thisMonth, lastMonth, last3Months }

/// M3 流水明细：账户 chip + 汇总条 + 筛选 + 按日分组 + 分页。
class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key, this.query = const TxnQuery()});

  final TxnQuery query;

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  static const int _pageSize = 50;

  final _scroll = ScrollController();
  final _search = TextEditingController();

  List<Txn> _items = const [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  Object? _error;

  String? _accountId;
  TxnDatePreset _date = TxnDatePreset.all;
  String? _direction;
  Set<String> _categoryIds = {};
  MonthRange? _fixedMonth;
  String _keyword = '';
  bool _searchActive = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _accountId = widget.query.accountId;
    _fixedMonth = widget.query.month;
    final categoryId = widget.query.categoryId;
    if (categoryId != null) _categoryIds = {categoryId};
    _keyword = widget.query.keyword ?? '';
    _search.text = _keyword;
    _searchActive = _keyword.isNotEmpty;
    _scroll.addListener(_onScroll);
    _reload();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  MonthRange get _nowMonth => MonthRange.of(DateTime.now());

  TxnFilter _buildFilter({required int offset}) {
    final now = _nowMonth;
    MonthRange? month;
    int? fromMs;
    int? toMs;
    switch (_date) {
      case TxnDatePreset.all:
        month = _fixedMonth;
        break;
      case TxnDatePreset.thisMonth:
        month = now;
        break;
      case TxnDatePreset.lastMonth:
        month = now.previous;
        break;
      case TxnDatePreset.last3Months:
        fromMs = DateTime(now.year, now.month - 2).millisecondsSinceEpoch;
        toMs = now.endMs;
        break;
    }
    return TxnFilter(
      accountId: _accountId,
      month: month,
      fromMs: fromMs,
      toMs: toMs,
      direction: _direction,
      categoryIds: _categoryIds,
      keyword: _keyword.trim().isEmpty ? null : _keyword.trim(),
      limit: _pageSize,
      offset: offset,
    );
  }

  Future<void> _reload() async {
    final gen = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(repositoryProvider)
          .transactions(_buildFilter(offset: 0));
      if (!mounted || gen != _generation) return;
      setState(() {
        _items = page;
        _hasMore = page.length == _pageSize;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore || _error != null) return;
    final gen = _generation;
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(repositoryProvider)
          .transactions(_buildFilter(offset: _items.length));
      if (!mounted || gen != _generation) return;
      setState(() {
        _items = [..._items, ...page];
        _hasMore = page.length == _pageSize;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  Future<void> _refresh() async {
    await _reload();
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  bool get _hasFilter =>
      _date != TxnDatePreset.all ||
      _direction != null ||
      _categoryIds.isNotEmpty ||
      _keyword.trim().isNotEmpty;

  void _resetFilters() {
    setState(() {
      _date = TxnDatePreset.all;
      _direction = null;
      _categoryIds = {};
      _fixedMonth = null;
      _keyword = '';
      _search.text = '';
    });
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final categoryMap =
        ref.watch(categoryMapProvider).value ?? const <String, Category>{};
    final accountById = {for (final a in accounts) a.id: a};

    final income = _items
        .where((t) =>
            _isCny(t) && t.direction != 'transfer' && t.amountMinor > 0)
        .fold<int>(0, (sum, t) => sum + t.amountMinor);
    final expense = _items
        .where((t) =>
            _isCny(t) && t.direction != 'transfer' && t.amountMinor < 0)
        .fold<int>(0, (sum, t) => sum + -t.amountMinor);
    final groups = _groupByDay(_items);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: FmNavBar(
        title: '交易明细',
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(44, 44),
          onPressed: () {
            setState(() {
              _searchActive = !_searchActive;
              if (!_searchActive) {
                _keyword = '';
                _search.text = '';
              }
            });
            if (!_searchActive) _reload();
          },
          child: Icon(
            _searchActive ? CupertinoIcons.xmark : CupertinoIcons.search,
            size: 20,
            color: palette.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          _AccountChips(
            accounts: accounts,
            selectedId: _accountId,
            onSelect: (id) {
              setState(() {
                _accountId = id;
                _date = TxnDatePreset.all;
                _direction = null;
                _categoryIds = {};
              });
              if (_scroll.hasClients) _scroll.jumpTo(0);
              _reload();
            },
          ),
          if (_searchActive)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                FmSpace.s16,
                FmSpace.s4,
                FmSpace.s16,
                FmSpace.s8,
              ),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: FmSpace.s12),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(FmRadius.pill),
                  border: Border.all(
                    color: palette.divider,
                    width: FmBorder.hairline,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.search,
                      size: 16,
                      color: palette.textSecondary,
                    ),
                    const SizedBox(width: FmSpace.s8),
                    Expanded(
                      child: CupertinoTextField(
                        controller: _search,
                        autofocus: true,
                        decoration: const BoxDecoration(),
                        padding: EdgeInsets.zero,
                        placeholder: '搜索对方、备注或类型',
                        style: FmText.bodyS.copyWith(color: palette.textPrimary),
                        placeholderStyle:
                            FmText.bodyS.copyWith(color: palette.textTertiary),
                        onChanged: (value) {
                          _keyword = value;
                          _reload();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: _loading
                ? const FmPageSkeleton()
                : _error != null
                    ? FmErrorView(onRetry: _reload)
                    : _items.isEmpty
                        ? _EmptyBody(
                            filtered: _hasFilter,
                            onReset: _resetFilters,
                            onImport: () =>
                                FmRoutes.push(context, FmRoutes.importCenter),
                          )
                        : CustomScrollView(
                            controller: _scroll,
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            slivers: [
                              CupertinoSliverRefreshControl(
                                onRefresh: _refresh,
                              ),
                              SliverPersistentHeader(
                                pinned: true,
                                delegate: _SummaryDelegate(
                                  incomeMinor: income,
                                  expenseMinor: expense,
                                ),
                              ),
                              SliverToBoxAdapter(
                                child: _FilterBar(
                                  dateLabel: _dateLabel(),
                                  dateActive: _date != TxnDatePreset.all,
                                  typeLabel: _typeLabel(),
                                  typeActive: _direction != null,
                                  categoryLabel: _categoryIds.isEmpty
                                      ? '分类'
                                      : '分类·${_categoryIds.length}',
                                  categoryActive: _categoryIds.isNotEmpty,
                                  canReset: _hasFilter,
                                  onDate: _pickDate,
                                  onType: _pickType,
                                  onCategory: _pickCategories,
                                  onReset: _resetFilters,
                                ),
                              ),
                              SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final group = groups[index];
                                    return _DayGroup(
                                      dayLabel: formatDayHeader(
                                        group.items.first.occurredAt,
                                      ),
                                      items: group.items,
                                      categoryMap: categoryMap,
                                      accountById: accountById,
                                      onTap: (txn) => openTransactionDetail(
                                        context,
                                        txn.id,
                                        accountMasked:
                                            accountById[txn.accountId]
                                                ?.numberMasked,
                                      ),
                                    );
                                  },
                                  childCount: groups.length,
                                ),
                              ),
                              SliverToBoxAdapter(
                                child: _ListFooter(
                                  loadingMore: _loadingMore,
                                  hasMore: _hasMore,
                                ),
                              ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }

  String _dateLabel() {
    switch (_date) {
      case TxnDatePreset.all:
        return '日期';
      case TxnDatePreset.thisMonth:
        return '本月';
      case TxnDatePreset.lastMonth:
        return '上月';
      case TxnDatePreset.last3Months:
        return '近三个月';
    }
  }

  String _typeLabel() {
    switch (_direction) {
      case 'income':
        return '收入';
      case 'expense':
        return '支出';
      default:
        return '类型';
    }
  }

  Future<void> _pickDate() async {
    final index = await showFmActionSheet(
      context,
      title: '选择日期范围',
      options: const ['全部时间', '本月', '上月', '近三个月'],
      selectedIndex: _date.index,
    );
    if (index == null) return;
    setState(() => _date = TxnDatePreset.values[index]);
    _reload();
  }

  Future<void> _pickType() async {
    const options = ['全部', '收入', '支出'];
    final current =
        _direction == 'income' ? 1 : (_direction == 'expense' ? 2 : 0);
    final index = await showFmActionSheet(
      context,
      title: '选择类型',
      options: options,
      selectedIndex: current,
    );
    if (index == null) return;
    setState(() {
      _direction =
          index == 0 ? null : (index == 1 ? 'income' : 'expense');
    });
    _reload();
  }

  Future<void> _pickCategories() async {
    final categories = ref.read(categoriesProvider).value ?? const <Category>[];
    if (categories.isEmpty) return;
    var pending = Set<String>.from(_categoryIds);
    await showFmBottomSheet(
      context,
      title: '选择分类',
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          final palette = FmTheme.paletteOf(context);
          return Column(
            children: [
              for (final c in categories)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setSheetState(() {
                      if (!pending.remove(c.id) && pending.length < 10) {
                        pending.add(c.id);
                      }
                    });
                  },
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: palette.divider,
                          width: FmBorder.hairline,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            c.name,
                            style: FmText.body.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        Icon(
                          pending.contains(c.id)
                              ? CupertinoIcons.checkmark_square_fill
                              : CupertinoIcons.square,
                          size: 18,
                          color: pending.contains(c.id)
                              ? palette.primary
                              : palette.textTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              Text(
                '最多选择 10 项',
                style: FmText.caption.copyWith(color: palette.textTertiary),
              ),
              const SizedBox(height: FmSpace.s12),
              Row(
                children: [
                  Expanded(
                    child: FmButton(
                      label: '重置',
                      variant: FmButtonVariant.secondary,
                      onPressed: () => setSheetState(() => pending = {}),
                    ),
                  ),
                  const SizedBox(width: FmSpace.s8),
                  Expanded(
                    child: FmButton(
                      label: '确定',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
    setState(() => _categoryIds = pending);
    _reload();
  }

  List<_DayGroupData> _groupByDay(List<Txn> txns) {
    final result = <_DayGroupData>[];
    for (final txn in txns) {
      if (result.isEmpty ||
          !isSameLocalDay(result.last.items.first.occurredAt, txn.occurredAt)) {
        result.add(_DayGroupData(items: [txn]));
      } else {
        result.last.items.add(txn);
      }
    }
    return result;
  }
}

class _DayGroupData {
  _DayGroupData({required this.items});

  final List<Txn> items;

  int get income => items
      .where((t) =>
          _isCny(t) && t.direction != 'transfer' && t.amountMinor > 0)
      .fold(0, (sum, t) => sum + t.amountMinor);

  int get expense => items
      .where((t) =>
          _isCny(t) && t.direction != 'transfer' && t.amountMinor < 0)
      .fold(0, (sum, t) => sum + -t.amountMinor);
}

/// 汇总只纳入本币流水（BUG-09）。
bool _isCny(Txn t) => t.currency.toUpperCase() == 'CNY';

/// 日分组汇总：金额随全局显隐状态切换（BUG-01）。
class _DayGroupSummary extends StatelessWidget {
  const _DayGroupSummary({
    required this.incomeMinor,
    required this.expenseMinor,
  });

  final int incomeMinor;
  final int expenseMinor;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final style = FmText.nano.copyWith(color: palette.textTertiary);
    return AnimatedBuilder(
      animation: Listenable.merge([
        FmAmountVisibility.hidden,
        FmAmountVisibility.privacyLocked,
      ]),
      builder: (context, _) {
        final text = FmAmountVisibility.effectiveHidden
            ? '收入 $amountHiddenPlaceholder  支出 $amountHiddenPlaceholder'
            : '收入 ${formatMinor(incomeMinor)}  支出 ${formatMinor(expenseMinor)}';
        return Text(text, style: style);
      },
    );
  }
}

class _DayGroup extends StatelessWidget {
  const _DayGroup({
    required this.dayLabel,
    required this.items,
    required this.categoryMap,
    required this.accountById,
    required this.onTap,
  });

  final String dayLabel;
  final List<Txn> items;
  final Map<String, Category> categoryMap;
  final Map<String, Account> accountById;
  final ValueChanged<Txn> onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final group = _DayGroupData(items: items);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
          color: palette.background,
          child: Row(
            children: [
              Text(
                dayLabel,
                style: FmText.caption.copyWith(color: palette.textSecondary),
              ),
              const Spacer(),
              _DayGroupSummary(
                incomeMinor: group.income,
                expenseMinor: group.expense,
              ),
            ],
          ),
        ),
        Container(
          color: palette.surface,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++)
                FmTransactionRow(
                  txn: items[i],
                  category: categoryMap[items[i].categoryId],
                  accountMasked: accountById[items[i].accountId]?.numberMasked,
                  showDivider: i != items.length - 1,
                  onTap: () => onTap(items[i]),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountChips extends StatelessWidget {
  const _AccountChips({
    required this.accounts,
    required this.selectedId,
    required this.onSelect,
  });

  final List<Account> accounts;
  final String? selectedId;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          FmSpace.s16,
          FmSpace.s8,
          FmSpace.s16,
          FmSpace.s8,
        ),
        children: [
          FmChip(
            label: '全部',
            selected: selectedId == null,
            onTap: () => onSelect(null),
          ),
          for (final account in accounts) ...[
            const SizedBox(width: FmSpace.s8),
            FmChip(
              label: fmAccountTypeLabel(account.type),
              trailing:
                  fmCardTail(account).isEmpty ? null : fmCardTail(account),
              selected: selectedId == account.id,
              onTap: () => onSelect(account.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.dateLabel,
    required this.dateActive,
    required this.typeLabel,
    required this.typeActive,
    required this.categoryLabel,
    required this.categoryActive,
    required this.canReset,
    required this.onDate,
    required this.onType,
    required this.onCategory,
    required this.onReset,
  });

  final String dateLabel;
  final bool dateActive;
  final String typeLabel;
  final bool typeActive;
  final String categoryLabel;
  final bool categoryActive;
  final bool canReset;
  final VoidCallback onDate;
  final VoidCallback onType;
  final VoidCallback onCategory;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      height: 44,
      color: palette.surface,
      padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
      child: Row(
        children: [
          _FilterButton(label: dateLabel, active: dateActive, onTap: onDate),
          const SizedBox(width: FmSpace.s8),
          _FilterButton(label: typeLabel, active: typeActive, onTap: onType),
          const SizedBox(width: FmSpace.s8),
          _FilterButton(
            label: categoryLabel,
            active: categoryActive,
            onTap: onCategory,
          ),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: canReset ? onReset : null,
            child: Text(
              '重置',
              style: FmText.bodyS.copyWith(
                color: canReset ? palette.primary : palette.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s8),
        decoration: BoxDecoration(
          color: active ? palette.primaryContainer : palette.surfaceAlt,
          borderRadius: BorderRadius.circular(FmRadius.s),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: FmText.caption.copyWith(
                color: active ? palette.primary : palette.textSecondary,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              CupertinoIcons.chevron_down,
              size: 12,
              color: active ? palette.primary : palette.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryDelegate extends SliverPersistentHeaderDelegate {
  const _SummaryDelegate({
    required this.incomeMinor,
    required this.expenseMinor,
  });

  final int incomeMinor;
  final int expenseMinor;

  @override
  double get minExtent => 56;

  @override
  double get maxExtent => 56;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return FmSummaryBar(incomeMinor: incomeMinor, expenseMinor: expenseMinor);
  }

  @override
  bool shouldRebuild(covariant _SummaryDelegate oldDelegate) =>
      oldDelegate.incomeMinor != incomeMinor ||
      oldDelegate.expenseMinor != expenseMinor;
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.loadingMore, required this.hasMore});

  final bool loadingMore;
  final bool hasMore;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return SizedBox(
      height: 48,
      child: Center(
        child: loadingMore
            ? const CupertinoActivityIndicator(radius: 8)
            : Text(
                hasMore ? '' : '没有更多了',
                style: FmText.caption.copyWith(color: palette.textTertiary),
              ),
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({
    required this.filtered,
    required this.onReset,
    required this.onImport,
  });

  final bool filtered;
  final VoidCallback onReset;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    if (filtered) {
      return FmEmptyState(
        title: '数据筛选后，没有合法数据',
        description: '请选择其他条件筛选',
        actionLabel: '重置筛选',
        onAction: onReset,
      );
    }
    return FmEmptyState(
      title: '暂无交易明细',
      description: '导入账单文件后，流水会自动出现在这里。',
      actionLabel: '去导入',
      onAction: onImport,
      slot: 'P31',
    );
  }
}
