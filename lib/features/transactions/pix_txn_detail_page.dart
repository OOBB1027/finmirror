import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart' show Txn;
import '../../data/providers.dart';
import '../edit/edit_pin_service.dart';
import '../edit/edit_services.dart';
import '../ledger/pix_ledger_page.dart' show PixFmt;
import '../../shared/widgets/two_finger_long_press.dart';
import '../../theme/pix_tokens.dart';

final _pixTxnDetailByIdProvider = FutureProvider.family<Txn?, String>(
  (ref, id) => ref.watch(repositoryProvider).txnById(id),
);

/// 交易详情页（场景01 图09）。
/// 白卡(分类图标+分类名 / 大字 ±金额(长按「编辑」→口令门禁) / 余额) +
/// 字段组1(交易时间到秒 / 交易账户) + 字段组2(对方户名/对方账户/对方银行/交易摘要) +
/// 字段组3(流水号 / 交易分类可点改 / 备注灰字占位) +
/// 「查看往来交易」「交易查询指引」蓝链 + 话费自动充促销卡(自制占位)。
class PixTxnDetailPage extends ConsumerStatefulWidget {
  const PixTxnDetailPage({super.key, required this.txnId});
  final String txnId;

  @override
  ConsumerState<PixTxnDetailPage> createState() => _PixTxnDetailPageState();
}

class _PixTxnDetailPageState extends ConsumerState<PixTxnDetailPage> {
  /// 金额区编辑：先过口令门禁（§三触发面），通过后进入编辑表单。
  Future<void> _editAmount() async {
    final ok = await requestAmountEditUnlock(context, ref);
    if (!ok || !mounted) return;
    await Navigator.of(context).pushNamed('/edit-txn', arguments: widget.txnId);
    if (!mounted) return;
    invalidateData(ref);
    ref.invalidate(_pixTxnDetailByIdProvider(widget.txnId));
  }

  /// 交易分类可点改（不涉金额，免口令）：选择后直接落库。
  Future<void> _editCategory(Txn t) async {
    final cats = ref.read(categoriesProvider).value ?? const [];
    final kind = categoryKindOf(t.direction);
    final choices = [
      for (final c in cats)
        if (c.kind == kind || c.kind == 'both') c,
    ];
    final picked = await showModalBottomSheet<String?>(
      context: context,
      backgroundColor: PixColors.card,
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: 320,
          child: ListView(
            children: [
              ListTile(
                title: const Text('取消分类'),
                onTap: () => Navigator.pop(ctx, ''),
              ),
              for (final c in choices)
                ListTile(
                  title: Text(c.name),
                  trailing: t.categoryId == c.id
                      ? const Icon(
                          Icons.check,
                          size: 18,
                          color: PixColors.chipActiveText,
                        )
                      : null,
                  onTap: () => Navigator.pop(ctx, c.id),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    final repo = ref.read(repositoryProvider);
    await repo.updateTxnCategoryAndNote(
      t.id,
      categoryId: picked.isEmpty ? null : picked,
      clearCategory: picked.isEmpty,
    );
    if (!mounted) return;
    invalidateData(ref);
    ref.invalidate(_pixTxnDetailByIdProvider(widget.txnId));
  }

  @override
  Widget build(BuildContext context) {
    final txnAsync = ref.watch(_pixTxnDetailByIdProvider(widget.txnId));
    final t = txnAsync.value;
    return Scaffold(
      backgroundColor: PixColors.pageBg,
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
          '交易详情',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: PixColors.textMain,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(
              Icons.support_agent,
              size: 22,
              color: PixColors.textMain,
            ),
          ),
        ],
      ),
      body: txnAsync.isLoading && t == null
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : t == null
          ? const Center(
              child: Text(
                '未找到该笔流水',
                style: TextStyle(fontSize: 14, color: PixColors.textSub),
              ),
            )
          : _body(context, t),
    );
  }

  Widget _body(BuildContext context, Txn t) {
    final cats = ref.watch(categoryMapProvider).value ?? const {};
    final cat = cats[t.categoryId];
    final catLabel =
        cat?.name ?? (t.note?.isNotEmpty ?? false ? t.note! : '其他');
    final d = DateTime.fromMillisecondsSinceEpoch(t.occurredAt);
    String two(int n) => n.toString().padLeft(2, '0');
    final time =
        '${d.year}-${two(d.month)}-${two(d.day)} '
        '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
    final seed = t.id.hashCode.toUnsigned(32);
    final serial =
        '${d.year % 100}${two(d.month)}${two(d.day)}'
        '26112${(seed % 100000000).toString().padLeft(8, '0')}434';

    // 对方银行/对方账户与转账详情页（pix_transfer_detail_page）同口径：
    // counterparty「转给-X-银行…」按 '-' 拆分取银行段；解析不出显示 —，
    // 不写死「平安银行」，也不用 seed 编造对方账户（评审 r2 P2-1）。
    final cpParts = (t.counterparty ?? '').split('-');
    final bankName = cpParts.length >= 3 && cpParts[2].trim().isNotEmpty
        ? cpParts[2].trim()
        : '—';
    final acct = (t.counterpartyAcct ?? '').trim();
    final counterAcct = acct.isEmpty ? '—' : acct;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
      children: [
        // 白卡：分类 / 大字金额(双指长按编辑→口令) / 余额
        Container(
          padding: const EdgeInsets.symmetric(vertical: 22),
          decoration: BoxDecoration(
            color: PixColors.card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _catIcon(t),
                  const SizedBox(width: 6),
                  Text(
                    catLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      color: PixColors.textSub,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TwoFingerLongPress(
                onTwoFingerLongPress: _editAmount,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${t.amountMinor < 0 ? "-" : "+"}${PixFmt.thousands(t.amountMinor).substring(1)}',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: PixColors.amount,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: PixColors.textSub,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t.balanceAfterMinor == null
                    ? '余额 —'
                    : '余额 ${PixFmt.thousands(t.balanceAfterMinor!).substring(1)}',
                style: const TextStyle(fontSize: 14, color: PixColors.textSub),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // 字段组1
        _card([_field('交易时间', time), _field('交易账户', '储蓄卡6230 **** **** 4468')]),
        const SizedBox(height: 10),
        // 字段组2
        _card([
          _field('对方户名', t.counterparty ?? '—'),
          _field('对方账户', counterAcct),
          _field('对方银行', bankName),
          _field('交易摘要', catLabel),
        ]),
        const SizedBox(height: 10),
        // 字段组3：流水号 / 交易分类(可点改) / 备注占位
        _card([
          _field('流水号', serial),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _editCategory(t),
            child: _fieldRow(
              '交易分类',
              Row(
                children: [
                  Text(
                    catLabel,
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
            ),
          ),
          _fieldRow(
            '备注',
            Text(
              (t.note?.isNotEmpty ?? false) ? t.note! : '记录生活点滴（仅自己可见）',
              style: TextStyle(
                fontSize: 15,
                color: (t.note?.isNotEmpty ?? false)
                    ? PixColors.textMain
                    : PixColors.textSub,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toast('演示数据无同对方往来流水'),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 16,
                        color: Color(0xFF3A6EA8),
                      ),
                      SizedBox(width: 4),
                      Text(
                        '查看往来交易',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF3A6EA8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toast('交易查询指引：可在设置→导入中心重新导入账单'),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 16,
                        color: Color(0xFF3A6EA8),
                      ),
                      SizedBox(width: 4),
                      Text(
                        '交易查询指引',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF3A6EA8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ]),
        const SizedBox(height: 10),
        // 话费自动充促销卡（自制几何占位，不临摹）
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _toast('存储空间不够，请释放手机空间'),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            decoration: BoxDecoration(
              color: PixColors.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '话费自动充',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: PixColors.textMain,
                        ),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '省钱新服务 ',
                            style: TextStyle(
                              fontSize: 13,
                              color: PixColors.textSub,
                            ),
                          ),
                          _GoTag(),
                        ],
                      ),
                    ],
                  ),
                ),
                // 手机+信号几何占位
                SizedBox(
                  width: 72,
                  height: 64,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 34,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFAFCBEF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const Positioned(
                        top: 0,
                        right: 8,
                        child: Icon(
                          Icons.wifi_tethering,
                          size: 16,
                          color: Color(0xFF6E9BD8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _card(List<Widget> children) => Container(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
    decoration: BoxDecoration(
      color: PixColors.card,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  Widget _field(String label, String value) => _fieldRow(
    label,
    Text(
      value,
      style: const TextStyle(fontSize: 15, color: PixColors.textMain),
    ),
  );

  Widget _fieldRow(String label, Widget value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 84,
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: PixColors.textSub),
          ),
        ),
        Expanded(child: value),
      ],
    ),
  );

  Widget _catIcon(Txn t) {
    final ic = switch (t.direction) {
      'income' => Icons.receipt_long_outlined,
      'refund' => Icons.assignment_return_outlined,
      'transfer' => Icons.swap_horiz,
      _ => Icons.shopping_bag_outlined,
    };
    return Icon(ic, size: 22, color: PixColors.textSub);
  }
}

class _GoTag extends StatelessWidget {
  const _GoTag();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: PixColors.brand,
      borderRadius: BorderRadius.circular(9),
    ),
    child: const Text(
      'GO ›',
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
  );
}
