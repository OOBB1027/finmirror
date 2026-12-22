import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/widgets/demo_toast.dart';
import '../../theme/pix_tokens.dart';

/// 我的订单页（场景04，图02）。
/// 顶栏「我的订单」+ 客服头像钮；搜索框「搜索我的订单」+「全部分类▾」；
/// Tab：全部(激活橙下划线)/进行中/已完成/已取消/退换售后（可切换）；
/// 空态：望远镜几何占位 + 「暂无订单」+「点击查看历史订单或通过筛选查看 ∨」。
class PixOrdersPage extends ConsumerStatefulWidget {
  const PixOrdersPage({super.key});

  @override
  ConsumerState<PixOrdersPage> createState() => _PixOrdersPageState();
}

class _PixOrdersPageState extends ConsumerState<PixOrdersPage> {
  static const _tabs = ['全部', '进行中', '已完成', '已取消', '退换售后'];
  int _tab = 0;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PixColors.card,
      appBar: AppBar(
        backgroundColor: PixColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: PixColors.textMain,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          '我的订单',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: PixColors.textMain,
          ),
        ),
        actions: [
          // 客服头像钮（几何占位，规格§六）
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDemoNotOpen(context, '客服'),
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Color(0xFF7FB2E5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.support_agent,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 搜索框 +「全部分类▾」
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: PixColors.pageBg,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search,
                          size: 18,
                          color: PixColors.textSub,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: _search,
                            style: const TextStyle(fontSize: 14),
                            decoration: const InputDecoration(
                              isCollapsed: true,
                              border: InputBorder.none,
                              hintText: '搜索我的订单',
                              hintStyle: TextStyle(
                                fontSize: 14,
                                color: PixColors.textSub,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _pickCategory,
                  child: const Row(
                    children: [
                      Text(
                        '全部分类',
                        style: TextStyle(
                          fontSize: 14,
                          color: PixColors.textMain,
                        ),
                      ),
                      Icon(
                        Icons.arrow_drop_down,
                        size: 18,
                        color: PixColors.textSub,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Tab 行（激活=橙+下划线）
          SizedBox(
            height: 42,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _tab = i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _tabs[i],
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: i == _tab
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: i == _tab
                                  ? PixColors.chipActiveText
                                  : PixColors.textMain,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 22,
                            height: 2.5,
                            decoration: BoxDecoration(
                              color: i == _tab
                                  ? PixColors.brand
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _emptyState()),
        ],
      ),
    );
  }

  Future<void> _pickCategory() async {
    const cats = ['全部分类', '积分商城', '话费充值', '生活缴费', '权益兑换'];
    final idx = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: PixColors.card,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < cats.length; i++)
              ListTile(
                title: Text(cats[i], style: const TextStyle(fontSize: 15)),
                onTap: () => Navigator.pop(ctx, i),
              ),
          ],
        ),
      ),
    );
    if (idx != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('已按「${cats[idx]}」筛选（演示无订单数据）')));
    }
  }

  // 空态：望远镜几何占位 + 文案（规格§六：插画自制占位）。
  Widget _emptyState() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 96,
          height: 96,
          child: CustomPaint(painter: _TelescopePainter()),
        ),
        const SizedBox(height: 14),
        const Text(
          '暂无订单',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: PixColors.textMain,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pushNamed('/pix-ledger'),
          child: const Text(
            '点击查看历史订单或通过筛选查看 ∨',
            style: TextStyle(fontSize: 13, color: PixColors.textSub),
          ),
        ),
      ],
    ),
  );
}

/// 望远镜几何占位（两段镜筒 + 三脚架）。
class _TelescopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFFB9C4D6)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final fill = Paint()..color = const Color(0xFF8FA6C4);
    final s = size;
    // 镜筒（斜置圆角矩形近似：两条平行粗线 + 端帽）
    canvas.drawLine(
      Offset(s.width * .18, s.height * .42),
      Offset(s.width * .72, s.height * .18),
      line,
    );
    canvas.drawCircle(Offset(s.width * .18, s.height * .42), 9, fill);
    canvas.drawCircle(Offset(s.width * .72, s.height * .18), 12, fill);
    // 三脚架
    canvas.drawLine(
      Offset(s.width * .45, s.height * .34),
      Offset(s.width * .28, s.height * .82),
      line,
    );
    canvas.drawLine(
      Offset(s.width * .45, s.height * .34),
      Offset(s.width * .62, s.height * .82),
      line,
    );
    canvas.drawLine(
      Offset(s.width * .45, s.height * .34),
      Offset(s.width * .45, s.height * .82),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
