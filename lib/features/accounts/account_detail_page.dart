import 'dart:math' show max, min;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../../router/fm_router.dart';
import '../../shared/widgets/fm_amount_text.dart';
import '../../shared/widgets/fm_async_builder.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_empty_state.dart';
import '../../shared/widgets/fm_grouped_list.dart';
import '../../shared/widgets/fm_nav_bar.dart';
import '../../shared/widgets/fm_section_header.dart';
import '../../shared/widgets/fm_transaction_row.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import '../transactions/transaction_detail_sheet.dart';
import 'account_widgets.dart';

/// M2 账户详情。
class AccountDetailPage extends ConsumerWidget {
  const AccountDetailPage({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = FmTheme.paletteOf(context);
    final account = ref.watch(accountProvider(accountId));
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const FmNavBar(title: '账户详情'),
      body: FmAsyncBuilder<Account?>(
        value: account,
        onRetry: () => ref.invalidate(accountProvider(accountId)),
        builder: (data) {
          if (data == null) {
            return const FmEmptyState(title: '账户不存在或已解绑');
          }
          final filter = TxnFilter(accountId: accountId, limit: 3);
          final txns = ref.watch(transactionsProvider(filter)).value ?? const [];
          final categoryMap =
              ref.watch(categoryMapProvider).value ?? const <String, Category>{};
          return ListView(
            padding: const EdgeInsets.only(
              top: FmSpace.s8,
              bottom: FmSpace.s24,
            ),
            children: [
              _AccountHeader(account: data),
              const SizedBox(height: FmSpace.s16),
              const FmSectionHeader(title: '账户'),
              FmGroupedSection(
                margin: const EdgeInsets.fromLTRB(
                  FmSpace.s16,
                  FmSpace.s8,
                  FmSpace.s16,
                  0,
                ),
                rows: [
                  FmRowConfig(
                    title: '开户机构',
                    type: FmRowType.value,
                    trailingText: data.institution ?? '—',
                  ),
                  FmRowConfig(
                    title: '账户类型',
                    type: FmRowType.value,
                    trailingText: fmAccountTypeLabel(data.type),
                  ),
                  FmRowConfig(
                    title: data.type == kAccountTypeCredit ? '可用额度' : '可用金额',
                    type: FmRowType.value,
                    trailingText: _availableLabel(data),
                  ),
                  FmRowConfig(
                    title: data.type == kAccountTypeCredit ? '账单日 / 还款日' : '币种 / 卡号',
                    type: FmRowType.value,
                    trailingText: data.type == kAccountTypeCredit
                        ? '${_dayLabel(data.billDay)} / ${_dayLabel(data.repayDay)}'
                        : '${data.currency} / ${fmCardTail(data).isEmpty ? '—' : '****${fmCardTail(data)}'}',
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: FmSpace.s16),
              FmSectionHeader(
                title: '交易明细',
                onMore: () => FmRoutes.pushTransactions(
                  context,
                  accountId: accountId,
                ),
              ),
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
                  border: Border.all(
                    color: palette.divider,
                    width: FmBorder.hairline,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: txns.isEmpty
                    ? const FmEmptyState(
                        title: '暂无交易明细',
                        compact: true,
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < txns.length; i++)
                            FmTransactionRow(
                              txn: txns[i],
                              category: categoryMap[txns[i].categoryId],
                              showDivider: i != txns.length - 1,
                              onTap: () => openTransactionDetail(
                                context,
                                txns[i].id,
                                accountMasked: data.numberMasked,
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _DetailBottomBar(
        accountId: accountId,
        onEdit: () => FmRoutes.pushAccountEdit(
          context,
          accountId: accountId,
        ),
      ),
    );
  }

  String _availableLabel(Account account) {
    final limit = account.creditLimitMinor;
    if (account.type != kAccountTypeCredit) {
      return formatAccountAmount(account.balanceMinor);
    }
    final available = account.availableMinor;
    if (available != null) return formatAccountAmount(available);
    if (limit != null) {
      final used = account.balanceMinor.abs();
      return formatAccountAmount(min(limit, max(0, limit - used)));
    }
    return '—';
  }

  String _dayLabel(int? day) => day == null ? '—' : '每月 $day 日';
}


class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final isCredit = account.type == kAccountTypeCredit;
    final limit = account.creditLimitMinor ?? 0;
    final used = isCredit
        ? (account.availableMinor != null
            ? min(limit, max(0, limit - account.availableMinor!))
            : account.balanceMinor.abs())
        : 0;
    final mainAmount = isCredit
        ? (account.availableMinor ?? max(0, limit - used))
        : account.balanceMinor;

    return Container(
      height: 120,
      margin: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
      padding: const EdgeInsets.all(FmSpace.s16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [fmAccountColor(account.colorIndex).withValues(alpha: 0.9), fmAccountColor(account.colorIndex)],
        ),
        borderRadius: FmRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  account.name.isEmpty ? '未指定账户' : account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FmText.title.copyWith(color: palette.surface),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: FmAmountVisibility.toggle,
                child: ValueListenableBuilder<bool>(
                  valueListenable: FmAmountVisibility.hidden,
                  builder: (context, hidden, _) => Icon(
                    hidden ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                    size: 20,
                    color: palette.surface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FmSpace.s2),
          Text(
            fmAccountNumber(account),
            style: FmText.caption.copyWith(
              color: palette.surface.withValues(alpha: 0.85),
            ),
          ),
          const Spacer(),
          Text(
            isCredit ? '可用额度' : '账户余额',
            style: FmText.caption.copyWith(
              color: palette.surface.withValues(alpha: 0.75),
            ),
          ),
          FmAmountText(
            valueMinor: mainAmount,
            style: FmText.h2.copyWith(color: palette.surface),
            tone: FmAmountTone.neutral,
          ),
          const SizedBox(height: FmSpace.s2),
          Text(
            isCredit
                ? '${fmAccountTypeLabel(account.type)} · 已用 ${formatAccountAmount(used)}'
                : '${fmAccountTypeLabel(account.type)} · ${account.institution ?? '本地账户'} · ${account.currency}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FmText.nano.copyWith(
              color: palette.surface.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailBottomBar extends StatelessWidget {
  const _DetailBottomBar({required this.accountId, required this.onEdit});

  final String accountId;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          top: BorderSide(color: palette.divider, width: FmBorder.hairline),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            FmSpace.s16,
            FmSpace.s8,
            FmSpace.s16,
            FmSpace.s8,
          ),
          child: Row(
            children: [
              Expanded(
                child: FmButton(
                  label: '编辑账户',
                  variant: FmButtonVariant.secondary,
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: FmSpace.s12),
              Expanded(
                child: FmButton(
                  label: '交易明细',
                  onPressed: () => FmRoutes.pushTransactions(
                    context,
                    accountId: accountId,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
