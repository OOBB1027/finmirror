import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../router/fm_router.dart';
import '../../shared/widgets/fm_async_builder.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_dialog.dart';
import '../../shared/widgets/fm_empty_state.dart';
import '../../shared/widgets/fm_nav_bar.dart';
import '../../shared/widgets/fm_section_header.dart';
import '../../shared/widgets/fm_toast.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import 'account_widgets.dart';

/// M2 我的银行卡（管理列表）。
class AccountsPage extends ConsumerWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = FmTheme.paletteOf(context);
    final archived = ref.watch(archivedAccountsProvider);
    final settings = ref.watch(settingsProvider).value ?? const <String, String>{};
    final defaultId = settings['account_default_id'];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: const FmNavBar(title: '我的银行卡'),
      body: FmAsyncBuilder<List<Account>>(
        value: archived,
        onRetry: () => ref.invalidate(archivedAccountsProvider),
        builder: (list) {
          final active = list.where((a) => a.isArchived != 1).toList();
          final inactive = list.where((a) => a.isArchived == 1).toList();
          return Column(
            children: [
              const FmTipBar(message: '本应用为离线应用，数据均为本地数据'),
              Expanded(
                child: active.isEmpty
                    ? FmEmptyState(
                        title: '还未添加银行卡',
                        description: '添加一张银行卡即可使用该服务，您可添加平安银行或其他银行的银行卡。',
                        actionLabel: '立即添加',
                        onAction: () => FmRoutes.pushAccountEdit(context),
                        slot: 'P24',
                      )
                    : ListView(
                        padding: const EdgeInsets.only(bottom: FmSpace.s16),
                        children: [
                          const FmSectionHeader(
                            title: '我的银行卡',
                            padding: EdgeInsets.fromLTRB(
                              FmSpace.s16,
                              FmSpace.s8,
                              FmSpace.s16,
                              0,
                            ),
                          ),
                          _AccountsCard(
                            accounts: active,
                            defaultId: defaultId,
                            onOpen: (a) => FmRoutes.pushAccountDetail(
                              context,
                              a.id,
                            ),
                            onMore: (a) => _showActions(
                              context,
                              ref,
                              a,
                              isDefault: a.id == defaultId,
                            ),
                          ),
                          if (inactive.isNotEmpty) ...[
                            const FmSectionHeader(
                              title: '已解绑账户',
                              padding: EdgeInsets.fromLTRB(
                                FmSpace.s16,
                                FmSpace.s24,
                                FmSpace.s16,
                                0,
                              ),
                            ),
                            _AccountsCard(
                              accounts: inactive,
                              defaultId: defaultId,
                              archived: true,
                              onOpen: (a) => FmRoutes.pushAccountDetail(
                                context,
                                a.id,
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    FmSpace.s16,
                    FmSpace.s8,
                    FmSpace.s16,
                    FmSpace.s8,
                  ),
                  child: FmButton(
                    label: '添加银行卡',
                    expanded: true,
                    onPressed: () => FmRoutes.pushAccountEdit(context),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showActions(
    BuildContext context,
    WidgetRef ref,
    Account account, {
    required bool isDefault,
  }) async {
    final index = await showFmActionSheet(
      context,
      title: account.name,
      options: [
        if (!isDefault) '设为默认',
        '解绑账户',
      ],
    );
    if (!context.mounted || index == null) return;
    if (isDefault) {
      // 只有「解绑账户」一项。
      await _unbind(context, ref, account);
      return;
    }
    if (index == 0) {
      await ref
          .read(repositoryProvider)
          .setSetting('account_default_id', account.id);
      ref.invalidate(settingsProvider);
      if (!context.mounted) return;
      FmToast.show(context, '保存成功');
      return;
    }
    await _unbind(context, ref, account);
  }

  Future<void> _unbind(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final ok = await showFmConfirmDialog(
      context,
      title: '解绑账户',
      message: '解绑后该账户不再显示，已导入流水保留，是否继续？',
      confirmText: '解绑',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await ref
        .read(repositoryProvider)
        .setArchived(
          account.id,
          true,
          DateTime.now().millisecondsSinceEpoch,
        );
    invalidateData(ref);
    if (!context.mounted) return;
    FmToast.show(context, '解绑成功');
  }
}

class _AccountsCard extends StatelessWidget {
  const _AccountsCard({
    required this.accounts,
    required this.defaultId,
    required this.onOpen,
    this.onMore,
    this.archived = false,
  });

  final List<Account> accounts;
  final String? defaultId;
  final ValueChanged<Account> onOpen;
  final ValueChanged<Account>? onMore;
  final bool archived;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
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
          for (var i = 0; i < accounts.length; i++)
            FmAccountRow(
              account: accounts[i],
              isDefault: accounts[i].id == defaultId,
              archived: archived,
              showDivider: i != accounts.length - 1,
              onTap: () => onOpen(accounts[i]),
              onMore: onMore == null ? null : () => onMore!(accounts[i]),
            ),
        ],
      ),
    );
  }
}
