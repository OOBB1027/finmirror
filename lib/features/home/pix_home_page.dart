import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../shared/widgets/demo_toast.dart';
import '../../theme/pix_tokens.dart';

/// 首页 —— 像素级对齐 00 截图（口袋银行首页）。
/// hero 区（搜索条+频道页签+借贷宣传图）为整图贴片（assets/pix/home_hero.png）；
/// 四宫格/十宫格楼层、通知条、三促销卡、双借贷卡用原生组件还原几何与配色；
/// 底部五 Tab 壳由 app_shell 承担。
class PixHomePage extends ConsumerWidget {
  const PixHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalAssetsMinor =
        ref.watch(assetSummaryProvider).value?.totalAssetsMinor ?? 0;
    return Scaffold(
      backgroundColor: PixColors.pageBg,
      body: Stack(
        children: [
          // hero 贴图（含状态栏底色延续、搜索条、频道页签、宣传插画与 CTA）
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Image.asset(
              'assets/pix/home_hero.png',
              fit: BoxFit.fitWidth,
              alignment: Alignment.topCenter,
            ),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // hero 占位：贴图比例 1080:740，随窗宽自适应（窄窗=手机比例）
                  // 贴图里的搜索条/频道页签/立即申请是像素校准展示，无后端入口：
                  // 点按给统一提示，避免「点了没反应」被当成卡死。
                  AspectRatio(
                    aspectRatio: 1080 / 580,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showDemoNotOpen(context, '首页顶部入口'),
                    ),
                  ),
                  _fourTiles(context),
                  const SizedBox(height: 8),
                  _iconGrid(context),
                  const SizedBox(height: 8),
                  _notice(context),
                  const SizedBox(height: 8),
                  _promo3(context),
                  const SizedBox(height: 8),
                  _bottomCards(context, totalAssetsMinor),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 四宫格卡（账户总览/转账/办信用卡/贷款额度）───────────
  // 场景02/03 入口：账户总览→/pix-overview，转账→/pix-transfers。
  Widget _fourTiles(BuildContext context) {
    const labels = ['账户总览', '转账', '办信用卡', '贷款额度'];
    const routes = ['/pix-overview', '/pix-transfers', null, null];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) const Spacer(),
            Expanded(
              flex: 3,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: routes[i] == null
                    ? () => showDemoNotOpen(context, labels[i])
                    : () => Navigator.of(context).pushNamed(routes[i]!),
                child: Column(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: PixColors.brand,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        switch (i) {
                          0 => Icons.credit_card,
                          1 => Icons.swap_horiz,
                          2 => Icons.receipt_long,
                          _ => Icons.account_balance,
                        },
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      labels[i],
                      style: const TextStyle(
                        fontSize: 13,
                        color: PixColors.textMain,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < 3) const Spacer(),
          ],
        ],
      ),
    );
  }

  // ── 十宫格楼层（两行×5：灵活宝…积分商城）────────────────
  Widget _iconGrid(BuildContext context) {
    const row1 = [
      ('灵活宝', Icons.savings_outlined),
      ('卡片全家福', Icons.wallet_outlined),
      ('贷款额度', Icons.handshake_outlined),
      ('车主贷款', Icons.directions_car_outlined),
      ('活动中心', Icons.workspace_premium_outlined),
    ];
    const row2 = [
      ('理财', Icons.currency_yuan_outlined),
      ('存款', Icons.account_balance_wallet_outlined),
      ('收支明细', Icons.menu_book_outlined),
      ('我的积分', Icons.stars_outlined),
      ('积分商城', Icons.shopping_bag_outlined),
    ];
    Widget cell((String, IconData) e, {bool badge = false}) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          // 收支明细是真入口（场景01 账本）；其余宫格本轮仅展示，点按给提示。
          if (e.$1 == '收支明细') {
            Navigator.of(context).pushNamed('/pix-ledger');
          } else {
            showDemoNotOpen(context, e.$1);
          }
        },
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(e.$2, size: 26, color: PixColors.textMain),
                if (badge)
                  Positioned(
                    right: -14,
                    top: -8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: PixColors.badge,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '85折',
                        style: TextStyle(fontSize: 9, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              e.$1,
              style: const TextStyle(fontSize: 12, color: PixColors.textMain),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final e in row1) ...[
                Expanded(child: cell(e, badge: e.$1 == '贷款额度')),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(children: [for (final e in row2) Expanded(child: cell(e))]),
          const SizedBox(height: 14),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 16,
                  height: 4,
                  decoration: BoxDecoration(
                    color: PixColors.brand,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: PixColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 通知条 ─────────────────────────────────────────────
  Widget _notice(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDemoNotOpen(context, '通知'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: PixColors.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.inbox_outlined,
                  size: 24,
                  color: Color(0xFF3E4462),
                ),
                Positioned(
                  right: -8,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 0.5,
                    ),
                    decoration: BoxDecoration(
                      color: PixColors.badge,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Text(
                      '99+',
                      style: TextStyle(fontSize: 9, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            const Text(
              '通知',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF3E4462),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                '您的4468账户进行了一笔快捷支付消费…',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: PixColors.textMain),
              ),
            ),
            const Text(
              '18小时前',
              style: TextStyle(fontSize: 12, color: PixColors.textSub),
            ),
          ],
        ),
      ),
    );
  }

  // ── 三促销卡 ───────────────────────────────────────────
  Widget _promo3(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: PixColors.promoBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(child: _promoCard(context, '福利待领取', '100元购药券', '去看看')),
          const SizedBox(width: 8),
          Expanded(child: _promoCard(context, '点我抽奖', '每天5次机会', '去抽奖')),
          const SizedBox(width: 8),
          Expanded(
            child: _promoCard(context, '健康好礼', '免费咨询+抽奖', '去查看', corner: '0元'),
          ),
        ],
      ),
    );
  }

  Widget _promoCard(
    BuildContext context,
    String title,
    String sub,
    String cta, {
    String? corner,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDemoNotOpen(context, title),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
        decoration: BoxDecoration(
          color: PixColors.card,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: PixColors.textMain,
                    ),
                  ),
                ),
                if (corner != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: const BoxDecoration(
                      color: PixColors.brand,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                    ),
                    child: Text(
                      corner,
                      style: const TextStyle(fontSize: 9, color: Colors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: PixColors.textSub),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  cta,
                  style: const TextStyle(
                    fontSize: 12,
                    color: PixColors.textSub,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 12,
                  color: PixColors.textSub,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── 底部双卡（个人借钱 / 车主费用贷）────────────────────
  Widget _bottomCards(BuildContext context, int totalAssetsMinor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/pix-assets'),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PixColors.card,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '个人借钱',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: PixColors.textMain,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '快至1天放款',
                      style: TextStyle(fontSize: 12, color: PixColors.textSub),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '最高100万',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: PixColors.brand,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDemoNotOpen(context, '车主费用贷'),
              child: Container(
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
                        const Text(
                          '车主费用贷',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: PixColors.textMain,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: PixColors.textSub,
                              width: 0.6,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '纯信用',
                            style: TextStyle(
                              fontSize: 10,
                              color: PixColors.textSub,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '纯线上 放款快',
                      style: TextStyle(fontSize: 12, color: PixColors.textSub),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      '10万',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: PixColors.brand,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
