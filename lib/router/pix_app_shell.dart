import 'package:flutter/material.dart';

import '../features/accounts/pix_assets_page.dart';
import '../features/home/pix_home_page.dart';
import '../features/ledger/pix_ledger_page.dart';
import '../features/profile/pix_mine_page.dart';
import '../shared/widgets/pix_tab_bar.dart';
import '../theme/pix_tokens.dart';

/// 像素级五 Tab 壳（首页/财富/信用卡/贷款/我的），对齐 00/01 截图。
/// IndexedStack 保留各页状态；财富/信用卡/贷款以占位浅灰页呈现
/// （截图未提供这三个页面的设计），首页账本入口可达收支账本页。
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
          Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const PixLedgerPage()));
        } else if (start == 'assets') {
          Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const PixAssetsPage()));
        }
      });
    }
  }

  static const _labels = ['首页', '财富', '信用卡', '贷款', '我的'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PixColors.pageBg,
      body: IndexedStack(
        index: _index,
        children: [
          const Stack(children: [
            PixHomePage(key: PageStorageKey('pix_home')),
            // 首页「收支明细」入口 → 账本页（覆盖式导航）
          ]),
          _placeholder('财富'),
          _placeholder('信用卡'),
          _placeholder('贷款'),
          const PixMinePage(key: PageStorageKey('pix_mine')),
        ],
      ),
      bottomNavigationBar: PixTabBar(
        labels: _labels,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }

  Widget _placeholder(String title) {
    return Scaffold(
      backgroundColor: PixColors.pageBg,
      appBar: AppBar(
        backgroundColor: PixColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(title,
            style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: PixColors.textMain)),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 40, color: PixColors.textSub),
            const SizedBox(height: 12),
            Text('$title · 本页截图未提供，敬请期待',
                style:
                    const TextStyle(fontSize: 14, color: PixColors.textSub)),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                      builder: (_) => const PixAssetsPage())),
              child: const Text('查看总资产（06 截图页）'),
            ),
            TextButton(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                      builder: (_) => const PixLedgerPage())),
              child: const Text('查看收支账本（02-05 截图页）'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 首页/我的页内打开账本与总资产的辅助路由。
Future<void> openPixLedger(BuildContext context) => Navigator.push(
    context, MaterialPageRoute<void>(builder: (_) => const PixLedgerPage()));
Future<void> openPixAssets(BuildContext context) => Navigator.push(
    context, MaterialPageRoute<void>(builder: (_) => const PixAssetsPage()));
