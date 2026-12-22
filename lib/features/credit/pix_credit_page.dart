import 'package:flutter/material.dart';

import '../../shared/widgets/pix_top_search_bar.dart';
import '../../theme/pix_tokens.dart';

/// 底部 Tab「信用卡」页（参考截图 08 / 09）。
/// 顶部搜索条 → 平安京东JOY联名卡主推区（三权益卡 + 领取按钮）→
/// 办卡进度/卡片激活/卡片绑定 三入口 → 两张卡产品列表 + 查看更多 → 底部品牌文案。
/// 所有未开发按钮统一走 [DemoHotspot]（提示「存储空间不够，请释放手机空间」）。
class PixCreditPage extends StatelessWidget {
  const PixCreditPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: PixColors.pageBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PixTopSearchBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    _HeroBanner(),
                    SizedBox(height: 10),
                    _QuickActions(),
                    SizedBox(height: 10),
                    _CardList(),
                    SizedBox(height: 16),
                    _BrandFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 平安京东JOY联名卡主推区 ───────────────────────────────
class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE8F1FF), Color(0xFFFFF8EC)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '平安京东JOY联名卡',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: Color(0xFF141B4D),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '达标至高购2年京东PLUS会员',
            style: TextStyle(fontSize: 13, color: Color(0xFF777777)),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: _BenefitCard(
                  header: '新户好礼N选1',
                  headerColor: Color(0xFF8E7CC3),
                  bg: Color(0xFFF3EFFB),
                  icon: Icons.card_giftcard_rounded,
                  iconColor: Color(0xFFB5A8DB),
                  desc: '拉杆箱、双肩包等',
                  title: '京东PLUS会员',
                ),
              ),
              SizedBox(width: 6),
              Expanded(
                child: _BenefitCard(
                  header: '1分购',
                  headerColor: Color(0xFFD9646C),
                  bg: Color(0xFFFCEFF2),
                  icon: Icons.monetization_on_outlined,
                  iconColor: Color(0xFFE3A63B),
                  desc: '消费达标享',
                  title: '京东会员1分购',
                ),
              ),
              SizedBox(width: 6),
              Expanded(
                child: _BenefitCard(
                  header: '周周减',
                  headerColor: Color(0xFF7FA7E8),
                  bg: Color(0xFFEDF4FF),
                  icon: Icons.redeem_rounded,
                  iconColor: Color(0xFFD9534F),
                  desc: '先到先得',
                  title: '周周立减10元',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DemoHotspot(
            label: '领取新户福利',
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: PixColors.brand,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Text(
                '领取新户福利',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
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

class _BenefitCard extends StatelessWidget {
  const _BenefitCard({
    required this.header,
    required this.headerColor,
    required this.bg,
    required this.icon,
    required this.iconColor,
    required this.desc,
    required this.title,
  });

  final String header;
  final Color headerColor;
  final Color bg;
  final IconData icon;
  final Color iconColor;
  final String desc;
  final String title;

  @override
  Widget build(BuildContext context) {
    return DemoHotspot(
      label: header,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Container(
              height: 22,
              alignment: Alignment.center,
              color: headerColor,
              child: Text(
                header,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Icon(icon, size: 28, color: iconColor),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                desc,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: PixColors.textSub),
              ),
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: PixColors.textMain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 办卡进度 / 卡片激活 / 卡片绑定 ────────────────────────
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    const items = [
      ('办卡进度', Icons.assignment_outlined),
      ('卡片激活', Icons.credit_score_outlined),
      ('卡片绑定', Icons.link_rounded),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: DemoHotspot(
                label: items[i].$1,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: PixColors.card,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[i].$2,
                        size: 20,
                        color: const Color(0xFF3C66A8),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          items[i].$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: PixColors.textMain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── 卡片产品列表 ──────────────────────────────────────────
class _CardList extends StatelessWidget {
  const _CardList();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const _BankCardRow(
            cardTitle: '岁岁平安骏马卡',
            tag: '免年费',
            bullets: ['达标享至高千元好礼', '三重新户好礼'],
            cardBg: [Color(0xFFD8B56E), Color(0xFFB78C3E)],
            cardLabel: '平安银行',
          ),
          Container(height: 0.5, color: PixColors.divider),
          const _BankCardRow(
            cardTitle: '爱宠平安金卡',
            bullets: ['达标赠宠物责任险'],
            cardBg: [Color(0xFFEAF3FF), Color(0xFFB7D3F5)],
            cardLabel: '平安银行',
          ),
          DemoHotspot(
            label: '查看更多',
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              child: const Text(
                '查看更多',
                style: TextStyle(fontSize: 14, color: PixColors.textSub),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BankCardRow extends StatelessWidget {
  const _BankCardRow({
    required this.cardTitle,
    required this.bullets,
    required this.cardBg,
    required this.cardLabel,
    this.tag,
  });

  final String cardTitle;
  final List<String> bullets;
  final List<Color> cardBg;
  final String cardLabel;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    return DemoHotspot(
      label: cardTitle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 84,
              height: 54,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: cardBg),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    cardLabel,
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 10,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE08A),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.credit_card,
                        size: 14,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          cardTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: PixColors.textMain,
                          ),
                        ),
                      ),
                      if (tag != null) ...[
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFFD97A3A),
                              width: 0.6,
                            ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            tag!,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFFD97A3A),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  for (final b in bullets)
                    Row(
                      children: [
                        const Icon(
                          Icons.diamond,
                          size: 8,
                          color: Color(0xFFBFC8D8),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            b,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: PixColors.textSub,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 18, color: PixColors.textSub),
          ],
        ),
      ),
    );
  }
}

// ── 底部品牌文案 ──────────────────────────────────────────
class _BrandFooter extends StatelessWidget {
  const _BrandFooter();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'PINGAN',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: Color(0xFFBFBFBF),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 36, height: 0.5, color: const Color(0xFFDADADA)),
            const SizedBox(width: 8),
            const Text(
              '信用卡当然选平安',
              style: TextStyle(fontSize: 12, color: Color(0xFFB5B5B5)),
            ),
            const SizedBox(width: 8),
            Container(width: 36, height: 0.5, color: const Color(0xFFDADADA)),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          '用卡 | 出行 | 健康 | 信用 | 服务五大保障守护您',
          style: TextStyle(fontSize: 10, color: Color(0xFFC2C2C2)),
        ),
      ],
    );
  }
}
