import 'package:flutter/material.dart';

import '../features/accounts/pix_assets_page.dart';
import '../features/credit/pix_credit_page.dart';
import '../features/home/pix_home_page.dart';
import '../features/ledger/pix_ledger_page.dart';
import '../features/loan/pix_loan_page.dart';
import '../features/profile/pix_mine_page.dart';
import '../features/wealth/pix_wealth_page.dart';
import '../shared/widgets/pix_tab_bar.dart';
import '../theme/pix_tokens.dart';

/// 像素级五 Tab 壳（首页/财富/信用卡/贷款/我的），对齐 00/01 与 06~11 截图。
/// IndexedStack 保留各页状态；财富/信用卡/贷款按 06~11 截图补齐。
/// [startTab] 支持演示直启；startTab=4 且 pixStart=ledger/assets 时首帧后自动推入对应页。
class PixAppShell extends StatefulWidget {
  const PixAppShell({super.key, this.startTab = 0});

  final int startTab;

  @override
  State<PixAppShell> createState() => _PixAppShellState();
}

class _PixAppShellState extends State<PixAppShell> {
  late int _index = widget.startTab;
  bool _autoPushed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_autoPushed) {
      _autoPushed = true;
      const start = String.fromEnvironment('pixStart');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (start == 'ledger') {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const PixLedgerPage()),
          );
        } else if (start == 'assets') {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const PixAssetsPage()),
          );
        }
      });
    }
  }

  static const _labels = ['首页', '财富', '信用卡', '贷款', '我的'];

  @override
  Widget build(BuildContext context) {
    // 系统返回 / 侧滑：不在「首页」Tab 时先切回「首页」Tab，在首页才退出 App
    // （2026-12-31 李赛报「点我的再返回进另一个界面」）。
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index != 0) setState(() => _index = 0);
      },
      child: Scaffold(
        backgroundColor: PixColors.pageBg,
        body: IndexedStack(
          index: _index,
          children: [
            const Stack(
              children: [
                PixHomePage(key: PageStorageKey('pix_home')),
                // 首页「收支明细」入口 → 账本页（覆盖式导航）
              ],
            ),
            const PixWealthPage(key: PageStorageKey('pix_wealth')),
            const PixCreditPage(key: PageStorageKey('pix_credit')),
            const PixLoanPage(key: PageStorageKey('pix_loan')),
            const PixMinePage(key: PageStorageKey('pix_mine')),
          ],
        ),
        bottomNavigationBar: PixTabBar(
          labels: _labels,
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}

/// 首页/我的页内打开账本与总资产的辅助路由。
Future<void> openPixLedger(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const PixLedgerPage()),
);
Future<void> openPixAssets(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const PixAssetsPage()),
);
