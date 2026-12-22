import 'package:flutter/material.dart';

import '../../shared/widgets/pix_top_search_bar.dart';
import '../../theme/pix_tokens.dart';

/// 底部 Tab「贷款」页（参考截图 11 四张，自上而下拼接）：
/// 搜索条 → 专属福利 → 公告 → 五入口 → 贷款优选（橙e贷/车主贷/平安宅抵贷）→
/// 汽车估值/利息减免两卡 → 贷款工具（房产估值+个人信用报告+汽车估值）→
/// 贷款精选（信用/汽车/房屋，橙e贷/橙业贷）→ 汽车贷款 → 贷款攻略（6 条）→ 页脚。
/// 所有未开发按钮统一走 [DemoHotspot]（提示「存储空间不够，请释放手机空间」）。
class PixLoanPage extends StatelessWidget {
  const PixLoanPage({super.key});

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
                padding: EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    _SpecialOfferCard(),
                    SizedBox(height: 8),
                    _NoticeRow(),
                    SizedBox(height: 10),
                    _EntryGrid(),
                    SizedBox(height: 10),
                    _LoanPicks(),
                    SizedBox(height: 8),
                    _CarValueAndDiscountRow(),
                    SizedBox(height: 14),
                    _LoanTools(),
                    SizedBox(height: 14),
                    _LoanSelection(),
                    SizedBox(height: 14),
                    _CarLoanSection(),
                    SizedBox(height: 14),
                    _LoanGuide(),
                    SizedBox(height: 14),
                    _Footer(),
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

Widget _loanCard({required Widget child, EdgeInsetsGeometry? padding}) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
    padding: padding ?? const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: PixColors.card,
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}

Widget _tagPill(String text) {
  return Container(
    margin: const EdgeInsets.only(right: 4),
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFE2914A), width: 0.6),
      borderRadius: BorderRadius.circular(3),
    ),
    child: Text(
      text,
      style: const TextStyle(fontSize: 10, color: Color(0xFFD57B2A)),
    ),
  );
}

// ── 专属福利 ──────────────────────────────────────────────
class _SpecialOfferCard extends StatelessWidget {
  const _SpecialOfferCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2C3258), Color(0xFF4A4E7A)],
              ),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 7, color: Color(0xFFFFD86B)),
                SizedBox(width: 4),
                Text(
                  '专属福利',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '至高可借(元)',
                            style: TextStyle(
                              fontSize: 12,
                              color: PixColors.textSub,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '100万',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: PixColors.textMain,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '年利率(单利)',
                            style: TextStyle(
                              fontSize: 12,
                              color: PixColors.textSub,
                            ),
                          ),
                          SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '3%-18.5%',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFD9482B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  '限时权益 | 免息60天',
                  style: TextStyle(fontSize: 12, color: PixColors.textSub),
                ),
                const SizedBox(height: 12),
                DemoHotspot(
                  label: '立即申请',
                  child: Container(
                    height: 42,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: PixColors.brand,
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: const Text(
                      '立即申请',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow();

  @override
  Widget build(BuildContext context) {
    return _loanCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: DemoHotspot(
        label: '公告',
        child: Row(
          children: [
            const Expanded(
              child: Text(
                '[公告] 关于个人消费贷款财政贴息政策的通知',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: PixColors.textMain),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: PixColors.brand, width: 1),
              ),
              child: const Icon(
                Icons.arrow_forward,
                size: 13,
                color: PixColors.brand,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryGrid extends StatelessWidget {
  const _EntryGrid();

  @override
  Widget build(BuildContext context) {
    const items = [
      ('橙e贷', Icons.savings_outlined),
      ('贷款计算器', Icons.calculate_outlined),
      ('车主借钱', Icons.directions_car_outlined),
      ('申请进度', Icons.schedule_rounded),
      ('我的贷款', Icons.request_quote_outlined),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          for (final e in items)
            Expanded(
              child: DemoHotspot(
                label: e.$1,
                child: Column(
                  children: [
                    Icon(e.$2, size: 26, color: const Color(0xFF2C3E66)),
                    const SizedBox(height: 5),
                    Text(
                      e.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: PixColors.textMain,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── 贷款优选 ──────────────────────────────────────────────
class _LoanPicks extends StatelessWidget {
  const _LoanPicks();

  @override
  Widget build(BuildContext context) {
    return _loanCard(
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '贷款优选',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: PixColors.textMain,
            ),
          ),
          SizedBox(height: 8),
          _LoanProductLine(
            name: '橙e贷',
            tags: ['新定价', '期限长达5年', '放款快'],
            amount: '100万',
            amountSub: '额度高达',
            rate: '3%',
            rateSub: '年利率(单利)低至',
          ),
          SizedBox(height: 12),
          _LoanProductLine(
            name: '车主贷',
            tags: ['限时降息', '一键测额', '快至1天放款'],
            amount: '100万',
            amountSub: '额度高达',
            rate: '3.85%',
            rateSub: '年利率(单利)低至',
          ),
          SizedBox(height: 12),
          _LoanProductLine(
            name: '平安宅抵贷',
            tags: ['有房可申请', '抵押率高', '申请灵活'],
            amount: '2500万',
            amountSub: '额度高达',
            rate: 'LPR+加点数',
            rateSub: '年利率(单利)',
            compactRate: true,
          ),
        ],
      ),
    );
  }
}

class _LoanProductLine extends StatelessWidget {
  const _LoanProductLine({
    required this.name,
    required this.tags,
    required this.amount,
    required this.amountSub,
    required this.rate,
    required this.rateSub,
    this.compactRate = false,
  });

  final String name;
  final List<String> tags;
  final String amount;
  final String amountSub;
  final String rate;
  final String rateSub;
  final bool compactRate;

  @override
  Widget build(BuildContext context) {
    return DemoHotspot(
      label: name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 4,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: PixColors.textMain,
                  ),
                ),
              ),
              for (final t in tags) _tagPill(t),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        amount,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFD9482B),
                        ),
                      ),
                    ),
                    Text(
                      amountSub,
                      style: const TextStyle(
                        fontSize: 11,
                        color: PixColors.textSub,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        rate,
                        style: TextStyle(
                          fontSize: compactRate ? 17 : 21,
                          fontWeight: FontWeight.w800,
                          color: PixColors.textMain,
                        ),
                      ),
                    ),
                    Text(
                      rateSub,
                      style: const TextStyle(
                        fontSize: 11,
                        color: PixColors.textSub,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── 汽车估值 / 专属利息减免 ───────────────────────────────
class _CarValueAndDiscountRow extends StatelessWidget {
  const _CarValueAndDiscountRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
      child: Row(
        children: [
          Expanded(
            child: DemoHotspot(
              label: '汽车估值',
              child: _promoCard(
                title: '汽车估值',
                headline: '测测爱车价值',
                desc: '秒出结果',
                action: '不查征信',
                icon: Icons.directions_car_filled_outlined,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DemoHotspot(
              label: '您的专属利息减免',
              child: _promoCard(
                title: '您的专属利息减免',
                headline: '至高减免60天利息',
                desc: '符合条件额度可达100万，以…',
                action: '立即申请',
                icon: Icons.percent_rounded,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _promoCard({
    required String title,
    required String headline,
    required String desc,
    required String action,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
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
              Icon(icon, size: 26, color: const Color(0xFFE8B98C)),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              headline,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFFD9482B),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            desc,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: PixColors.textSub),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFCCCCCC), width: 0.6),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Text(
              action,
              style: const TextStyle(fontSize: 10, color: Color(0xFF555555)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 贷款工具 ──────────────────────────────────────────────
class _LoanTools extends StatelessWidget {
  const _LoanTools();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Text(
            '贷款工具',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: PixColors.textMain,
            ),
          ),
        ),
        _loanCard(
          child: DemoHotspot(
            label: '房产估值',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Text(
                      '房产估值',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: PixColors.textMain,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.location_on, size: 14, color: PixColors.textSub),
                    SizedBox(width: 2),
                    Text(
                      '罗湖区',
                      style: TextStyle(fontSize: 11, color: PixColors.textSub),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '房屋均价',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: PixColors.textSub,
                                ),
                              ),
                              SizedBox(width: 8),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '45646.87元/平方米',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: PixColors.textMain,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '较上月变化',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: PixColors.textSub,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                '-1.76%',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2E9E5B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: PixColors.brand,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        '评估我的房产',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
          child: Row(
            children: [
              Expanded(
                child: _ToolMiniCard(
                  tag: '最热',
                  tagColor: Color(0xFFD9534F),
                  title: '个人信用报告',
                  desc: '免费在线查询个人征信',
                  icon: Icons.insert_chart_outlined,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _ToolMiniCard(
                  tag: '热门',
                  tagColor: Color(0xFFE88A2A),
                  title: '汽车估值',
                  desc: '测一下您的爱车价值',
                  icon: Icons.directions_car_outlined,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ToolMiniCard extends StatelessWidget {
  const _ToolMiniCard({
    required this.tag,
    required this.tagColor,
    required this.title,
    required this.desc,
    required this.icon,
  });

  final String tag;
  final Color tagColor;
  final String title;
  final String desc;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DemoHotspot(
      label: title,
      child: Container(
        padding: const EdgeInsets.all(10),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: tagColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(fontSize: 9, color: Colors.white),
                  ),
                ),
                const Spacer(),
                Icon(icon, size: 24, color: const Color(0xFFE8B98C)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PixColors.textMain,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: PixColors.textSub),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 贷款精选 ──────────────────────────────────────────────
class _LoanSelection extends StatelessWidget {
  const _LoanSelection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Text(
            '贷款精选',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: PixColors.textMain,
            ),
          ),
        ),
        _loanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  for (final tab in const ['信用贷款', '汽车贷款', '房屋贷款'])
                    Expanded(
                      child: DemoHotspot(
                        label: tab,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: tab == '信用贷款'
                                ? const Border(
                                    bottom: BorderSide(
                                      color: PixColors.brand,
                                      width: 2,
                                    ),
                                  )
                                : null,
                          ),
                          child: Text(
                            tab,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: tab == '信用贷款'
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: tab == '信用贷款'
                                  ? PixColors.textMain
                                  : PixColors.textSub,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              const DemoHotspot(
                label: '橙e贷',
                child: _SelectionItem(
                  name: '橙e贷',
                  amount: '100万',
                  headline: '新定价 新方案',
                  rateLine: '年利率(单利)低至3%',
                ),
              ),
              const SizedBox(height: 12),
              const DemoHotspot(
                label: '橙业贷',
                child: _SelectionItem(
                  name: '橙业贷',
                  amount: '500万',
                  headline: '成本低 放款快',
                  rateLine: '年利率(单利)低至3.5%',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectionItem extends StatelessWidget {
  const _SelectionItem({
    required this.name,
    required this.amount,
    required this.headline,
    required this.rateLine,
  });

  final String name;
  final String amount;
  final String headline;
  final String rateLine;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: const TextStyle(fontSize: 14, color: PixColors.textMain),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        amount,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFD9482B),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                  const Text(
                    '额度最高可达',
                    style: TextStyle(fontSize: 11, color: PixColors.textSub),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: PixColors.textMain,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: rateLine.substring(0, rateLine.length - 3),
                          style: const TextStyle(
                            fontSize: 11,
                            color: PixColors.textSub,
                          ),
                        ),
                        TextSpan(
                          text: rateLine.substring(rateLine.length - 3),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFD9482B),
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
      ],
    );
  }
}

// ── 汽车贷款 ──────────────────────────────────────────────
class _CarLoanSection extends StatelessWidget {
  const _CarLoanSection();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Text(
            '汽车贷款',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: PixColors.textMain,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
          child: Row(
            children: [
              Expanded(
                child: _CarLoanCard(
                  tag: '热卖',
                  tagColor: Color(0xFF3FA89B),
                  iconColor: Color(0xFF6CB4E8),
                  title: '买辆新车',
                  desc: '领试驾、购车、车贷权益',
                  icon: Icons.directions_car_filled,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _CarLoanCard(
                  tag: '推荐',
                  tagColor: Color(0xFF5FAEDF),
                  iconColor: Color(0xFF9CC7E8),
                  title: '精选二手车',
                  desc: '卖车首选、置换送好礼',
                  icon: Icons.car_rental,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CarLoanCard extends StatelessWidget {
  const _CarLoanCard({
    required this.tag,
    required this.tagColor,
    required this.iconColor,
    required this.title,
    required this.desc,
    required this.icon,
  });

  final String tag;
  final Color tagColor;
  final Color iconColor;
  final String title;
  final String desc;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DemoHotspot(
      label: title,
      child: Container(
        padding: const EdgeInsets.all(10),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: tagColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(fontSize: 9, color: Colors.white),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF4FB),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 22, color: iconColor),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: PixColors.textMain,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: PixColors.textSub),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 贷款攻略 ──────────────────────────────────────────────
class _LoanGuide extends StatelessWidget {
  const _LoanGuide();

  @override
  Widget build(BuildContext context) {
    const items = [
      ('贷款四大误区', '重要提示!', Icons.error_outline),
      ('是否能贷款', '由谁说了算?', Icons.description_outlined),
      ('贷款形式科普', '先了解再贷款', Icons.stairs_outlined),
      ('一键洗白征信', '真有这种好事?', Icons.help_outline),
      ('警惕非法网贷', '远离不良中介', Icons.phone_iphone_outlined),
      ('车贷知识科普', '小白买车记', Icons.directions_car_outlined),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Text(
            '贷款攻略',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: PixColors.textMain,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
          decoration: BoxDecoration(
            color: PixColors.card,
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF8C9BB8), Color(0xFF6C7CA0)],
                  ),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Text(
                        '“ 权威解读 了解贷款知识 ”',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Icon(Icons.pets, size: 28, color: Color(0xFFF4F4F4)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    for (var row = 0; row < 3; row++) ...[
                      if (row > 0) const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _GuideItem(
                              title: items[row * 2].$1,
                              sub: items[row * 2].$2,
                              icon: items[row * 2].$3,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _GuideItem(
                              title: items[row * 2 + 1].$1,
                              sub: items[row * 2 + 1].$2,
                              icon: items[row * 2 + 1].$3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GuideItem extends StatelessWidget {
  const _GuideItem({
    required this.title,
    required this.sub,
    required this.icon,
  });

  final String title;
  final String sub;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DemoHotspot(
      label: title,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: Color(0xFFFDEDE7),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: PixColors.brand),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PixColors.textMain,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: PixColors.textSub,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 30, height: 0.5, color: const Color(0xFFDADADA)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            '平安银行贷款 让一切变容易',
            style: TextStyle(fontSize: 12, color: Color(0xFFB5B5B5)),
          ),
        ),
        Container(width: 30, height: 0.5, color: const Color(0xFFDADADA)),
      ],
    );
  }
}
