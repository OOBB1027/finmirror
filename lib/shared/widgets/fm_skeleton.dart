import 'package:flutter/material.dart';

import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// C-17 FmSkeleton：静态骨架块（不做循环动画，避免测试挂起）。
class FmSkeleton extends StatelessWidget {
  const FmSkeleton({super.key, this.height = 16, this.width, this.radius = 4});

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: FmTheme.paletteOf(context).surfaceAlt,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// 页面骨架：3 个卡片块 + 3 行列表。
class FmPageSkeleton extends StatelessWidget {
  const FmPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(FmSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FmSkeleton(height: 112, radius: FmRadius.l),
          const SizedBox(height: FmSpace.s16),
          const FmSkeleton(height: 96, radius: FmRadius.l),
          const SizedBox(height: FmSpace.s16),
          const FmSkeleton(height: 72, radius: FmRadius.l),
          const SizedBox(height: FmSpace.s24),
          for (var i = 0; i < 3; i++) ...[
            const FmSkeleton(height: 44, radius: FmRadius.m),
            const SizedBox(height: FmSpace.s8),
          ],
        ],
      ),
    );
  }
}
