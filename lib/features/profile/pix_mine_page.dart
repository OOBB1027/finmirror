import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../shared/widgets/demo_toast.dart';
import '../../theme/pix_tokens.dart';
import '../accounts/pix_overview_page.dart' show PixFmtPlain;

/// 我的页 —— 像素级对齐 01 截图（口袋银行「我的」）。
/// 顶部（返回/消息/设置/快捷服务 + 头像/姓名/会员）与「我的」底部胶囊为贴图；
/// 统计条(银行卡1|积分0|权益7|优惠券1)、五宫格功能、金融账户卡为原生组件。
class PixMinePage extends ConsumerWidget {
  const PixMinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalAssetsMinor =
        ref.watch(assetSummaryProvider).value?.totalAssetsMinor ?? 0;
    return Scaffold(
      backgroundColor: PixColors.mineBg,
      body: Stack(
        children: [
          // 顶部贴图：返回/消息/设置/快捷服务/头像/姓名/会员/统计条（含底部白卡起弧）
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Image.asset(
              'assets/pix/mine_header.png',
              fit: BoxFit.fitWidth,
              alignment: Alignment.topCenter,
            ),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _headerHotspots(context), // 贴图主体（随窗宽自适应）
                  _funcGrid(context),
                  const SizedBox(height: 8),
                  _financeCard(context, totalAssetsMinor),
                  const SizedBox(height: 8),
                  _healthCard(context),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 顶部贴图热区（返回/消息/设置/快捷服务）──────────────
  // mine_header.png 里的图标是位图，不是 widget；2026-12-22 横展「点了没反应」：
  // 叠透明热区，齿轮→设置页，其余给统一短提示。
  Widget _headerHotspots(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1080 / 398,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 14,
            width: 58,
            height: 62,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDemoNotOpen(context, '退出登录'),
            ),
          ),
          Positioned(
            left: 194,
            top: 18,
            width: 46,
            height: 54,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDemoNotOpen(context, '消息'),
            ),
          ),
          Positioned(
            left: 238,
            top: 18,
            width: 38,
            height: 54,
            child: GestureDetector(
              key: const ValueKey('pix-mine-settings'),
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pushNamed(context, '/settings'),
            ),
          ),
          Positioned(
            right: 2,
            top: 14,
            width: 80,
            height: 58,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDemoNotOpen(context, '快捷服务'),
            ),
          ),
        ],
      ),
    );
  }

  // ── 五宫格功能（收支明细/我的订单/我的足迹/客户经理/每日签到）──
  Widget _funcGrid(BuildContext context) {
    Widget cellWrap(Widget child, {VoidCallback? onTap}) =>
        onTap == null ? child : GestureDetector(onTap: onTap, child: child);

    const items = [
      ('收支明细', Icons.pie_chart_outline, false),
      ('我的订单', Icons.article_outlined, false),
      ('我的足迹', Icons.do_not_step_outlined, false),
      ('客户经理', Icons.chat_bubble_outline, false),
      ('每日签到', Icons.workspace_premium, true),
    ];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final (label, icon, gold) in items)
            Expanded(
              child: cellWrap(
                Column(
                  children: [
                    gold
                        ? Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFB300),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.emoji_events,
                              size: 18,
                              color: Colors.white,
                            ),
                          )
                        : Icon(icon, size: 26, color: PixColors.textMain),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: PixColors.textMain,
                      ),
                    ),
                  ],
                ),
                onTap: switch (label) {
                  '收支明细' => () => Navigator.pushNamed(context, '/pix-ledger'),
                  // 场景04 入口：我的订单→/pix-orders。
                  '我的订单' => () => Navigator.pushNamed(context, '/pix-orders'),
                  _ => () => showDemoNotOpen(context, label),
                },
              ),
            ),
        ],
      ),
    );
  }

  // ── 金融账户卡 ─────────────────────────────────────────
  Widget _financeCard(BuildContext context, int totalAssetsMinor) {
    // 千分位，与总览 / 财富 / 总资产页统一（如 1,020.78）。
    final total = PixFmtPlain.thousandsNum(totalAssetsMinor);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: PixColors.brand,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.currency_yuan,
                  size: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '金融账户',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: PixColors.textMain,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [PixColors.innerCardTop, Colors.white],
              ),
              border: Border.all(color: const Color(0xFFF6E3D3), width: 0.8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '平安银行资产',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: PixColors.textMain,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text(
                                '总资产(元)',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: PixColors.textSub,
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: 14,
                                color: PixColors.textSub,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () =>
                                Navigator.pushNamed(context, '/pix-assets'),
                            child: Text(
                              total,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: PixColors.amount,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            '昨日收益(07-15)',
                            style: TextStyle(
                              fontSize: 13,
                              color: PixColors.textSub,
                            ),
                          ),
                          const Text(
                            '0.00',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: PixColors.amount,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 0.6,
                      height: 120,
                      color: PixColors.divider,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '信用卡',
                            style: TextStyle(
                              fontSize: 13,
                              color: PixColors.textSub,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '领338元立减券包',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: PixColors.textMain,
                            ),
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showDemoNotOpen(context, '立即领取'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: PixColors.chipActiveBg,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Text(
                                '立即领取',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: PixColors.chipActiveText,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _row(
            Icons.umbrella_outlined,
            '贷款',
            '至高100万，专享85折',
            onTap: () => showDemoNotOpen(context, '贷款'),
          ),
          _row(
            Icons.shield_outlined,
            '银行保险',
            '',
            onTap: () => showDemoNotOpen(context, '银行保险'),
          ),
          // 像素壳内设置入口（横切验收可达性）：齿轮在贴图里不可点，
          // 补一行原生「设置」→ /settings（导入中心/金额编辑口令都在其中）。
          _row(
            Icons.settings_outlined,
            '设置',
            '',
            onTap: () => Navigator.pushNamed(context, '/settings'),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showDemoNotOpen(context, '更多平安资产'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: PixColors.chipBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      '更多平安资产',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: PixColors.textMain,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: PixColors.brand, width: 1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      '去查看',
                      style: TextStyle(fontSize: 13, color: PixColors.brand),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showDemoNotOpen(context, '工资卡客户可领'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: PixColors.promoBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Text(
                      '工资卡客户可领',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: PixColors.textMain,
                      ),
                    ),
                  ),
                  Text(
                    '至少1.88元财气红包',
                    style: TextStyle(fontSize: 14, color: PixColors.brand),
                  ),
                  Icon(Icons.chevron_right, size: 16, color: PixColors.brand),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String tail, {VoidCallback? onTap}) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: PixColors.textSub),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: PixColors.textMain,
            ),
          ),
          const Spacer(),
          if (tail.isNotEmpty)
            Text(
              tail,
              style: const TextStyle(fontSize: 14, color: PixColors.textSub),
            ),
          const Icon(Icons.chevron_right, size: 16, color: PixColors.textSub),
        ],
      ),
    );
    return onTap == null
        ? row
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: row,
          );
  }

  // ── 医健账户卡（部分可见）────────────────────────────────
  Widget _healthCard(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDemoNotOpen(context, '医健账户'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: PixColors.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: Color(0xFF3BB89B),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite, size: 13, color: Colors.white),
            ),
            const SizedBox(width: 8),
            const Text(
              '医健账户',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: PixColors.textMain,
              ),
            ),
            const Spacer(),
            const Text(
              '查看更多',
              style: TextStyle(fontSize: 14, color: PixColors.textSub),
            ),
            const Icon(Icons.chevron_right, size: 16, color: PixColors.textSub),
          ],
        ),
      ),
    );
  }
}
