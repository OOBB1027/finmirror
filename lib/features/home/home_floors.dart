import 'package:flutter/cupertino.dart';

import '../../shared/widgets/fm_amount_text.dart';
import '../../shared/widgets/fm_section_header.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// 首页服务宫格（4×2）。
class HomeServiceGrid extends StatelessWidget {
  const HomeServiceGrid({super.key, required this.items});

  final List<HomeServiceItem> items;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, 0, FmSpace.s16, 0),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: GridView.count(
        padding: const EdgeInsets.symmetric(vertical: FmSpace.s8),
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 0.92,
        children: [
          for (final item in items)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: item.onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.icon, size: 26, color: palette.primary),
                  const SizedBox(height: FmSpace.s4),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FmText.caption.copyWith(color: palette.textPrimary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HomeServiceItem {
  const HomeServiceItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// 本月收支楼层。
class HomeMonthFloor extends StatelessWidget {
  const HomeMonthFloor({
    super.key,
    required this.monthLabel,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.onTap,
  });

  final String monthLabel;
  final int incomeMinor;
  final int expenseMinor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final net = incomeMinor - expenseMinor;
    return Container(
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, 0, FmSpace.s16, 0),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Column(
        children: [
          FmSectionHeader(
            title: '$monthLabel收支',
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              0,
              FmSpace.s16,
              0,
            ),
            onMore: onTap,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              FmSpace.s4,
              FmSpace.s16,
              FmSpace.s16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MonthMetric(
                    label: '收入',
                    amountMinor: incomeMinor,
                    tone: FmAmountTone.income,
                  ),
                ),
                Expanded(
                  child: _MonthMetric(
                    label: '支出',
                    amountMinor: expenseMinor,
                    tone: FmAmountTone.neutral,
                  ),
                ),
                Expanded(
                  child: _MonthMetric(
                    label: '结余',
                    amountMinor: net,
                    tone: net >= 0
                        ? FmAmountTone.neutral
                        : FmAmountTone.loss,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthMetric extends StatelessWidget {
  const _MonthMetric({
    required this.label,
    required this.amountMinor,
    required this.tone,
  });

  final String label;
  final int amountMinor;
  final FmAmountTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: FmText.caption.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: FmSpace.s2),
        FmAmountText(
          valueMinor: amountMinor,
          style: FmText.bodyS,
          tone: tone,
        ),
      ],
    );
  }
}

/// 多卡资产楼层：总资产 / 总负债 / 净值。
class HomeMetricFloor extends StatelessWidget {
  const HomeMetricFloor({
    super.key,
    required this.assetsMinor,
    required this.liabilitiesMinor,
    required this.netMinor,
    required this.onTap,
  });

  final int assetsMinor;
  final int liabilitiesMinor;
  final int netMinor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, 0, FmSpace.s16, 0),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Column(
        children: [
          FmSectionHeader(
            title: '多卡资产',
            padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
            onMore: onTap,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              FmSpace.s4,
              FmSpace.s16,
              FmSpace.s16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MetricColumn(
                    label: '总资产',
                    valueMinor: assetsMinor,
                  ),
                ),
                Expanded(
                  child: _MetricColumn(
                    label: '总负债',
                    valueMinor: liabilitiesMinor,
                    tone: FmAmountTone.expense,
                  ),
                ),
                Expanded(
                  child: _MetricColumn(
                    label: '净值',
                    valueMinor: netMinor,
                    tone: netMinor >= 0
                        ? FmAmountTone.income
                        : FmAmountTone.loss,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.valueMinor,
    this.tone = FmAmountTone.neutral,
  });

  final String label;
  final int valueMinor;
  final FmAmountTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: FmText.caption.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: FmSpace.s2),
        FmAmountText(valueMinor: valueMinor, style: FmText.amount, tone: tone),
      ],
    );
  }
}

/// 理财楼层。
class HomeWealthFloor extends StatelessWidget {
  const HomeWealthFloor({
    super.key,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.onTap,
  });

  final int incomeMinor;
  final int expenseMinor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, 0, FmSpace.s16, 0),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Column(
        children: [
          FmSectionHeader(
            title: '本月理财',
            padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
            onMore: onTap,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              FmSpace.s4,
              FmSpace.s16,
              FmSpace.s16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MonthMetric(
                    label: '理财收入',
                    amountMinor: incomeMinor,
                    tone: FmAmountTone.income,
                  ),
                ),
                Expanded(
                  child: _MonthMetric(
                    label: '理财支出',
                    amountMinor: expenseMinor,
                    tone: FmAmountTone.neutral,
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                  child: Row(
                    children: [
                      Text(
                        '查看明细',
                        style: FmText.caption.copyWith(color: palette.primary),
                      ),
                      Icon(
                        CupertinoIcons.chevron_right,
                        size: 12,
                        color: palette.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 离线声明 + 数据来源文本楼层。
class HomeTextFloor extends StatelessWidget {
  const HomeTextFloor({
    super.key,
    required this.lastImportLabel,
    required this.onOpenImport,
  });

  final String lastImportLabel;
  final VoidCallback onOpenImport;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, 0, FmSpace.s16, 0),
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
            children: [
              Icon(
                CupertinoIcons.lock_shield,
                size: 16,
                color: palette.textSecondary,
              ),
              const SizedBox(width: FmSpace.s4),
              Text(
                '数据仅保存在本机',
                style: FmText.bodyS.copyWith(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: FmSpace.s8),
          Text(
            '本应用完全离线运行，不联网、不上传，全部数据保存在本设备的本地数据库中。',
            style: FmText.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s4),
          Text(
            '数据来源：手动导入的账单文件（$lastImportLabel）',
            style: FmText.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onOpenImport,
            child: Row(
              children: [
                Text(
                  '前往导入中心',
                  style: FmText.caption.copyWith(color: palette.primary),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 12,
                  color: palette.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 附近网点（离线降级）。
class HomeNearbyFloor extends StatelessWidget {
  const HomeNearbyFloor({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, 0, FmSpace.s16, 0),
      padding: const EdgeInsets.all(FmSpace.s16),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.location_slash,
            size: 18,
            color: palette.textTertiary,
          ),
          const SizedBox(width: FmSpace.s8),
          Expanded(
            child: Text(
              '附近网点：离线模式不可用，请在联网客户端查看',
              style: FmText.caption.copyWith(color: palette.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}

/// 首屏无数据引导。
class HomeFirstRun extends StatelessWidget {
  const HomeFirstRun({
    super.key,
    required this.onImport,
    required this.onAccounts,
  });

  final VoidCallback onImport;
  final VoidCallback onAccounts;

  @override
    Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, FmSpace.s16, FmSpace.s16, 0),
      padding: const EdgeInsets.all(FmSpace.s24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: palette.surfaceAlt,
              borderRadius: BorderRadius.circular(FmRadius.l),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.tray_arrow_down,
                  size: 30,
                  color: palette.textTertiary,
                ),
                const SizedBox(height: FmSpace.s8),
                Text(
                  'P32',
                  style: FmText.caption.copyWith(color: palette.textTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(height: FmSpace.s24),
          Text(
            '还没有账户与流水',
            style: FmText.bodyL.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: FmSpace.s8),
          Text(
            '导入一份账单文件，即可自动建立账户、更新余额并归集流水。',
            textAlign: TextAlign.center,
            style: FmText.bodyS.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s24),
          Row(
            children: [
              Expanded(
                child: HomeCtaButton(
                  label: '选择文件导入',
                  filled: true,
                  onTap: onImport,
                ),
              ),
              const SizedBox(width: FmSpace.s12),
              Expanded(
                child: HomeCtaButton(
                  label: '账户与卡片',
                  onTap: onAccounts,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 兼容两种形态的首页按钮（避免引入额外的按钮依赖）。
class HomeCtaButton extends StatelessWidget {
  const HomeCtaButton({
    super.key,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? palette.primary : palette.surface,
          borderRadius: BorderRadius.circular(FmRadius.m),
          border: filled
              ? null
              : Border.all(color: palette.primary, width: FmBorder.hairline),
        ),
        child: Text(
          label,
          style: FmText.button.copyWith(
            color: filled ? palette.surface : palette.primary,
          ),
        ),
      ),
    );
  }
}

/// 楼层淡入 + 上移（一次性，避免无限动画影响测试）。
class HomeFadeIn extends StatelessWidget {
  const HomeFadeIn({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 180 + index * 40),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
