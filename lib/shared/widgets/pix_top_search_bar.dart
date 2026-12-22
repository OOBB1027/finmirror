import 'package:flutter/material.dart';

import '../../theme/pix_tokens.dart';
import 'demo_toast.dart';

/// 财富 / 信用卡 / 贷款 三个 Tab 共用的顶部搜索条 + 「快捷服务」胶囊。
/// 对齐截图 06~11：浅灰底、白色圆角搜索框（内含提示语 + 橙色「搜索」）、
/// 右侧橙黄渐变「快捷服务」按钮。本轮搜索与快捷服务均未开发 → 统一提示。
class PixTopSearchBar extends StatelessWidget {
  const PixTopSearchBar({
    super.key,
    this.hint = '请输入关键字进行查询',
    this.searchLabel = '搜索',
  });

  final String hint;
  final String searchLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDemoNotOpen(context, '搜索'),
              child: Container(
                height: 36,
                padding: const EdgeInsets.only(left: 14, right: 6),
                decoration: BoxDecoration(
                  color: PixColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE6E6E6)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          color: PixColors.textSub,
                        ),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showDemoNotOpen(context, '搜索'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          searchLabel,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: PixColors.brand,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showDemoNotOpen(context, '快捷服务'),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFC24B), Color(0xFFFF7A1A)],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                '快捷服务',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 未开发按钮的统一可点包装（透明热区 + 统一提示）。
class DemoHotspot extends StatelessWidget {
  const DemoHotspot({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDemoNotOpen(context, label),
      child: child,
    );
  }
}
