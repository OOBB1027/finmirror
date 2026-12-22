import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../shared/widgets/pix_top_search_bar.dart';
import '../../theme/pix_tokens.dart';
import '../accounts/pix_overview_page.dart' show PixFmtPlain;

/// 底部 Tab「财富」页（参考截图 06 / 07）。
/// 结构：顶部搜索条 → 我的资产卡 → 金橙福利社 → 重磅资讯 →
/// 财富精选（4 页签 + 6 产品宫格）→ 活钱管理 → 稳健优选 → 底部行情条。
/// 未开发入口统一走 [DemoHotspot]（提示「存储空间不够，请释放手机空间」）。
class PixWealthPage extends ConsumerWidget {
  const PixWealthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalMinor =
        ref.watch(assetSummaryProvider).value?.totalAssetsMinor ?? 0;
    return Scaffold(
      backgroundColor: PixColors.pageBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PixTopSearchBar(hint: '把握纯债配置机遇'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  children: [
                    _AssetCard(totalMinor: totalMinor),
                    const SizedBox(height: 8),
                    _WelfareCard(),
                    const SizedBox(height: 8),
                    const _NewsRow(),
                    const SizedBox(height: 8),
                    const _WealthPicks(),
                    const SizedBox(height: 8),
                    const _CashManagement(),
                    const SizedBox(height: 8),
                    const _SteadyChoice(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            const _MarketTicker(),
          ],
        ),
      ),
    );
  }
}

Widget _pixCard({required Widget child, EdgeInsetsGeometry? padding}) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: PixGrid.cardMarginH),
    padding: padding ?? const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: PixColors.card,
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}

// ── 我的资产卡 ────────────────────────────────────────────
class _AssetCard extends StatelessWidget {
  const _AssetCard({required this.totalMinor});
  final int totalMinor;

  @override
  Widget build(BuildContext context) {
    final total = PixFmtPlain.thousandsNum(totalMinor);
    return _pixCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      '我的资产(元)',
                      style: TextStyle(fontSize: 15, color: Color(0xFF5B5B5B)),
                    ),
                    const SizedBox(width: 6),
                    const DemoHotspot(
                      label: '资产显隐',
                      child: Icon(
                        Icons.visibility_outlined,
                        size: 16,
                        color: Color(0xFF8A8A8A),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: PixColors.badge,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '收益有更新(11-15)',
                      style: TextStyle(fontSize: 12, color: Color(0xFF6B6B6B)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          total,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: PixColors.textMain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      '0.00',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF555555),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Icon(
                  Icons.expand_more,
                  size: 18,
                  color: PixColors.textSub,
                ),
              ],
            ),
          ),
          DemoHotspot(
            label: '风险测评',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xFFF7F7F7),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Text(
                      '您的风测已过期，重新测评不影响交易',
                      style: TextStyle(fontSize: 13, color: Color(0xFF777777)),
                    ),
                  ),
                  Text(
                    '去看看',
                    style: TextStyle(fontSize: 13, color: Color(0xFF999999)),
                  ),
                  Icon(Icons.chevron_right, size: 16, color: PixColors.textSub),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 金橙福利社 ────────────────────────────────────────────
class _WelfareCard extends StatelessWidget {
  static const _items = [
    ('灵活宝', Icons.savings_outlined),
    ('存款', Icons.account_balance_wallet_outlined),
    ('理财', Icons.currency_yuan),
    ('基金', Icons.show_chart),
    ('黄金', Icons.workspace_premium_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return _pixCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          DemoHotspot(
            label: '金橙福利社',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFF4E3), Color(0xFFFFFBF4)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.stars_rounded, size: 20, color: Color(0xFFE8801F)),
                  SizedBox(width: 6),
                  Text(
                    '金橙福利社',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6B4A1D),
                    ),
                  ),
                  Spacer(),
                  Text(
                    '天天可领10积分',
                    style: TextStyle(fontSize: 13, color: Color(0xFF8B6A3E)),
                  ),
                  Icon(Icons.chevron_right, size: 16, color: Color(0xFFB79B76)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 8),
            child: Row(
              children: [
                for (final e in _items)
                  Expanded(
                    child: DemoHotspot(
                      label: e.$1,
                      child: Column(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F8FC),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              e.$2,
                              size: 24,
                              color: const Color(0xFF34558B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            e.$1,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF333333),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 18,
                  height: 3,
                  decoration: BoxDecoration(
                    color: PixColors.brand,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 18,
                  height: 3,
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
}

// ── 重磅资讯行 ────────────────────────────────────────────
class _NewsRow extends StatelessWidget {
  const _NewsRow();

  @override
  Widget build(BuildContext context) {
    return _pixCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: DemoHotspot(
        label: '重磅资讯',
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: PixColors.badge,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '重磅',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '小家电板块涨幅超',
                      style: TextStyle(fontSize: 14, color: Color(0xFF333333)),
                    ),
                    TextSpan(
                      text: '2.82%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: PixColors.badge,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              '百宝箱',
              style: TextStyle(fontSize: 12, color: Color(0xFF777777)),
            ),
            const Icon(Icons.chevron_right, size: 16, color: PixColors.textSub),
          ],
        ),
      ),
    );
  }
}

// ── 财富精选 ──────────────────────────────────────────────
class _WealthPicks extends StatelessWidget {
  const _WealthPicks();

  @override
  Widget build(BuildContext context) {
    const tabs = ['财富精选', '领取福利', '理财好品', '优选基金'];
    return _pixCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: DemoHotspot(
                    label: tabs[i],
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == 0
                            ? const Color(0xFFF1F5FF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        tabs[i],
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: i == 0
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: i == 0
                              ? PixColors.textMain
                              : const Color(0xFF666666),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Expanded(
                child: _RateTile(
                  title: '周周安',
                  tag: '稳健低波',
                  rate: '4.09%',
                  sub: '近三月年化',
                  red: true,
                ),
              ),
              SizedBox(width: 6),
              Expanded(
                child: _RateTile(
                  title: '季季安',
                  rate: '3.69%',
                  sub: '近六月年化',
                  red: true,
                ),
              ),
              SizedBox(width: 6),
              Expanded(
                child: _RateTile(
                  title: '半年安',
                  rate: '4.99%',
                  sub: '成立以来年化…',
                  red: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: _RateTile(title: '年年安', rate: '2.42%', sub: '业绩比较基准'),
              ),
              SizedBox(width: 6),
              Expanded(
                child: _RateTile(title: '久久安', rate: '2.50%', sub: '业绩比较基准'),
              ),
              SizedBox(width: 6),
              Expanded(
                child: _RateTile(
                  title: '精选理财',
                  tag: '理财',
                  rate: '1.4326%',
                  sub: '七日年化',
                  red: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RateTile extends StatelessWidget {
  const _RateTile({
    required this.title,
    required this.rate,
    required this.sub,
    this.tag,
    this.red = false,
  });

  final String title;
  final String rate;
  final String sub;
  final String? tag;
  final bool red;

  @override
  Widget build(BuildContext context) {
    return DemoHotspot(
      label: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF444444),
                  ),
                ),
              ),
              if (tag != null) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0DE),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    tag!,
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFFC9862B),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              rate,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: red ? const Color(0xFFD9482B) : PixColors.textMain,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: PixColors.textSub),
          ),
        ],
      ),
    );
  }
}

// ── 活钱管理 ──────────────────────────────────────────────
class _CashManagement extends StatelessWidget {
  const _CashManagement();

  @override
  Widget build(BuildContext context) {
    return _pixCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '活钱管理  ',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: PixColors.textMain,
                  ),
                ),
                TextSpan(
                  text: '主投银行存款等货币市场工具',
                  style: TextStyle(fontSize: 12, color: PixColors.textSub),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          DemoHotspot(
            label: '上银理财易精灵18号B',
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7FC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '1.5054%',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFD9482B),
                            ),
                          ),
                          Text(
                            '七日年化',
                            style: TextStyle(
                              fontSize: 12,
                              color: PixColors.textSub,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '上银理财易精灵18号B',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: PixColors.textMain,
                              ),
                            ),
                            SizedBox(height: 3),
                            Icon(
                              Icons.add_box_outlined,
                              size: 14,
                              color: PixColors.textSub,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: PixColors.textSub, width: 0.5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const Text(
                      '代销',
                      style: TextStyle(fontSize: 9, color: PixColors.textSub),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3D3A0),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: const Text(
                              '正',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Center(
                    child: Text(
                      '该产品近7日均为正收益',
                      style: TextStyle(fontSize: 10, color: PixColors.textSub),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _MiniProduct(
                  title: '快赎1万元',
                  name: '安心天天...',
                  rate: '1.4326%',
                  sub: '七日年化',
                ),
              ),
              Expanded(
                child: _MiniProduct(
                  title: '可消费支付',
                  name: '灵活宝',
                  rate: '1.8905%',
                  sub: '最高七日年化',
                ),
              ),
              Expanded(
                child: _MiniProduct(
                  title: 'T+1到账',
                  name: '光大理财...',
                  rate: '2.8049%',
                  sub: '七日年化',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const DemoHotspot(
            label: '查看更多',
            child: Center(
              child: Text(
                '查看更多',
                style: TextStyle(fontSize: 13, color: PixColors.textSub),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniProduct extends StatelessWidget {
  const _MiniProduct({
    required this.title,
    required this.name,
    required this.rate,
    required this.sub,
  });

  final String title;
  final String name;
  final String rate;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return DemoHotspot(
      label: title,
      child: Column(
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: PixColors.textMain,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: PixColors.textSub),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              rate,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFFD9482B),
              ),
            ),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: PixColors.textSub),
          ),
        ],
      ),
    );
  }
}

// ── 稳健优选 ──────────────────────────────────────────────
class _SteadyChoice extends StatelessWidget {
  const _SteadyChoice();

  @override
  Widget build(BuildContext context) {
    const chips = ['精选', '1个月内', '1-3个月', '3个月+'];
    return _pixCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '稳健优选  ',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: PixColors.textMain,
                  ),
                ),
                TextSpan(
                  text: '主投债券等固收资产',
                  style: TextStyle(fontSize: 12, color: PixColors.textSub),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < chips.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: DemoHotspot(
                    label: chips[i],
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == 0
                            ? const Color(0xFFFFEFE3)
                            : Colors.transparent,
                        border: i == 0
                            ? null
                            : Border.all(color: const Color(0xFFE5E5E5)),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        chips[i],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: i == 0
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: i == 0
                              ? PixColors.brand
                              : const Color(0xFF555555),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          DemoHotspot(
            label: '灵活成长添利',
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF8F4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '理财 | 灵活成长添利日开60天持有11号A',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: PixColors.textMain,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.add_box_outlined,
                        size: 14,
                        color: PixColors.textSub,
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '4.09%',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFD9482B),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '最低持有60天',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: PixColors.textMain,
                          ),
                        ),
                      ),
                      _GoSeeButton(),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(
                    '成立以来年化(…  1元起购|R2中低风险|代销',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: PixColors.textSub),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final label in const ['精选理财', '精选基金', '精选存款'])
                Expanded(
                  child: DemoHotspot(
                    label: label,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0DE),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFFC9862B),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoSeeButton extends StatelessWidget {
  const _GoSeeButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: const BoxDecoration(
        color: PixColors.brand,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: const Text(
        '去看看',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

// ── 底部行情条 ────────────────────────────────────────────
class _MarketTicker extends StatelessWidget {
  const _MarketTicker();

  @override
  Widget build(BuildContext context) {
    return DemoHotspot(
      label: '行情',
      child: Container(
        color: PixColors.card,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: const Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '深证成指',
                      style: TextStyle(fontSize: 11, color: PixColors.textMain),
                    ),
                    SizedBox(width: 4),
                    Text(
                      '10690.78 -2.53%',
                      style: TextStyle(fontSize: 11, color: Color(0xFF2E9E5B)),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 6),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '热门板块',
                      style: TextStyle(fontSize: 11, color: PixColors.textMain),
                    ),
                    SizedBox(width: 4),
                    Text(
                      '城商行 +2.20%',
                      style: TextStyle(fontSize: 11, color: Color(0xFFD9482B)),
                    ),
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
