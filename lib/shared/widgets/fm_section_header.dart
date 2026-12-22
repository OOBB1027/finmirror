import 'package:flutter/material.dart';

import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import 'fm_amount_text.dart';

/// C-12 FmSectionHeader：分组头 / 楼层头 / 汇总条。
class FmSectionHeader extends StatelessWidget {
  const FmSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onMore,
    this.floor = false,
    this.padding = const EdgeInsets.fromLTRB(
      FmSpace.s16,
      0,
      FmSpace.s16,
      0,
    ),
  });

  final String title;
  final String? trailing;
  final VoidCallback? onMore;

  /// true = 楼层头（44 高、16 pt 标题、右侧「更多」）。
  final bool floor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final style = floor
        ? FmText.h3.copyWith(color: palette.textPrimary)
        : FmText.caption.copyWith(color: palette.textSecondary);
    return Container(
      height: floor ? 44 : 32,
      padding: padding,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: FmText.caption.copyWith(color: palette.textSecondary),
            ),
          if (onMore != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onMore,
              child: Row(
                children: [
                  const SizedBox(width: FmSpace.s8),
                  Text(
                    '更多',
                    style: FmText.bodyS.copyWith(color: palette.textSecondary),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: palette.textTertiary,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 流水吸顶汇总条：左收入 / 右支出。
/// 金额按分传入并由 FmAmountText 渲染，隐私模式/眼睛切换时同步隐藏（BUG-01）。
class FmSummaryBar extends StatelessWidget {
  const FmSummaryBar({
    super.key,
    required this.incomeMinor,
    required this.expenseMinor,
    this.leftLabel = '收入',
    this.rightLabel = '支出',
  });

  /// 收入金额（正数）。
  final int incomeMinor;

  /// 支出金额（正数绝对值）。
  final int expenseMinor;
  final String leftLabel;
  final String rightLabel;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          bottom: BorderSide(color: palette.divider, width: FmBorder.hairline),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  leftLabel,
                  style: FmText.caption.copyWith(color: palette.textSecondary),
                ),
                FmAmountText(
                  valueMinor: incomeMinor,
                  style: FmText.amount.copyWith(color: palette.income),
                  tone: FmAmountTone.income,
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  rightLabel,
                  style: FmText.caption.copyWith(color: palette.textSecondary),
                ),
                FmAmountText(
                  valueMinor: expenseMinor,
                  style: FmText.amount.copyWith(color: palette.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
