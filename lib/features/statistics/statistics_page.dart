import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/periods.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../../data/services/balance_service.dart';
import '../../router/fm_router.dart';
import '../../shared/widgets/fm_amount_text.dart';
import '../../shared/widgets/fm_async_builder.dart';
import '../../shared/widgets/fm_category_icon.dart';
import '../../shared/widgets/fm_empty_state.dart';
import '../../shared/widgets/fm_nav_bar.dart';
import '../../shared/widgets/fm_section_header.dart';
import '../../shared/widgets/fm_skeleton.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

enum StatsView { share, trend, assets }

/// M4 收支统计：汇总卡 + 分类占比 / 月度趋势 / 资产负债三视图。
class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});

  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> {
  MonthRange _month = MonthRange.of(DateTime.now());
  StatsView _view = StatsView.share;
  int _trendMonths = 6;
  String? _highlightedCategory;
  int? _selectedTrendIndex;

  MonthRange get _current => MonthRange.of(DateTime.now());

  bool get _canGoNext => !_month.sameAs(_current);

  MonthRange get _nextMonth => _month.month == 12
      ? MonthRange(_month.year + 1, 1)
      : MonthRange(_month.year, _month.month + 1);

  void _shiftMonth(int delta) {
    if (delta > 0 && !_canGoNext) return;
    final next = delta < 0 ? _month.previous : _nextMonth;
    setState(() {
      _month = next;
      _highlightedCategory = null;
      _selectedTrendIndex = null;
    });
  }

  Future<void> _toggleAmounts() async {
    FmAmountVisibility.toggle();
    await ref
        .read(repositoryProvider)
        .setSetting(FmAmountVisibility.settingKey, FmAmountVisibility.hidden.value ? '1' : '0');
  }

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final summary = ref.watch(monthlySummaryProvider(_month));
    final stats = ref.watch(categoryStatsProvider(_month));
    final trend = ref.watch(monthTrendNProvider((_month, _trendMonths)));
    final assets = ref.watch(assetSummaryProvider);
    final local = ref.watch(localDataStatsProvider);

    final hasError = summary.hasError ||
        stats.hasError ||
        trend.hasError ||
        assets.hasError ||
        local.hasError;
    final ready = summary.value != null &&
        stats.value != null &&
        trend.value != null &&
        assets.value != null &&
        local.value != null;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: FmNavBar(title: '收支统计', trailing: _monthSwitcher(palette)),
      body: !ready && !hasError
          ? const FmPageSkeleton()
          : hasError
              ? FmErrorView(
                  onRetry: () {
                    ref.invalidate(monthlySummaryProvider);
                    ref.invalidate(categoryStatsProvider);
                    ref.invalidate(monthTrendNProvider);
                    ref.invalidate(assetSummaryProvider);
                    ref.invalidate(localDataStatsProvider);
                  },
                )
              : _content(palette, summary.value!, stats.value!, trend.value!,
                  assets.value!, local.value!),
    );
  }

  Widget _monthSwitcher(FmPalette palette) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _shiftMonth(-1),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: FmSpace.s4),
            child: Icon(CupertinoIcons.chevron_left, size: 20),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _pickMonth,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: FmSpace.s8),
            child: Text(
              _month.fullLabel,
              style: FmText.bodyL.copyWith(color: palette.textPrimary),
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _canGoNext ? () => _shiftMonth(1) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: FmSpace.s4),
            child: Icon(
              CupertinoIcons.chevron_right,
              size: 20,
              color: _canGoNext ? palette.textPrimary : palette.textTertiary,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickMonth() async {
    final now = DateTime.now();
    final months = <MonthRange>[];
    var cursor = MonthRange(now.year, now.month);
    for (var i = 0; i < 24; i++) {
      months.add(cursor);
      cursor = cursor.previous;
    }
    final index = await showFmMonthPicker(context, months, _month);
    if (index == null || !mounted) return;
    setState(() {
      _month = months[index];
      _highlightedCategory = null;
      _selectedTrendIndex = null;
    });
  }

  Widget _content(
    FmPalette palette,
    MonthlySummary summary,
    List<CategoryStat> stats,
    List<MonthStat> trend,
    AssetSummary assets,
    LocalDataStats local,
  ) {
    final views = <Widget>[
      _ShareView(
        stats: stats,
        totalExpenseMinor: summary.expenseMinor,
        highlighted: _highlightedCategory,
        onSelect: (id) => setState(() => _highlightedCategory = id),
        onOpenTransactions: (stat) => FmRoutes.pushTransactions(
          context,
          categoryId: stat.categoryId,
          month: _month,
        ),
        onImport: () => FmRoutes.push(context, FmRoutes.importCenter),
        noData: local.transactions == 0,
      ),
      _TrendView(
        stats: trend,
        months: _trendMonths,
        selectedIndex: _selectedTrendIndex,
        onSelectIndex: (index) =>
            setState(() => _selectedTrendIndex = index),
        onMonthsChanged: (months) => setState(() {
          _trendMonths = months;
          _selectedTrendIndex = null;
        }),
      ),
      _AssetsView(summary: assets),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: FmSpace.s24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryCard(
                summary: summary,
                onToggle: _toggleAmounts,
              ),
              const SizedBox(height: FmSpace.s12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
                child: _SegmentedView(
                  view: _view,
                  onChanged: (view) => setState(() => _view = view),
                ),
              ),
              const SizedBox(height: FmSpace.s8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: KeyedSubtree(
                  key: ValueKey<StatsView>(_view),
                  child: views[_view.index],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── 汇总卡 ─────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary, required this.onToggle});

  final MonthlySummary summary;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final moment = summary.expenseMoM;
    return Container(
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, FmSpace.s12, FmSpace.s16, 0),
      padding: const EdgeInsets.all(FmSpace.s16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Metric(
                  label: '本月支出',
                  valueMinor: summary.expenseMinor,
                  tone: FmAmountTone.expense,
                ),
              ),
              Expanded(
                child: _Metric(
                  label: '本月收入',
                  valueMinor: summary.incomeMinor,
                  tone: FmAmountTone.income,
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onToggle,
                child: ValueListenableBuilder<bool>(
                  valueListenable: FmAmountVisibility.hidden,
                  builder: (context, hidden, _) => paddedTapTarget(
                    Icon(
                      hidden
                          ? CupertinoIcons.eye_slash
                          : CupertinoIcons.eye,
                      size: 20,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FmSpace.s12),
          Row(
            children: [
              Expanded(
                child: _Metric(
                  label: '结余',
                  valueMinor: summary.netMinor,
                  tone: summary.netMinor >= 0
                      ? FmAmountTone.income
                      : FmAmountTone.loss,
                  style: FmText.h3,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '较上月变化',
                    style: FmText.caption.copyWith(color: palette.textSecondary),
                  ),
                  Text(
                    moment == null ? '--' : formatChange(moment),
                    style: FmText.caption.copyWith(
                      color: moment == null
                          ? palette.textTertiary
                          : (moment > 0 ? FmColors.warning : FmColors.success),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.valueMinor,
    required this.tone,
    this.style,
  });

  final String label;
  final int valueMinor;
  final FmAmountTone tone;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: FmText.caption.copyWith(color: palette.textSecondary)),
        const SizedBox(height: FmSpace.s4),
        FmAmountText(
          valueMinor: valueMinor,
          style: style ?? FmText.h2,
          sign: valueMinor < 0 ? FmAmountSign.always : FmAmountSign.never,
          tone: tone,
        ),
      ],
    );
  }
}

// ───────────────────────── 分段控件 ─────────────────────────

class _SegmentedView extends StatelessWidget {
  const _SegmentedView({required this.view, required this.onChanged});

  final StatsView view;
  final ValueChanged<StatsView> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    const labels = ['分类占比', '月度趋势', '资产负债'];
    return Container(
      height: 32,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(FmRadius.m),
      ),
      child: Row(
        children: [
          for (var i = 0; i < StatsView.values.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(StatsView.values[i]),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: view.index == i
                        ? palette.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(FmRadius.s),
                  ),
                  child: Text(
                    labels[i],
                    style: FmText.bodyS.copyWith(
                      color: view.index == i
                          ? palette.primary
                          : palette.textSecondary,
                      fontWeight:
                          view.index == i ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────────────────────── 分类占比 ─────────────────────────

class _ShareView extends StatelessWidget {
  const _ShareView({
    required this.stats,
    required this.totalExpenseMinor,
    required this.highlighted,
    required this.onSelect,
    required this.onOpenTransactions,
    required this.onImport,
    required this.noData,
  });

  final List<CategoryStat> stats;
  final int totalExpenseMinor;
  final String? highlighted;
  final ValueChanged<String?> onSelect;
  final ValueChanged<CategoryStat> onOpenTransactions;
  final VoidCallback onImport;
  final bool noData;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    if (noData) {
      return FmEmptyState(
        title: '暂无数据',
        description: '导入账单文件后即可查看收支统计。',
        actionLabel: '去导入',
        onAction: onImport,
        slot: 'P34',
      );
    }
    if (stats.isEmpty) {
      return const FmEmptyState(
        title: '本月暂无支出',
        description: '本月没有支出流水，暂时无法生成分类占比。',
        compact: true,
      );
    }

    final segments = _segments(stats);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(
            FmSpace.s16,
            FmSpace.s12,
            FmSpace.s16,
            0,
          ),
          padding: const EdgeInsets.all(FmSpace.s16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: FmRadius.card,
            border: Border.all(color: palette.divider, width: FmBorder.hairline),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 200,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final diameter = math.min(width, 200) * 0.78;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        final center =
                            Offset(width / 2, constraints.maxHeight / 2);
                        final vector = details.localPosition - center;
                        final angle = math.atan2(vector.dy, vector.dx) +
                            math.pi / 2;
                        final normalized = angle < 0 ? angle + math.pi * 2 : angle;
                        var cumulative = 0.0;
                        for (final segment in segments) {
                          cumulative += segment.share * math.pi * 2;
                          if (normalized <= cumulative) {
                            onSelect(segment.categoryId);
                            return;
                          }
                        }
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: Size(width, constraints.maxHeight),
                            painter: _RingPainter(
                              segments: segments,
                              trackColor: palette.surfaceAlt,
                              gap: 2,
                              strokeWidth: 18,
                              diameter: diameter,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '本月支出',
                                style: FmText.caption.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                              const SizedBox(height: FmSpace.s4),
                              FmAmountText(
                                valueMinor: totalExpenseMinor,
                                style: FmText.h3,
                                tone: FmAmountTone.neutral,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: FmSpace.s8),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: FmSpace.s16,
                  runSpacing: FmSpace.s8,
                  children: [
                    for (final segment in segments)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: segment.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: FmSpace.s4),
                          Text(
                            segment.name,
                            style: FmText.bodyS.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(width: FmSpace.s4),
                          Text(
                            formatPercent(segment.share),
                            style: FmText.bodyS.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: FmSpace.s16),
        const FmSectionHeader(title: '分类排行'),
        Container(
          margin: const EdgeInsets.fromLTRB(
            FmSpace.s16,
            FmSpace.s8,
            FmSpace.s16,
            0,
          ),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: FmRadius.card,
            border: Border.all(color: palette.divider, width: FmBorder.hairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < stats.length; i++)
                _RankingRow(
                  stat: stats[i],
                  highlighted: highlighted == stats[i].categoryId,
                  showDivider: i != stats.length - 1,
                  onTap: stats[i].categoryId == 'other_expense'
                      ? null
                      : () => onOpenTransactions(stats[i]),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<_RingSegment> _segments(List<CategoryStat> stats) {
    final colors = <Color>[];
    var othersMinor = 0;
    var total = 0;
    for (final stat in stats) {
      total += stat.amountMinor;
    }
    for (var i = 0; i < stats.length; i++) {
      if (i < 8) {
        colors.add(FmColors.category(stats[i].colorIndex));
      } else {
        othersMinor += stats[i].amountMinor;
      }
    }
    final segments = <_RingSegment>[
      for (var i = 0; i < math.min(stats.length, 8); i++)
        _RingSegment(
          categoryId: stats[i].categoryId,
          name: stats[i].name,
          share: total == 0 ? 0 : stats[i].amountMinor / total,
          color: FmColors.category(stats[i].colorIndex),
        ),
    ];
    if (othersMinor > 0) {
      segments.add(
        _RingSegment(
          categoryId: 'other_expense',
          name: '其他',
          share: total == 0 ? 0 : othersMinor / total,
          color: FmColors.category(12),
        ),
      );
    }
    return segments;
  }
}

class _RingSegment {
  const _RingSegment({
    required this.categoryId,
    required this.name,
    required this.share,
    required this.color,
  });

  final String categoryId;
  final String name;
  final double share;
  final Color color;
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.segments,
    required this.trackColor,
    required this.gap,
    required this.strokeWidth,
    required this.diameter,
  });

  final List<_RingSegment> segments;
  final Color trackColor;
  final double gap;
  final double strokeWidth;
  final double diameter;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = diameter / 2 - strokeWidth / 2;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    final gapRadians = gap / radius;
    var start = -math.pi / 2 + gapRadians / 2;
    for (final segment in segments) {
      final sweep = segment.share * math.pi * 2 - gapRadians;
      if (sweep <= 0) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt
        ..color = segment.color;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep + gapRadians;
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.segments != segments ||
      oldDelegate.diameter != diameter ||
      oldDelegate.trackColor != trackColor;
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({
    required this.stat,
    required this.highlighted,
    required this.showDivider,
    required this.onTap,
  });

  final CategoryStat stat;
  final bool highlighted;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final color = FmColors.category(stat.colorIndex);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: FmGrid.rowHeightSingle,
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
        decoration: BoxDecoration(
          color: highlighted ? palette.primaryContainer : null,
          border: showDivider
              ? Border(
                  bottom: BorderSide(
                    color: palette.divider,
                    width: FmBorder.hairline,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            FmCategoryIcon(iconKey: stat.icon, colorIndex: stat.colorIndex),
            const SizedBox(width: FmSpace.s12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stat.name,
                    style: FmText.body.copyWith(color: palette.textPrimary),
                  ),
                  const SizedBox(height: FmSpace.s4),
                  Stack(
                    children: [
                      Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: palette.surfaceAlt,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: stat.share.clamp(0.0, 1.0),
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: FmSpace.s12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FmAmountText(
                  valueMinor: stat.amountMinor,
                  style: FmText.body.copyWith(fontWeight: FontWeight.w600),
                  tone: FmAmountTone.neutral,
                ),
                const SizedBox(height: FmSpace.s2),
                Text(
                  '${formatPercent(stat.share)} / ${stat.count} 笔',
                  style: FmText.caption.copyWith(color: palette.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── 月度趋势 ─────────────────────────

class _TrendView extends StatelessWidget {
  const _TrendView({
    required this.stats,
    required this.months,
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.onMonthsChanged,
  });

  final List<MonthStat> stats;
  final int months;
  final int? selectedIndex;
  final ValueChanged<int?> onSelectIndex;
  final ValueChanged<int> onMonthsChanged;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(
            FmSpace.s16,
            FmSpace.s12,
            FmSpace.s16,
            0,
          ),
          padding: const EdgeInsets.all(FmSpace.s16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: FmRadius.card,
            border: Border.all(color: palette.divider, width: FmBorder.hairline),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const _LegendDot(
                    color: FmColors.chartSeriesIncome,
                    label: '收入',
                  ),
                  const SizedBox(width: FmSpace.s12),
                  const _LegendDot(
                    color: FmColors.chartSeriesExpense,
                    label: '支出',
                  ),
                  const SizedBox(width: FmSpace.s12),
                  const _LegendDot(
                    color: FmColors.chartSeriesNet,
                    label: '结余',
                  ),
                  const Spacer(),
                  _RangeButton(
                    label: '近 6 个月',
                    active: months == 6,
                    onTap: () => onMonthsChanged(6),
                  ),
                  const SizedBox(width: FmSpace.s8),
                  _RangeButton(
                    label: '近 12 个月',
                    active: months == 12,
                    onTap: () => onMonthsChanged(12),
                  ),
                ],
              ),
              const SizedBox(height: FmSpace.s12),
              ValueListenableBuilder<bool>(
                valueListenable: FmAmountVisibility.hidden,
                builder: (context, hidden, _) {
                  return SizedBox(
                    height: 220,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onLongPressStart: (details) {
                            final index = _indexFor(
                              details.localPosition.dx,
                              constraints.maxWidth,
                              stats.length,
                            );
                            if (index != null) onSelectIndex(index);
                          },
                          onLongPressEnd: (_) => onSelectIndex(null),
                          child: Stack(
                            children: [
                              CustomPaint(
                                size: Size(constraints.maxWidth, 220),
                                painter: _TrendPainter(
                                  stats: stats,
                                  hidden: hidden,
                                  gridColor: FmColors.chartGrid,
                                  axisColor: palette.textTertiary,
                                  incomeColor: FmColors.chartSeriesIncome,
                                  expenseColor: FmColors.chartSeriesExpense,
                                  netColor: FmColors.chartSeriesNet,
                                  labelStyle: FmText.micro.copyWith(
                                    color: palette.textTertiary,
                                  ),
                                ),
                              ),
                              if (selectedIndex != null &&
                                  selectedIndex! < stats.length)
                                Positioned(
                                  top: 0,
                                  right: FmSpace.s8,
                                  child: _TrendTooltip(
                                    stat: stats[selectedIndex!],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  int? _indexFor(double dx, double width, int count) {
    const marginLeft = 40.0;
    const marginRight = 8.0;
    final usable = width - marginLeft - marginRight;
    if (usable <= 0 || count == 0) return null;
    final index = ((dx - marginLeft) / usable * count).floor();
    if (index < 0 || index >= count) return null;
    return index;
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: FmSpace.s4),
        Text(label, style: FmText.caption.copyWith(color: palette.textSecondary)),
      ],
    );
  }
}

class _RangeButton extends StatelessWidget {
  const _RangeButton({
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
      child: Text(
        label,
        style: FmText.caption.copyWith(
          color: active ? palette.primary : palette.textSecondary,
          fontWeight: active ? FontWeight.w500 : FontWeight.w400,
        ),
      ),
    );
  }
}

class _TrendTooltip extends StatelessWidget {
  const _TrendTooltip({required this.stat});

  final MonthStat stat;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      padding: const EdgeInsets.all(FmSpace.s8),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(FmRadius.m),
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            stat.month.fullLabel,
            style: FmText.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s4),
          _TooltipRow(label: '收入', minor: stat.incomeMinor),
          _TooltipRow(label: '支出', minor: -stat.expenseMinor),
          _TooltipRow(label: '结余', minor: stat.netMinor),
        ],
      ),
    );
  }
}

class _TooltipRow extends StatelessWidget {
  const _TooltipRow({required this.label, required this.minor});

  final String label;
  final int minor;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: FmText.micro.copyWith(color: palette.textTertiary)),
        const SizedBox(width: FmSpace.s8),
        FmAmountText(
          valueMinor: minor,
          style: FmText.caption.copyWith(color: palette.textPrimary),
          tone: FmAmountTone.neutral,
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({
    required this.stats,
    required this.hidden,
    required this.gridColor,
    required this.axisColor,
    required this.incomeColor,
    required this.expenseColor,
    required this.netColor,
    required this.labelStyle,
  });

  final List<MonthStat> stats;
  final bool hidden;
  final Color gridColor;
  final Color axisColor;
  final Color incomeColor;
  final Color expenseColor;
  final Color netColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 40.0;
    const marginRight = 8.0;
    const marginTop = 12.0;
    const marginBottom = 22.0;
    final plotWidth = size.width - marginLeft - marginRight;
    final plotHeight = size.height - marginTop - marginBottom;
    if (plotWidth <= 0 || plotHeight <= 0 || stats.isEmpty) return;

    var maxValue = 0.0;
    var minValue = 0.0;
    for (final stat in stats) {
      maxValue = math.max(maxValue, stat.incomeMinor / 100.0);
      maxValue = math.max(maxValue, stat.expenseMinor / 100.0);
      maxValue = math.max(maxValue, stat.netMinor / 100.0);
      minValue = math.min(minValue, stat.netMinor / 100.0);
    }
    if (maxValue == 0 && minValue == 0) maxValue = 1;
    final span = maxValue - minValue == 0 ? 1.0 : maxValue - minValue;

    double yFor(double yuan) =>
        marginTop + (maxValue - yuan) / span * plotHeight;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = FmBorder.hairline;
    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = FmBorder.hairline;

    for (var i = 0; i <= 4; i++) {
      final value = maxValue - span / 4 * i;
      final y = marginTop + plotHeight / 4 * i;
      canvas.drawLine(
        Offset(marginLeft, y),
        Offset(size.width - marginRight, y),
        gridPaint,
      );
      final text = hidden ? '••' : _compactYuan(value);
      final painter = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: marginLeft - 4);
      painter.paint(canvas, Offset(marginLeft - painter.width - 4, y - 6));
    }

    final baselineY = yFor(minValue > 0 ? minValue : 0);
    canvas.drawLine(
      Offset(marginLeft, baselineY),
      Offset(size.width - marginRight, baselineY),
      axisPaint,
    );

    final groupWidth = plotWidth / stats.length;
    final barWidth = math.min(10.0, groupWidth / 4);
    for (var i = 0; i < stats.length; i++) {
      final centerX = marginLeft + groupWidth * (i + 0.5);
      final incomeTop = yFor(stats[i].incomeMinor / 100.0);
      final expenseTop = yFor(stats[i].expenseMinor / 100.0);
      final incomeRect = Rect.fromLTRB(
        centerX - barWidth - 2,
        incomeTop,
        centerX - 2,
        baselineY,
      );
      final expenseRect = Rect.fromLTRB(
        centerX + 2,
        expenseTop,
        centerX + 2 + barWidth,
        baselineY,
      );
      final barPaint = Paint()..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(incomeRect, const Radius.circular(2)),
        barPaint..color = incomeColor,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(expenseRect, const Radius.circular(2)),
        barPaint..color = expenseColor,
      );

      final painter = TextPainter(
        text: TextSpan(text: stats[i].month.label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: groupWidth);
      painter.paint(
        canvas,
        Offset(centerX - painter.width / 2, size.height - marginBottom + 4),
      );
    }

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = netColor;
    final path = Path();
    for (var i = 0; i < stats.length; i++) {
      final centerX = marginLeft + groupWidth * (i + 0.5);
      final y = yFor(stats[i].netMinor / 100.0);
      if (i == 0) {
        path.moveTo(centerX, y);
      } else {
        path.lineTo(centerX, y);
      }
    }
    canvas.drawPath(path, linePaint);

    final nodePaint = Paint()..color = netColor;
    for (var i = 0; i < stats.length; i++) {
      final centerX = marginLeft + groupWidth * (i + 0.5);
      final y = yFor(stats[i].netMinor / 100.0);
      canvas.drawCircle(Offset(centerX, y), 3, nodePaint);
    }
  }

  String _compactYuan(double yuan) {
    if (yuan.abs() >= 10000) {
      return '${(yuan / 10000).toStringAsFixed(1)}万';
    }
    if (yuan.abs() >= 100) return yuan.toStringAsFixed(0);
    return yuan.toStringAsFixed(0);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.stats != stats ||
      oldDelegate.hidden != hidden ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.labelStyle != labelStyle;
}

// ───────────────────────── 资产负债 ─────────────────────────

class _AssetsView extends StatelessWidget {
  const _AssetsView({required this.summary});

  final AssetSummary summary;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final assets = summary.totalAssetsMinor;
    final liabilities = summary.totalLiabilitiesMinor;
    final net = summary.netWorthMinor;
    final positiveNet = net > 0 ? net : 0;
    final segments = <_AssetSegment>[
      if (assets > 0)
        _AssetSegment(color: FmColors.success, value: assets.toDouble()),
      if (liabilities > 0)
        _AssetSegment(
          color: palette.textSecondary,
          value: liabilities.toDouble(),
        ),
      if (positiveNet > 0)
        _AssetSegment(color: palette.primary, value: positiveNet.toDouble()),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(
            FmSpace.s16,
            FmSpace.s12,
            FmSpace.s16,
            0,
          ),
          padding: const EdgeInsets.all(FmSpace.s16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: FmRadius.card,
            border: Border.all(color: palette.divider, width: FmBorder.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 24,
                  child: segments.isEmpty
                      ? Container(color: palette.surfaceAlt)
                      : Row(
                          children: [
                            for (final segment in segments)
                              Expanded(
                                flex: math.max(1, segment.value.round()),
                                child: Container(color: segment.color),
                              ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: FmSpace.s12),
              Wrap(
                spacing: FmSpace.s16,
                runSpacing: FmSpace.s8,
                children: [
                  const _AssetLegend(color: FmColors.success, label: '资产'),
                  _AssetLegend(
                    color: palette.textSecondary,
                    label: '负债',
                  ),
                  _AssetLegend(color: palette.primary, label: '净值'),
                ],
              ),
              if (net < 0) ...[
                const SizedBox(height: FmSpace.s8),
                Text(
                  '净值 = 资产 - 负债，当前负债高于资产。',
                  style: FmText.caption.copyWith(color: FmColors.warning),
                ),
              ],
              const SizedBox(height: FmSpace.s12),
              _AssetRow(label: '总资产', minor: assets),
              _AssetRow(label: '总负债', minor: liabilities),
              _AssetRow(
                label: '净值',
                minor: net,
                strong: true,
                tone: net >= 0 ? FmAmountTone.income : FmAmountTone.loss,
              ),
              const SizedBox(height: FmSpace.s8),
              Text(
                '净值 = 资产 - 负债',
                style: FmText.caption.copyWith(color: palette.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AssetSegment {
  const _AssetSegment({required this.color, required this.value});

  final Color color;
  final double value;
}

class _AssetLegend extends StatelessWidget {
  const _AssetLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: FmSpace.s4),
        Text(label, style: FmText.caption.copyWith(color: palette.textSecondary)),
      ],
    );
  }
}

class _AssetRow extends StatelessWidget {
  const _AssetRow({
    required this.label,
    required this.minor,
    this.strong = false,
    this.tone = FmAmountTone.neutral,
  });

  final String label;
  final int minor;
  final bool strong;
  final FmAmountTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FmSpace.s4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: FmText.body.copyWith(color: palette.textPrimary),
            ),
          ),
          FmAmountText(
            valueMinor: minor,
            style: strong
                ? FmText.body.copyWith(fontWeight: FontWeight.w600)
                : FmText.body,
            tone: tone,
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── 通用小件 ─────────────────────────

/// 24×24 眼睛点击热区（保持可点但视觉尺寸不变）。
Widget paddedTapTarget(Widget child) => Padding(
      padding: const EdgeInsets.all(FmSpace.s4),
      child: SizedBox(width: 24, height: 24, child: Center(child: child)),
    );

/// 年月滚轮选择器，返回下标。
Future<int?> showFmMonthPicker(
  BuildContext context,
  List<MonthRange> months,
  MonthRange current,
) {
  return showCupertinoModalPopup<int>(
    context: context,
    builder: (context) {
      var index = months.indexWhere((m) => m.sameAs(current));
      if (index < 0) index = 0;
      return Container(
        height: 260,
        decoration: const BoxDecoration(
          color: FmColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(FmRadius.xl),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              SizedBox(
                height: 44,
                child: Row(
                  children: [
                    CupertinoButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        '取消',
                        style: FmText.bodyL.copyWith(
                          color: FmColors.textSecondary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    CupertinoButton(
                      onPressed: () => Navigator.of(context).pop(index),
                      child: Text(
                        '完成',
                        style: FmText.bodyL.copyWith(color: FmColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 40,
                  scrollController:
                      FixedExtentScrollController(initialItem: index),
                  onSelectedItemChanged: (value) => index = value,
                  children: [
                    for (final month in months)
                      Center(
                        child: Text(
                          month.fullLabel,
                          style: FmText.bodyL.copyWith(
                            color: FmColors.textPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
