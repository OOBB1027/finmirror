import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../features/home/home_page.dart';
import '../features/profile/credit_card_page.dart';
import '../features/profile/profile_page.dart';
import '../shared/widgets/fm_tab_bar.dart';
import '../theme/fm_theme.dart';

/// 一级导航壳：Cupertino 风格三 Tab（首页 / 信用卡 / 我的）。
/// 依据 pages.md §2 导航树；IndexedStack 保留各页滚动位置。
class FmAppShell extends StatefulWidget {
  const FmAppShell({super.key});

  @override
  State<FmAppShell> createState() => _FmAppShellState();
}

class _FmAppShellState extends State<FmAppShell> {
  int _index = 0;

  static const _tabs = [
    FmTabItem(
      id: 'tab_home',
      label: '首页',
      icon: CupertinoIcons.house,
      activeIcon: CupertinoIcons.house_fill,
    ),
    FmTabItem(
      id: 'tab_credit_card',
      label: '信用卡',
      icon: CupertinoIcons.creditcard,
      activeIcon: CupertinoIcons.creditcard_fill,
    ),
    FmTabItem(
      id: 'tab_mine',
      label: '我的',
      icon: CupertinoIcons.person,
      activeIcon: CupertinoIcons.person_fill,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FmTheme.paletteOf(context).background,
      body: IndexedStack(
        index: _index,
        children: const [
          HomePage(key: PageStorageKey('page_home')),
          CreditCardPage(key: PageStorageKey('page_credit_card')),
          ProfilePage(key: PageStorageKey('page_mine')),
        ],
      ),
      bottomNavigationBar: FmTabBar(
        items: _tabs,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
