import 'package:flutter/material.dart';

import '../../theme/pix_tokens.dart';

/// 像素级 TabBar —— 对齐 00/01 截图底部导航：
/// 白底，五个纯文字项（首页/财富/信用卡/贷款/我的）；
/// 激活项为橙色胶囊（图标+文字反白），其余纯灰黑文字。
/// 「我的」页激活态为胶囊内含圆图标+文字（01 截图）。
class PixTabBar extends StatelessWidget {
  const PixTabBar({
    super.key,
    required this.labels,
    required this.currentIndex,
    required this.onTap,
  });

  final List<String> labels;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: PixColors.card),
      padding: const EdgeInsets.only(top: 6, bottom: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: Center(
                      child: i == currentIndex
                          ? _activePill(labels[i], i)
                          : Text(
                              labels[i],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: PixColors.textMain,
                              ),
                            ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          // home indicator（黑色横条）
          Center(
            child: Container(
              width: 134,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _activePill(String label, int index) {
    // 360 宽下每格 72pt；激活胶囊内容（14+14 padding + 图标 16 + 4 + 2 字 30）
    // 原宽 78pt，会触发 RenderFlex 溢出（「OVERFLOWED BY 6.9 PIXELS」竖排提示，
    // 2026-12-22 用户反馈的首页左下「梳」状竖字）。用 FittedBox 等比缩到格内，
    // 三字 tab（信用卡）同样不溢出。
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: PixColors.brand,
          borderRadius: BorderRadius.circular(19),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_pillIcon(index), size: 16, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _pillIcon(int index) => switch (index) {
    0 => Icons.home_rounded,
    1 => Icons.savings_rounded,
    2 => Icons.credit_card_rounded,
    3 => Icons.request_quote_rounded,
    4 => Icons.person_rounded,
    _ => Icons.circle,
  };
}
