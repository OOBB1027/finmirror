import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../shared/widgets/demo_toast.dart';
import '../../theme/pix_tokens.dart';

/// 账户总览页（场景02，图01）——深蓝资产卡 + 四入口(明细/转账/领338元/投资理财)
/// + 持有资产四宫格 + 信用卡/贷款卡。
/// 「明细」→/pix-ledger（同场景01），「转账」→/pix-transfers（场景03）。
/// 礼盒/100万插画按规格§六用自制几何占位，不临摹。
class PixOverviewPage extends ConsumerWidget {
  const PixOverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(assetSummaryProvider).value?.totalAssetsMinor ?? 0;
    return Scaffold(
      backgroundColor: PixColors.pageBg,
      appBar: AppBar(
        backgroundColor: PixColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          '账户总览',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: PixColors.textMain,
          ),
        ),
        actions: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showDemoNotOpen(context, '银行卡'),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '银行卡',
                style: TextStyle(fontSize: 15, color: PixColors.textMain),
              ),
            ),
          ),
          const SizedBox(width: 14),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showDemoNotOpen(context, '更多'),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Icon(
                Icons.more_horiz,
                size: 22,
                color: PixColors.textMain,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
        children: [
          _assetCard(context, total),
          const SizedBox(height: 8),
          _fourEntries(context),
          const SizedBox(height: 8),
          _holdingsCard(context, total),
          const SizedBox(height: 8),
          _creditCard(context),
          const SizedBox(height: 8),
          _loanCard(context),
        ],
      ),
    );
  }

  // ── 深蓝资产卡 ─────────────────────────────────────────
  Widget _assetCard(BuildContext context, int totalMinor) {
    final total = PixFmtPlain.thousandsNum(totalMinor);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B3A67), Color(0xFF232F55)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                '我的资产(元)',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              SizedBox(width: 6),
              Icon(Icons.visibility_outlined, size: 16, color: Colors.white54),
              Spacer(),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    '昨日收益(11-15)',
                    style: TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pushNamed('/pix-assets'),
                  child: Row(
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            total,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 22,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ),
              ),
              const Text(
                '0.00',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      Navigator.of(context).pushNamed('/pix-transfers'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text(
                            '可用余额',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                          Icon(
                            Icons.info_outline,
                            size: 13,
                            color: Colors.white54,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            total,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: Colors.white70,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Text(
                          '近期待还',
                          style: TextStyle(fontSize: 13, color: Colors.white70),
                        ),
                        Icon(
                          Icons.info_outline,
                          size: 13,
                          color: Colors.white54,
                        ),
                      ],
                    ),
                    SizedBox(height: 2),
                    Text(
                      '0.00',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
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

  // ── 四入口：明细 / 转账 / 领338元(特邀礼) / 投资理财 ────
  Widget _fourEntries(BuildContext context) {
    Widget entry(Widget child, {VoidCallback? onTap}) => Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(height: 54, child: Center(child: child)),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          entry(
            _label(Icons.description_outlined, '明细'),
            onTap: () => Navigator.of(context).pushNamed('/pix-ledger'),
          ),
          entry(
            _label(Icons.swap_horiz, '转账'),
            onTap: () => Navigator.of(context).pushNamed('/pix-transfers'),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDemoNotOpen(context, '领338元'),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    height: 54,
                    child: Center(child: _label(Icons.card_giftcard, '领338元')),
                  ),
                  Positioned(top: 2, right: 6, child: _cornerTag('特邀礼')),
                ],
              ),
            ),
          ),
          entry(
            _label(Icons.trending_up, '投资理财'),
            onTap: () => showDemoNotOpen(context, '投资理财'),
          ),
        ],
      ),
    );
  }

  // FittedBox：窄屏下图标+文字整体等比缩小，避免四宫格溢出。
  Widget _label(IconData icon, String text) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: PixColors.textMain),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(fontSize: 15, color: PixColors.textMain),
        ),
      ],
    ),
  );

  Widget _cornerTag(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
    decoration: BoxDecoration(
      color: PixColors.badge,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(text, style: const TextStyle(fontSize: 9, color: Colors.white)),
  );

  // ── 持有资产四宫格 ─────────────────────────────────────
  Widget _holdingsCard(BuildContext context, int totalMinor) {
    final total = PixFmtPlain.thousandsNum(totalMinor);
    Widget cell(String title, {String? value, String? tail, String? sub}) =>
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pushNamed('/pix-assets'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        color: PixColors.textMain,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: PixColors.textSub,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (value != null)
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: PixColors.amount,
                    ),
                  ),
                if (sub != null)
                  Row(
                    children: [
                      // 金币几何占位（规格§六：素材一律自制占位）。
                      Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF5A623),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.savings_outlined,
                          size: 9,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        sub,
                        style: const TextStyle(
                          fontSize: 13,
                          color: PixColors.textSub,
                        ),
                      ),
                    ],
                  ),
                if (tail != null)
                  Text(
                    tail,
                    style: const TextStyle(
                      fontSize: 13,
                      color: PixColors.textSub,
                    ),
                  ),
              ],
            ),
          ),
        );
    final half = (MediaQuery.of(context).size.width - 16) / 2;
    return Container(
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 4),
            child: Row(
              children: [
                const Text(
                  '持有资产',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: PixColors.textMain,
                  ),
                ),
                const Icon(
                  Icons.info_outline,
                  size: 15,
                  color: PixColors.textSub,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pushNamed('/pix-assets'),
                  child: const Row(
                    children: [
                      Text(
                        '我的总资产',
                        style: TextStyle(
                          fontSize: 14,
                          color: PixColors.textSub,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: PixColors.textSub,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              SizedBox(
                width: half,
                child: cell('活期余额', value: total),
              ),
              Container(width: 0.6, height: 64, color: PixColors.divider),
              Expanded(child: cell('灵活宝', sub: '能计收益又能花')),
            ],
          ),
          Container(height: 0.6, color: PixColors.divider),
          Row(
            children: [
              SizedBox(
                width: half,
                child: cell('存款', tail: '本金保证 当日起息'),
              ),
              Container(width: 0.6, height: 64, color: PixColors.divider),
              Expanded(child: cell('理财', tail: '追求更高收益')),
            ],
          ),
          Container(height: 0.6, color: PixColors.divider),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showDemoNotOpen(context, '展开持有资产'),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: Icon(
                  Icons.expand_more,
                  size: 22,
                  color: PixColors.textSub,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 信用卡卡（礼盒插画用几何占位）──────────────────────
  Widget _creditCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      '信用卡',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: PixColors.textMain,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showDemoNotOpen(context, '更多精彩内容'),
                      child: const Row(
                        children: [
                          Text(
                            '更多精彩内容',
                            style: TextStyle(
                              fontSize: 13,
                              color: PixColors.textSub,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: PixColors.textSub,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: PixColors.textMain,
                    ),
                    children: [
                      TextSpan(text: '您有'),
                      TextSpan(
                        text: '338元立减券包',
                        style: TextStyle(color: PixColors.brand),
                      ),
                      TextSpan(text: '待领取'),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '特邀客户专享好礼',
                  style: TextStyle(fontSize: 13, color: PixColors.textSub),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showDemoNotOpen(context, '立即领取'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FE),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Text(
                      '立即领取',
                      style: TextStyle(fontSize: 13, color: Color(0xFF3A6EA8)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // 礼盒几何占位：红盒 + 金色「338元」标（不临摹原插画）。
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 22),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6453A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 34),
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7B455),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Text(
                  '立减金\n338元',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB03A2E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 贷款卡（100万插画用几何占位）───────────────────────
  Widget _loanCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: PixColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      '贷款',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: PixColors.textMain,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showDemoNotOpen(context, '更多产品'),
                      child: const Row(
                        children: [
                          Text(
                            '更多产品',
                            style: TextStyle(
                              fontSize: 13,
                              color: PixColors.textSub,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: PixColors.textSub,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  '个人借钱至高100万',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: PixColors.textMain,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '年利率(单利)3.85%起',
                  style: TextStyle(fontSize: 13, color: PixColors.textSub),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showDemoNotOpen(context, '立即申请'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FE),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Text(
                      '立即申请',
                      style: TextStyle(fontSize: 13, color: Color(0xFF3A6EA8)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // 100万几何占位：金色大字 + 手机轮廓（不临摹原插画）。
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Positioned(
                  right: 4,
                  top: 14,
                  child: Container(
                    width: 34,
                    height: 62,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2F3B52),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const Text(
                  '100万',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFF0A93B),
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

/// 本地千分位（不带 ¥，卡上显示 4,580.87 样式）。
abstract final class PixFmtPlain {
  static String thousandsNum(int minor) {
    final v = minor.abs() / 100.0;
    final s = v.toStringAsFixed(2);
    final dot = s.indexOf('.');
    final intPart = s.substring(0, dot);
    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      buf.write(intPart[i]);
      final remain = intPart.length - 1 - i;
      if (remain > 0 && remain % 3 == 0) buf.write(',');
    }
    return '$buf.${s.substring(dot + 1)}';
  }
}
