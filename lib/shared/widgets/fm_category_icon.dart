import 'package:flutter/material.dart';

import '../../theme/fm_tokens.dart';

/// 分类图标 key（data-model.md §5）→ 图标字形。
IconData fmCategoryIcon(String key) {
  switch (key) {
    case 'restaurant':
      return Icons.restaurant;
    case 'commute':
      return Icons.directions_bus;
    case 'shopping_bag':
      return Icons.shopping_bag_outlined;
    case 'home':
      return Icons.home_outlined;
    case 'movie':
      return Icons.movie_outlined;
    case 'hospital':
      return Icons.local_hospital_outlined;
    case 'school':
      return Icons.school_outlined;
    case 'phone':
      return Icons.phone_iphone;
    case 'payments':
      return Icons.payments_outlined;
    case 'trending_up':
      return Icons.trending_up;
    case 'swap':
      return Icons.swap_horiz;
    default:
      return Icons.more_horiz;
  }
}

/// 分类图标底（C-11/C-27）：12% 分类色底 + 原色字形。
class FmCategoryIcon extends StatelessWidget {
  const FmCategoryIcon({
    super.key,
    required this.iconKey,
    required this.colorIndex,
    this.size = 28,
    this.iconSize = 16,
    this.radius,
  });

  final String iconKey;
  final int colorIndex;
  final double size;
  final double iconSize;

  /// null = 圆形；非 null = 圆角方形（宫格）。
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final color = FmColors.category(colorIndex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: radius == null
            ? BorderRadius.circular(size / 2)
            : BorderRadius.circular(radius!),
      ),
      alignment: Alignment.center,
      child: Icon(fmCategoryIcon(iconKey), size: iconSize, color: color),
    );
  }
}
