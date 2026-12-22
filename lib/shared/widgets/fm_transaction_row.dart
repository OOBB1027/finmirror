import 'package:flutter/material.dart';

import '../../core/periods.dart';
import '../../data/db/app_database.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import 'fm_amount_text.dart';
import 'fm_category_icon.dart';

/// C-11 流水行。
class FmTransactionRow extends StatelessWidget {
  const FmTransactionRow({
    super.key,
    required this.txn,
    this.category,
    this.accountMasked,
    this.onTap,
    this.showDivider = true,
  });

  final Txn txn;
  final Category? category;
  final String? accountMasked;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final title = _title();
    final subtitleParts = <String>[
      if (txn.note != null && txn.note!.trim().isNotEmpty) txn.note!.trim(),
      if (accountMasked != null && accountMasked!.isNotEmpty)
        (accountMasked!.length <= 4
            ? accountMasked!
            : accountMasked!.substring(accountMasked!.length - 4)),
      formatListTime(txn.occurredAt),
    ];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16, vertical: FmSpace.s8),
        decoration: BoxDecoration(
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
            FmCategoryIcon(
              iconKey: category?.icon ?? _fallbackIcon(),
              colorIndex: category?.colorIndex ?? 12,
            ),
            const SizedBox(width: FmSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FmText.body.copyWith(color: palette.textPrimary),
                  ),
                  const SizedBox(height: FmSpace.s2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          subtitleParts.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FmText.caption.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                      if (txn.direction == 'refund') ...[
                        const SizedBox(width: FmSpace.s4),
                        const _MiniTag(text: '退款'),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: FmSpace.s8),
            FmAmountText(
              valueMinor: txn.amountMinor,
              style: FmText.amount,
              sign: txn.direction == 'income' || txn.direction == 'refund'
                  ? FmAmountSign.positive
                  : FmAmountSign.never,
              tone: switch (txn.direction) {
                'income' || 'refund' => FmAmountTone.income,
                'expense' => FmAmountTone.expense,
                _ => FmAmountTone.neutral,
              },
            ),
          ],
        ),
      ),
    );
  }

  String _title() {
    for (final candidate in [txn.counterparty, txn.note, txn.type]) {
      if (candidate != null && candidate.trim().isNotEmpty) return candidate.trim();
    }
    if (category != null) return category!.name;
    return txn.direction == 'income' ? '收入' : '支出';
  }

  String _fallbackIcon() => switch (txn.direction) {
        'income' => 'payments',
        'transfer' => 'swap',
        _ => 'more_horiz',
      };
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: FmSpace.s4, vertical: 1),
      decoration: BoxDecoration(
        color: palette.primaryContainer,
        borderRadius: BorderRadius.circular(FmRadius.s),
      ),
      child: Text(
        text,
        style: FmText.nano.copyWith(color: palette.primary),
      ),
    );
  }
}
