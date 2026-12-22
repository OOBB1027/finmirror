import 'package:flutter/cupertino.dart';

import '../../theme/fm_tokens.dart';

/// C-03 FmNavBar：二级页自定义导航，44 + 状态栏，居中标题，左返回。
class FmNavBar extends StatelessWidget implements ObstructingPreferredSizeWidget {
  const FmNavBar({
    super.key,
    required this.title,
    this.trailing,
    this.onBack,
    this.showBack = true,
  });

  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool showBack;

  @override
  Size get preferredSize =>
      const Size.fromHeight(FmGrid.navBarHeight);

  @override
  bool shouldFullyObstruct(BuildContext context) => true;

  @override
  Widget build(BuildContext context) {
    return CupertinoNavigationBar(
      backgroundColor: FmColors.surface,
      border: const Border(
        bottom: BorderSide(
          color: FmColors.divider,
          width: FmBorder.hairline,
        ),
      ),
      middle: Text(
        title,
        style: FmText.title.copyWith(color: FmColors.textPrimary),
      ),
      leading: showBack
          ? CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: const Size(44, 44),
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              child: const Icon(
                CupertinoIcons.chevron_back,
                size: 24,
                color: FmColors.textPrimary,
              ),
            )
          : null,
      trailing: trailing,
    );
  }
}
