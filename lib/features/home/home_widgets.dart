import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../data/db/app_database.dart';
import '../../shared/widgets/fm_amount_text.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// C-02 首页导航：透明 → 实底（alpha = clamp(y/120)）。
class FmHomeNavHeader extends StatelessWidget {
  const FmHomeNavHeader({
    super.key,
    required this.scrollOffset,
    required this.onSearch,
    required this.onPlaceholder,
  });

  final double scrollOffset;
  final VoidCallback onSearch;
  final ValueChanged<String> onPlaceholder;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final safeTop = MediaQuery.of(context).padding.top;
    final alpha = (scrollOffset / 120).clamp(0.0, 1.0);
    final titleAlpha = ((scrollOffset - 64) / 56).clamp(0.0, 1.0);

    return Container(
      height: safeTop + FmGrid.navBarHeight,
      padding: EdgeInsets.only(top: safeTop),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: alpha),
        border: Border(
          bottom: BorderSide(
            color: palette.divider.withValues(alpha: alpha),
            width: FmBorder.hairline,
          ),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
            child: Row(
              children: [
                Icon(CupertinoIcons.location, size: 18, color: palette.textPrimary),
                const SizedBox(width: FmSpace.s4),
                Text(
                  '深圳',
                  style: FmText.bodyS.copyWith(color: palette.textPrimary),
                ),
                const SizedBox(width: FmSpace.s8),
                Expanded(
                  child: Opacity(
                    opacity: (1 - titleAlpha).clamp(0.0, 1.0),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onSearch,
                      child: Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(
                          horizontal: FmSpace.s12,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surfaceAlt,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.search,
                              size: 16,
                              color: palette.textSecondary,
                            ),
                            const SizedBox(width: FmSpace.s4),
                            Text(
                              '请输入关键字搜索',
                              style: FmText.bodyS.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: FmSpace.s8),
                _HeaderIcon(
                  icon: CupertinoIcons.bell,
                  onTap: () => onPlaceholder('消息'),
                ),
                const SizedBox(width: FmSpace.s12),
                _HeaderIcon(
                  icon: CupertinoIcons.chat_bubble,
                  onTap: () => onPlaceholder('客服'),
                ),
                const SizedBox(width: FmSpace.s12),
                _HeaderIcon(
                  icon: CupertinoIcons.qrcode_viewfinder,
                  onTap: () => onPlaceholder('扫一扫'),
                ),
              ],
            ),
          ),
          Opacity(
            opacity: titleAlpha,
            child: IgnorePointer(
              child: Text(
                '首页',
                style: FmText.title.copyWith(color: palette.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 24,
        height: 44,
        child: Icon(icon, size: 22, color: palette.textPrimary),
      ),
    );
  }
}

/// 资产明细行（首页展开态）。
class AssetsDetailRow {
  const AssetsDetailRow({
    required this.title,
    required this.amountMinor,
    this.profitMinor,
    this.dateMs,
  });

  final String title;
  final int amountMinor;
  final int? profitMinor;
  final int? dateMs;
}

/// C-18 资产总览卡：折叠 / 展开。
class FmAssetsCard extends StatefulWidget {
  const FmAssetsCard({
    super.key,
    required this.totalMinor,
    required this.profitMinor,
    required this.detailRows,
    this.onOpenAssets,
    this.onEyeToggle,
  });

  final int totalMinor;
  final int profitMinor;
  final List<AssetsDetailRow> detailRows;
  final VoidCallback? onOpenAssets;
  final VoidCallback? onEyeToggle;

  @override
  State<FmAssetsCard> createState() => _FmAssetsCardState();
}

class _FmAssetsCardState extends State<FmAssetsCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, FmSpace.s8, FmSpace.s16, 0),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              FmSpace.s12,
              FmSpace.s16,
              FmSpace.s12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '我的资产(元)',
                        style: FmText.bodyS.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: FmColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: FmSpace.s4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: widget.onOpenAssets,
                        child: FmAmountText(
                          valueMinor: widget.totalMinor,
                          style: FmText.h1,
                          tone: FmAmountTone.neutral,
                        ),
                      ),
                    ),
                    const SizedBox(width: FmSpace.s8),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        FmAmountVisibility.toggle();
                        widget.onEyeToggle?.call();
                      },
                      child: ValueListenableBuilder<bool>(
                        valueListenable: FmAmountVisibility.hidden,
                        builder:
                            (BuildContext context, bool hidden, Widget? child) {
                          return Icon(
                            hidden
                                ? CupertinoIcons.eye_slash
                                : CupertinoIcons.eye,
                            size: 22,
                            color: palette.textSecondary,
                          );
                        },
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: SizedBox(
                        width: 44,
                        height: 32,
                        child: AnimatedRotation(
                          turns: _expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                          child: Icon(
                            CupertinoIcons.chevron_down,
                            size: 20,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: FmSpace.s2),
                Row(
                  children: [
                    Text(
                      '昨日收益',
                      style: FmText.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(width: FmSpace.s4),
                    FmAmountText(
                      valueMinor: widget.profitMinor,
                      style: FmText.caption,
                      sign: FmAmountSign.positive,
                      tone: widget.profitMinor >= 0
                          ? FmAmountTone.income
                          : FmAmountTone.loss,
                    ),
                  ],
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: _DetailSection(
              rows: widget.detailRows,
              onCollapse: () => setState(() => _expanded = false),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
            sizeCurve: Curves.easeOutCubic,
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.rows, required this.onCollapse});

  final List<AssetsDetailRow> rows;
  final VoidCallback onCollapse;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: FmBorder.hairline, thickness: FmBorder.hairline),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            FmSpace.s16,
            FmSpace.s8,
            FmSpace.s16,
            FmSpace.s4,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '资产细分类',
                  style: FmText.bodyS.copyWith(color: palette.textSecondary),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onCollapse,
                child: Row(
                  children: [
                    Text(
                      '收起明细',
                      style: FmText.caption.copyWith(color: palette.primary),
                    ),
                    Icon(
                      CupertinoIcons.chevron_up,
                      size: 12,
                      color: palette.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.all(FmSpace.s16),
            child: Text(
              '暂无历史资产信息',
              textAlign: TextAlign.center,
              style: FmText.bodyS.copyWith(color: palette.textTertiary),
            ),
          )
        else
          for (var i = 0; i < rows.length; i++)
            _DetailRow(row: rows[i], showDivider: i != rows.length - 1),
        const SizedBox(height: FmSpace.s8),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.row, required this.showDivider});

  final AssetsDetailRow row;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
      decoration: showDivider
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: palette.divider,
                  width: FmBorder.hairline,
                ),
              ),
            )
          : null,
      child: Row(
        children: [
          Expanded(
            flex: 12,
            child: Text(
              row.title,
              style: FmText.bodyS.copyWith(color: palette.textPrimary),
            ),
          ),
          Expanded(
            flex: 10,
            child: Align(
              alignment: Alignment.centerRight,
              child: FmAmountText(
                valueMinor: row.amountMinor,
                style: FmText.bodyS,
              ),
            ),
          ),
          Expanded(
            flex: 10,
            child: Align(
              alignment: Alignment.centerRight,
              child: row.profitMinor == null
                  ? Text(
                      '--',
                      style: FmText.caption.copyWith(
                        color: palette.textTertiary,
                      ),
                    )
                  : FmAmountText(
                      valueMinor: row.profitMinor!,
                      style: FmText.caption,
                      sign: FmAmountSign.positive,
                      tone: row.profitMinor! >= 0
                          ? FmAmountTone.income
                          : FmAmountTone.loss,
                    ),
            ),
          ),
          Expanded(
            flex: 8,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                row.dateMs == null ? '' : _monthDay(row.dateMs!),
                style: FmText.caption.copyWith(color: palette.textTertiary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _monthDay(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
}

/// C-19 双卡区域：左借记卡 + 右信用卡条目。
class FmDualCardArea extends StatelessWidget {
  const FmDualCardArea({
    super.key,
    required this.debitAccount,
    required this.creditAccount,
    required this.onOpenAccount,
    required this.onAction,
  });

  final Account? debitAccount;
  final Account? creditAccount;
  final ValueChanged<Account> onOpenAccount;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(FmSpace.s16, FmSpace.s8, FmSpace.s16, 0),
      child: SizedBox(
        height: 96,
        child: Row(
          children: [
            Expanded(
              flex: 54,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: debitAccount == null
                    ? () => onAction('账户')
                    : () => onOpenAccount(debitAccount!),
                child: Container(
                  padding: const EdgeInsets.all(FmSpace.s12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [palette.primaryContainer, palette.surface],
                    ),
                    borderRadius: FmRadius.card,
                    border: Border.all(
                      color: palette.divider,
                      width: FmBorder.hairline,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              debitAccount == null ? '借记卡' : '借记卡',
                              style: FmText.body.copyWith(
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            CupertinoIcons.chevron_right,
                            size: 16,
                            color: palette.textTertiary,
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (debitAccount == null)
                        Text(
                          '还未添加银行卡',
                          style: FmText.caption.copyWith(
                            color: palette.textSecondary,
                          ),
                        )
                      else ...[
                        LabeledAmount(
                          label: '余额',
                          amountMinor: debitAccount!.balanceMinor,
                        ),
                        const SizedBox(height: FmSpace.s2),
                        Text(
                          _cardLabel(debitAccount!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FmText.caption.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: FmSpace.s8),
            Expanded(
              flex: 46,
              child: Container(
                padding: const EdgeInsets.all(FmSpace.s8),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: FmRadius.card,
                  border: Border.all(
                    color: palette.divider,
                    width: FmBorder.hairline,
                  ),
                ),
                child: _CreditCardPanel(
                  account: creditAccount,
                  onAction: onAction,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _cardLabel(Account a) {
    final tail = a.numberMasked == null
        ? ''
        : '(${a.numberMasked!.length <= 4 ? a.numberMasked : a.numberMasked!.substring(a.numberMasked!.length - 4)})';
    return '储蓄卡$tail';
  }
}

/// 「余额 ¥12,345.67」行内组合。
class LabeledAmount extends StatelessWidget {
  const LabeledAmount({
    super.key,
    required this.label,
    required this.amountMinor,
    this.color,
  });

  final String label;
  final int amountMinor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          label,
          style: FmText.caption.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(width: FmSpace.s4),
        Flexible(
          child: FmAmountText(
            valueMinor: amountMinor,
            style: FmText.amount,
            tone: FmAmountTone.neutral,
          ),
        ),
      ],
    );
  }
}

/// 右栏信用卡三态（layout-accounts.md §2.2–§2.4）：
/// normal 正常 / notPay 已过还款日 / notBind 未绑定（BUG-04）。
class _CreditCardPanel extends StatelessWidget {
  const _CreditCardPanel({required this.account, required this.onAction});

  final Account? account;
  final ValueChanged<String> onAction;

  /// 已用额度（本期账单估算）= 额度 - 可用额度，缺失时取 |余额|。
  static int _usedMinor(Account a) {
    final limit = a.creditLimitMinor;
    final available = a.availableMinor;
    if (limit != null && available != null) {
      return (limit - available).clamp(0, limit);
    }
    return a.balanceMinor.abs();
  }

  /// 仅按日期判断是否已过还款日；是否欠款由 used 另行判断，避免把
  /// 已还清的卡误判为逾期。
  static bool _pastRepayDay(Account a) {
    final repayDay = a.repayDay;
    if (repayDay == null) return false;
    return DateTime.now().day > repayDay;
  }

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final a = account;
    if (a == null) {
      // notBind
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '还未添加银行卡',
            style: FmText.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s4),
          Text(
            '添加一张银行卡即可使用该服务',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FmText.nano.copyWith(color: palette.textTertiary),
          ),
          const SizedBox(height: FmSpace.s4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onAction('绑卡'),
            child: Text(
              '立即绑定',
              style: FmText.bodyS.copyWith(color: palette.primary),
            ),
          ),
        ],
      );
    }

    final used = _usedMinor(a);
    final pastDue = _pastRepayDay(a) && used > 0;
    final statusText = used > 0 ? '未还款' : '已还清';
    final available = a.availableMinor ?? a.creditLimitMinor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onAction(pastDue ? '还款' : '查看账单'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  pastDue ? '已过还款日' : '本期账单',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FmText.micro.copyWith(
                    color: pastDue ? FmColors.expense : palette.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onAction('eye'),
                child: Padding(
                  padding: const EdgeInsets.only(left: FmSpace.s4),
                  child: Icon(
                    CupertinoIcons.eye,
                    size: 14,
                    color: palette.textTertiary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FmSpace.s2),
          FmAmountText(
            valueMinor: used,
            style: FmText.caption.copyWith(fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          if (pastDue) ...[
            Row(
              children: [
                Text(
                  '还款',
                  style: FmText.micro.copyWith(color: palette.primary),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 12,
                  color: palette.primary,
                ),
              ],
            ),
          ] else ...[
            Text(
              '账单日 ${a.billDay ?? '--'}  还款日 ${a.repayDay ?? '--'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FmText.nano.copyWith(color: palette.textTertiary),
            ),
            Row(
              children: [
                Text(
                  '可用额度',
                  style: FmText.nano.copyWith(color: palette.textTertiary),
                ),
                const SizedBox(width: FmSpace.s2),
                Flexible(
                  child: FmAmountText(
                    valueMinor: available ?? 0,
                    style: FmText.nano.copyWith(color: palette.textPrimary),
                  ),
                ),
                const SizedBox(width: FmSpace.s2),
                Text(
                  statusText,
                  style: FmText.nano.copyWith(
                    color: used > 0
                        ? FmColors.expense
                        : palette.textTertiary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// C-22 待办卡：未分类笔数。
class FmTodoCard extends StatelessWidget {
  const FmTodoCard({
    super.key,
    required this.pendingCount,
    required this.onTap,
  });

  final int pendingCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 72,
        margin: const EdgeInsets.fromLTRB(FmSpace.s16, FmSpace.s8, FmSpace.s16, 0),
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: FmRadius.card,
          border: Border.all(color: palette.divider, width: FmBorder.hairline),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: 1,
                    strokeWidth: 4,
                    color: palette.primary.withValues(alpha: 0.15),
                  ),
                  Icon(
                    CupertinoIcons.tag,
                    size: 18,
                    color: palette.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(width: FmSpace.s12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '自动分类',
                    style: FmText.body.copyWith(color: palette.textPrimary),
                  ),
                  const SizedBox(height: FmSpace.s2),
                  Text(
                    '$pendingCount 条记录待分类',
                    style: FmText.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              size: 16,
              color: palette.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

/// C-23 文字入口：单行 4 等分。
class FmTextEntrance extends StatelessWidget {
  const FmTextEntrance({super.key, required this.entries});

  final List<FmTextEntryData> entries;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      height: 64,
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, FmSpace.s8, FmSpace.s16, 0),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Row(
        children: [
          for (final e in entries)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: e.onTap,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(e.icon, size: 26, color: palette.primary),
                    const SizedBox(height: FmSpace.s4),
                    Text(
                      e.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FmText.caption.copyWith(color: palette.textPrimary),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class FmTextEntryData {
  const FmTextEntryData({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}
