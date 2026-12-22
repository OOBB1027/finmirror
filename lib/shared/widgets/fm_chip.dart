import 'package:flutter/material.dart';

import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// C-08 FmChip：账户/筛选 chip。
class FmChip extends StatelessWidget {
  const FmChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final text = trailing == null ? label : '$label($trailing)';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 88),
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? palette.primaryContainer : FmColors.chipBg,
          borderRadius: BorderRadius.circular(FmRadius.xl),
          border: Border.all(
            color: selected ? palette.primary : Colors.transparent,
            width: FmBorder.hairline,
          ),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FmText.bodyS.copyWith(
            color: selected ? palette.primary : palette.textSecondary,
            fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
