import 'package:flutter/material.dart';

import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// C-33 FmPlaceholder：品牌素材唯一入口（placeholders.md）。
/// 不临摹商标，仅以中性色块 + 槽位编号呈现。
class FmPlaceholder extends StatelessWidget {
  const FmPlaceholder({
    super.key,
    required this.slot,
    this.label,
    this.width,
    this.height,
    this.radius = FmRadius.m,
    this.color,
    this.icon,
  });

  final String slot;
  final String? label;
  final double? width;
  final double? height;
  final double radius;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? palette.surfaceAlt,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon ?? Icons.image_outlined,
            size: 20,
            color: palette.textTertiary,
          ),
          if (label != null || slot.isNotEmpty) ...[
            const SizedBox(height: FmSpace.s2),
            Text(
              label ?? slot,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FmText.nano.copyWith(color: palette.textTertiary),
            ),
          ],
        ],
      ),
    );
  }
}
