import 'dart:math' show max, min;

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../router/fm_router.dart';
import '../../shared/widgets/fm_amount_text.dart';
import '../../shared/widgets/fm_async_builder.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_placeholder.dart';
import '../../shared/widgets/fm_toast.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import '../accounts/account_widgets.dart';

/// 信用卡 Tab 落地卡（无 H5，纯本地数据）。
class CreditCardPage extends ConsumerWidget {
  const CreditCardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = FmTheme.paletteOf(context);
    final accounts = ref.watch(accountsProvider);
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        bottom: false,
        child: FmAsyncBuilder<List<Account>>(
          value: accounts,
          onRetry: () => ref.invalidate(accountsProvider),
          builder: (list) {
            final cards = list.where((a) => a.type == kAccountTypeCredit).toList();
            return ListView(
              padding: const EdgeInsets.only(bottom: FmSpace.s24),
              children: [
                _Header(
                  onManage: () => FmRoutes.push(context, FmRoutes.accounts),
                ),
                if (cards.isEmpty)
                  _NotBound(onAdd: () => FmRoutes.pushAccountEdit(context))
                else
                  for (final card in cards)
                    _CreditCardBlock(
                      card: card,
                      onDetail: () =>
                          FmRoutes.pushAccountDetail(context, card.id),
                      onTransactions: () => FmRoutes.pushTransactions(
                        context,
                        accountId: card.id,
                      ),
                      onPlaceholder: (label) =>
                          FmToast.show(context, '存储空间不够，请释放手机空间'),
                    ),
                const SizedBox(height: FmSpace.s8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: FmSpace.s16),
                  child: FmPlaceholder(
                    slot: 'P23',
                    label: '优惠活动占位',
                    height: 88,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onManage});

  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return SizedBox(
      height: FmGrid.navBarHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '信用卡',
                style: FmText.h1.copyWith(color: palette.textPrimary),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onManage,
              child: Row(
                children: [
                  Text(
                    '我的银行卡',
                    style: FmText.bodyS.copyWith(color: palette.textSecondary),
                  ),
                  Icon(
                    CupertinoIcons.chevron_right,
                    size: 14,
                    color: palette.textTertiary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotBound extends StatelessWidget {
  const _NotBound({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, FmSpace.s8, FmSpace.s16, 0),
      padding: const EdgeInsets.all(FmSpace.s24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Column(
        children: [
          const FmPlaceholder(
            slot: 'P12',
            label: '信用卡占位',
            width: 160,
            height: 100,
          ),
          const SizedBox(height: FmSpace.s16),
          Text(
            '还未添加银行卡',
            style: FmText.h3.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: FmSpace.s8),
          Text(
            '添加一张银行卡即可使用该服务，您可添加平安银行或其他银行的银行卡。',
            textAlign: TextAlign.center,
            style: FmText.bodyS.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s16),
          FmButton(label: '立即绑卡', onPressed: onAdd),
        ],
      ),
    );
  }
}

class _CreditCardBlock extends StatelessWidget {
  const _CreditCardBlock({
    required this.card,
    required this.onDetail,
    required this.onTransactions,
    required this.onPlaceholder,
  });

  final Account card;
  final VoidCallback onDetail;
  final VoidCallback onTransactions;
  final ValueChanged<String> onPlaceholder;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final width = MediaQuery.of(context).size.width - FmSpace.s32;
    final limit = card.creditLimitMinor ?? 0;
    final used = card.availableMinor != null
        ? min(limit, max(0, limit - card.availableMinor!))
        : card.balanceMinor.abs();
    final available = card.availableMinor ?? max(0, limit - used);
    final isPastRepay = _isPastRepayDay(card.repayDay);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              FmSpace.s8,
              FmSpace.s16,
              0,
            ),
            children: [
              _CardTab(colorIndex: card.colorIndex, label: card.name),
              const SizedBox(width: FmSpace.s8),
              _CardTab(
                colorIndex: card.colorIndex + 2,
                label: '更多卡片',
                faded: true,
              ),
            ],
          ),
        ),
        Container(
          width: width,
          height: width * 0.56,
          margin: const EdgeInsets.fromLTRB(
            FmSpace.s16,
            FmSpace.s8,
            FmSpace.s16,
            0,
          ),
          padding: const EdgeInsets.all(FmSpace.s16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                fmAccountColor(card.colorIndex).withValues(alpha: 0.92),
                fmAccountColor(card.colorIndex),
              ],
            ),
            borderRadius: BorderRadius.circular(FmRadius.l),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: palette.surface.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'P26',
                      style: FmText.nano.copyWith(color: palette.surface),
                    ),
                  ),
                  const Spacer(),
                  if (isPastRepay)
                    Text(
                      '已过还款日',
                      style: FmText.caption.copyWith(color: palette.surface),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                fmAccountNumber(card),
                style: FmText.bodyS.copyWith(
                  color: palette.surface.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: FmSpace.s4),
              Text(
                '可用额度',
                style: FmText.caption.copyWith(
                  color: palette.surface.withValues(alpha: 0.75),
                ),
              ),
              FmAmountText(
                valueMinor: available,
                style: FmText.h3.copyWith(color: palette.surface),
                tone: FmAmountTone.neutral,
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '已用 ${formatAccountAmount(used)}',
                      style: FmText.caption.copyWith(
                        color: palette.surface.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  Text(
                    '账单日 ${_dayText(card.billDay)} · 还款日 ${_dayText(card.repayDay)}',
                    style: FmText.caption.copyWith(
                      color: palette.surface.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            FmSpace.s16,
            FmSpace.s12,
            FmSpace.s16,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: FmButton(
                  label: '账户详情',
                  variant: FmButtonVariant.secondary,
                  onPressed: onDetail,
                ),
              ),
              const SizedBox(width: FmSpace.s8),
              Expanded(
                child: FmButton(
                  label: '交易明细',
                  variant: FmButtonVariant.secondary,
                  onPressed: onTransactions,
                ),
              ),
              const SizedBox(width: FmSpace.s8),
              Expanded(
                child: FmButton(
                  label: isPastRepay ? '还款' : '查看账单',
                  variant: FmButtonVariant.secondary,
                  onPressed: () =>
                      onPlaceholder(isPastRepay ? '还款' : '查看账单'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool _isPastRepayDay(int? repayDay) {
    if (repayDay == null) return false;
    final now = DateTime.now();
    return now.day > repayDay;
  }

  String _dayText(int? day) => day == null ? '—' : '$day 日';
}

class _CardTab extends StatelessWidget {
  const _CardTab({
    required this.colorIndex,
    required this.label,
    this.faded = false,
  });

  final int colorIndex;
  final String label;
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: FmSpace.s12),
      height: 28,
      decoration: BoxDecoration(
        color: faded ? palette.surface : fmAccountColor(colorIndex),
        borderRadius: BorderRadius.circular(FmRadius.pill),
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: FmText.caption.copyWith(
          color: faded ? palette.textSecondary : palette.surface,
        ),
      ),
    );
  }
}
