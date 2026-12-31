import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/services/balance_service.dart' show AssetSummary;
import '../../shared/widgets/demo_toast.dart';
import '../../theme/pix_tokens.dart';
import 'pix_overview_page.dart' show PixFmtPlain;

/// 总资产页 —— 像素级对齐 06 截图。
/// 顶部资产卡（贴图背景）+ 四入口 + 资产升级 tab 卡 + 类别持有列表（原生）。
class PixAssetsPage extends ConsumerWidget {
  const PixAssetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(assetSummaryProvider).value;
    final totalMinor = summary?.totalAssetsMinor ?? 0;
    return Scaffold(
      backgroundColor: PixColors.pageBg,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Image.asset(
              'assets/pix/assets_hero.png',
              fit: BoxFit.fitWidth,
              alignment: Alignment.topCenter,
            ),
          ),
          // 贴图里「我的资产」大数字和「可用余额」数字已擦掉（2027-01-01），
          // 这里按贴图 1080×628 的坐标叠动态金额：贴图放 Stack 顶（top:0），
          // 所以数字也放在这一层，跟贴图同一坐标系，不随 SafeArea 偏移。
          _heroAmounts(totalMinor),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // 资产卡+四入口（贴图 1080:628，随窗宽自适应）
                  _heroHotspots(context),
                  _upgradeCard(context),
                  const SizedBox(height: 8),
                  _categoryList(context, summary),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 贴图上叠的动态金额（与 assets_hero.png 的 1080×628 坐标对齐）：
  /// - 大数字：原「375.22」位置 x 63..264、y 310..355（下方「可用余额」标签不动）；
  /// - 可用余额数字：原「375.22」位置 x 220..334、y 395..421。
  Widget _heroAmounts(int totalMinor) {
    final text = PixFmtPlain.thousandsNum(totalMinor);
    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, c) {
            final s = c.maxWidth / 1080;
            return Stack(
              children: [
                Positioned(
                  left: 62 * s,
                  top: 300 * s,
                  width: 560 * s,
                  height: 70 * s,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      text,
                      key: const Key('pix-assets-hero-amount'),
                      style: TextStyle(
                        fontSize: 62 * s,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                        color: const Color(0xFF000000),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 219 * s,
                  top: 387 * s,
                  width: 420 * s,
                  height: 40 * s,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      text,
                      key: const Key('pix-assets-hero-available'),
                      style: TextStyle(
                        fontSize: 34 * s,
                        fontWeight: FontWeight.w500,
                        height: 1.15,
                        color: const Color(0xFF837F80),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── 顶部贴图热区：返回/客服/更多/四入口 ─────────────────
  // assets_hero.png 是整张位图，贴图里的箭头/入口不是 widget，点了没反应。
  // 2026-12-22 用户点「投资订单」以为卡死：在贴图上叠透明热区，
  // 返回箭头走 maybePop（可逐步返回），其余未开放入口给统一短提示。
  Widget _heroHotspots(BuildContext context) {
    const entries = ['投资订单', '我的定投', '收益分析', '投资理财'];
    return AspectRatio(
      aspectRatio: 1080 / 628,
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              width: 70,
              height: 56,
              child: GestureDetector(
                key: const ValueKey('pix-assets-back'),
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            Positioned(
              right: 76,
              top: 0,
              width: 44,
              height: 52,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showDemoNotOpen(context, '客服'),
              ),
            ),
            Positioned(
              right: 4,
              top: 0,
              width: 60,
              height: 52,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showDemoNotOpen(context, '更多'),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: c.maxHeight * 0.30,
              child: Row(
                children: [
                  for (final label in entries)
                    Expanded(
                      child: GestureDetector(
                        key: ValueKey('pix-assets-entry-$label'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showDemoNotOpen(context, label),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 资产升级 tab 卡 ────────────────────────────────────
  Widget _upgradeCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showDemoNotOpen(context, '资产升级'),
                child: const Column(
                  children: [
                    Text(
                      '资产升级',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: PixColors.textMain,
                      ),
                    ),
                    SizedBox(height: 4),
                    SizedBox(
                      width: 48,
                      child: Divider(
                        color: PixColors.brand,
                        thickness: 2,
                        height: 2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 56),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showDemoNotOpen(context, '选好产品'),
                child: const Text(
                  '选好产品',
                  style: TextStyle(fontSize: 16, color: PixColors.textSub),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFCF0E9), Color(0xFFFDEFE4)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '至高得288元微信立减金',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFC04A2B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '财富嘉年华',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: PixColors.textMain,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        '达标得微信立减金',
                        style: TextStyle(
                          fontSize: 13,
                          color: PixColors.textSub,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              '10万+人已报名',
                              style: TextStyle(
                                fontSize: 13,
                                color: PixColors.textSub,
                              ),
                            ),
                          ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showDemoNotOpen(context, '去看看'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: PixColors.brand,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Text(
                                '去看看',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 76,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE9D6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '微信立减金',
                        style: TextStyle(fontSize: 9, color: Color(0xFFC04A2B)),
                      ),
                      Text(
                        '288元',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFC04A2B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 类别持有列表 ───────────────────────────────────────
  Widget _categoryList(BuildContext context, AssetSummary? summary) {
    final total = PixFmtPlain.thousandsNum(summary?.totalAssetsMinor ?? 0);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                '类别',
                style: TextStyle(fontSize: 14, color: PixColors.textSub),
              ),
              SizedBox(width: 2),
              Icon(Icons.info_outline, size: 13, color: PixColors.textSub),
              Spacer(),
              Text(
                '持有金额/收益',
                style: TextStyle(fontSize: 14, color: PixColors.textSub),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _catRow(context, '活期余额', value: total, strong: true),
          _catRow(context, '灵活宝', tail: '零钱就放灵活宝'),
          _catRow(context, '存款', value: '0.00'),
          _catRow(context, '理财', value: '0.00'),
        ],
      ),
    );
  }

  Widget _catRow(
    BuildContext context,
    String label, {
    String? value,
    String? tail,
    bool strong = false,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDemoNotOpen(context, label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: PixColors.divider, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
                color: PixColors.textMain,
              ),
            ),
            const Spacer(),
            if (value != null)
              Text(
                value,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: value == '0.00' ? PixColors.textSub : PixColors.amount,
                ),
              ),
            if (tail != null)
              Text(
                tail,
                style: const TextStyle(fontSize: 15, color: PixColors.textSub),
              ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 16, color: PixColors.textSub),
          ],
        ),
      ),
    );
  }
}
