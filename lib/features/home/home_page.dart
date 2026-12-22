import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/periods.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../router/fm_router.dart';
import '../../shared/widgets/fm_amount_text.dart';
import '../../shared/widgets/fm_skeleton.dart';
import '../../shared/widgets/fm_toast.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import 'home_floors.dart';
import 'home_widgets.dart';

/// M1 首页·资产总览。
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController _controller = ScrollController();
  double _offset = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final next = _controller.offset.clamp(0.0, 200.0);
      if ((next - _offset).abs() > 0.5) {
        setState(() => _offset = next);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  MonthRange get _month => MonthRange.of(DateTime.now());

  Future<void> _refresh() async {
    invalidateData(ref);
    ref.invalidate(yesterdayProfitProvider);
    ref.invalidate(investmentMonthProvider);
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  void _open(String route) => FmRoutes.push(context, route);

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final accounts = ref.watch(accountsProvider);
    return ColoredBox(
      color: palette.background,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomScrollView(
              controller: _controller,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                CupertinoSliverRefreshControl(onRefresh: _refresh),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top +
                          FmGrid.navBarHeight,
                      bottom: FmSpace.s24,
                    ),
                    child: accounts.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.only(top: FmSpace.s8),
                        child: FmPageSkeleton(),
                      ),
                      error: (error, _) => _ErrorView(
                        onRetry: () => ref.invalidate(accountsProvider),
                      ),
                      data: (list) => _buildContent(list),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: FmHomeNavHeader(
              scrollOffset: _offset,
              onSearch: () => _open(FmRoutes.transactions),
              onPlaceholder: _showUnavailable,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<Account> accounts) {
    if (accounts.isEmpty) {
      return HomeFirstRun(
        onImport: () => _open(FmRoutes.importCenter),
        onAccounts: () => _open(FmRoutes.accounts),
      );
    }

    final summary = ref.watch(assetSummaryProvider).value;
    final monthly = ref.watch(monthlySummaryProvider(_month)).value;
    final profit = ref.watch(yesterdayProfitProvider).value ?? 0;
    final wealth = ref.watch(investmentMonthProvider(_month)).value;
    final pending = ref.watch(uncategorizedCountProvider).value ?? 0;

    final debit = accounts.firstWhere(
      (a) => a.type == 'debit' || a.type == 'internet' || a.type == 'cash',
      orElse: () => accounts.first,
    );
    Account? credit;
    for (final a in accounts) {
      if (a.type == 'credit') {
        credit = a;
        break;
      }
    }

    final floors = <Widget>[
      HomeServiceGrid(
        items: [
          HomeServiceItem(
            icon: CupertinoIcons.tray_arrow_down,
            label: '导入中心',
            onTap: () => _open(FmRoutes.importCenter),
          ),
          HomeServiceItem(
            icon: CupertinoIcons.doc_plaintext,
            label: '交易明细',
            onTap: () => _open(FmRoutes.transactions),
          ),
          HomeServiceItem(
            icon: CupertinoIcons.chart_pie,
            label: '收支统计',
            onTap: () => _open(FmRoutes.statistics),
          ),
          HomeServiceItem(
            icon: CupertinoIcons.creditcard,
            label: '我的资产',
            onTap: () => _open(FmRoutes.accounts),
          ),
          HomeServiceItem(
            icon: CupertinoIcons.arrow_uturn_left,
            label: '信用卡还款',
            onTap: () => _open(FmRoutes.creditCard),
          ),
          HomeServiceItem(
            icon: CupertinoIcons.rectangle_on_rectangle,
            label: '账户总览',
            onTap: () => _open(FmRoutes.accounts),
          ),
          HomeServiceItem(
            icon: CupertinoIcons.gear,
            label: '设置',
            onTap: () => _open(FmRoutes.settings),
          ),
          HomeServiceItem(
            icon: CupertinoIcons.info_circle,
            label: '关于',
            onTap: () => _open(FmRoutes.settings),
          ),
        ],
      ),
      const SizedBox(height: FmSpace.s16),
      HomeMonthFloor(
        monthLabel: _month.label,
        incomeMinor: monthly?.incomeMinor ?? 0,
        expenseMinor: monthly?.expenseMinor ?? 0,
        onTap: () => _open(FmRoutes.statistics),
      ),
      const SizedBox(height: FmSpace.s8),
      HomeMetricFloor(
        assetsMinor: summary?.totalAssetsMinor ?? 0,
        liabilitiesMinor: summary?.totalLiabilitiesMinor ?? 0,
        netMinor: summary?.netWorthMinor ?? 0,
        onTap: () => _open(FmRoutes.accounts),
      ),
      const SizedBox(height: FmSpace.s8),
      HomeTextFloor(
        lastImportLabel: '本地文件',
        onOpenImport: () => _open(FmRoutes.importCenter),
      ),
      const SizedBox(height: FmSpace.s8),
      HomeWealthFloor(
        incomeMinor: wealth?.$1 ?? 0,
        expenseMinor: wealth?.$2 ?? 0,
        onTap: () => _open(FmRoutes.statistics),
      ),
      const SizedBox(height: FmSpace.s8),
      const HomeNearbyFloor(),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FmAssetsCard(
          totalMinor: summary?.totalAssetsMinor ?? 0,
          profitMinor: profit,
          detailRows: [
            for (final a in accounts)
              AssetsDetailRow(
                title: '${_accountTypeLabel(a.type)} · ${a.name}',
                amountMinor: a.balanceMinor,
                dateMs: a.updatedAt,
              ),
          ],
          onOpenAssets: () => _open(FmRoutes.accounts),
          onEyeToggle: () {
            ref.read(repositoryProvider).setSetting(
                  FmAmountVisibility.settingKey,
                  FmAmountVisibility.hidden.value ? '1' : '0',
                );
          },
        ),
        const SizedBox(height: FmSpace.s8),
        FmDualCardArea(
          debitAccount: debit,
          creditAccount: credit,
          // BUG-05：点击借记卡进入账户详情，而不是账户列表。
          onOpenAccount: (account) =>
              FmRoutes.pushAccountDetail(context, account.id),
          onAction: (action) {
            if (action == 'eye') {
              FmAmountVisibility.toggle();
              ref.read(repositoryProvider).setSetting(
                    FmAmountVisibility.settingKey,
                    FmAmountVisibility.hidden.value ? '1' : '0',
                  );
              return;
            }
            if (action == '账单' ||
                action == '还款' ||
                action == '查看账单' ||
                action == '可用额度' ||
                action == '还款状态') {
              _open(FmRoutes.creditCard);
            } else {
              _open(FmRoutes.accounts);
            }
          },
        ),
        if (pending > 0) ...[
          const SizedBox(height: FmSpace.s8),
          FmTodoCard(
            pendingCount: pending,
            onTap: () => _open(FmRoutes.transactions),
          ),
        ],
        const SizedBox(height: FmSpace.s8),
        FmTextEntrance(
          entries: [
            FmTextEntryData(
              icon: CupertinoIcons.tray_arrow_down,
              label: '导入中心',
              onTap: () => _open(FmRoutes.importCenter),
            ),
            FmTextEntryData(
              icon: CupertinoIcons.list_bullet,
              label: '交易明细',
              onTap: () => _open(FmRoutes.transactions),
            ),
            FmTextEntryData(
              icon: CupertinoIcons.chart_bar_alt_fill,
              label: '查看收支',
              onTap: () => _open(FmRoutes.statistics),
            ),
            FmTextEntryData(
              icon: CupertinoIcons.gear,
              label: '设置',
              onTap: () => _open(FmRoutes.settings),
            ),
          ],
        ),
        const SizedBox(height: FmSpace.s16),
        for (var i = 0; i < floors.length; i++)
          HomeFadeIn(index: i, child: floors[i]),
      ],
    );
  }

  String _accountTypeLabel(String type) {
    switch (type) {
      case 'debit':
        return '借记卡';
      case 'credit':
        return '信用卡';
      case 'internet':
        return '互联网账户';
      case 'cash':
        return '现金';
      default:
        return '其他账户';
    }
  }

  void _showUnavailable(String feature) {
    FmToast.show(context, '存储空间不够，请释放手机空间');
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FmSpace.s32,
        FmSpace.s48,
        FmSpace.s32,
        FmSpace.s32,
      ),
      child: Column(
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle,
            size: 32,
            color: palette.textTertiary,
          ),
          const SizedBox(height: FmSpace.s16),
          Text(
            '本地数据读取失败',
            style: FmText.bodyL.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: FmSpace.s8),
          Text(
            '请稍后重试；若持续失败，请重启应用。',
            textAlign: TextAlign.center,
            style: FmText.bodyS.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s24),
          HomeCtaButton(label: '重新加载', filled: true, onTap: onRetry),
        ],
      ),
    );
  }
}
