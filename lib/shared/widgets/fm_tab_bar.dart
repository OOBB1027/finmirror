import 'package:flutter/cupertino.dart';

import '../../theme/fm_tokens.dart';

/// Tab 项（对齐 PAEBUIItem 落地裁剪，components.md C-01）。
class FmTabItem {
  const FmTabItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// C-01 FmTabBar：三 Tab 固定，49pt + safe area，图标 24、文字 11pt。
class FmTabBar extends StatelessWidget {
  const FmTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<FmTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: FmColors.surface,
        border: Border(
          top: BorderSide(color: FmColors.divider, width: FmBorder.hairline),
        ),
      ),
      child: CupertinoTabBar(
        items: [
          for (final item in items)
            BottomNavigationBarItem(
              icon: Icon(item.icon, size: 24),
              activeIcon: Icon(item.activeIcon, size: 24),
              label: item.label,
            ),
        ],
        currentIndex: currentIndex,
        onTap: onTap,
        backgroundColor: FmColors.surface,
        activeColor: FmColors.primary,
        inactiveColor: FmColors.textSecondary,
        height: FmGrid.tabBarHeight,
        border: null,
      ),
    );
  }
}
