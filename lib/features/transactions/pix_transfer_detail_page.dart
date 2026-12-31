import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart' show Txn;
import '../../data/providers.dart';
import '../edit/edit_pin_service.dart';
import '../ledger/pix_ledger_page.dart' show PixFmt;
import '../../shared/widgets/two_finger_long_press.dart';
import '../../theme/pix_tokens.dart';

final _pixTxnByIdProvider = FutureProvider.family<Txn?, String>(
  (ref, id) => ref.watch(repositoryProvider).txnById(id),
);

/// 转账交易详情页（场景03 图05）。
/// 深蓝卡(交易类型：转账 + 大字金额，金额区「编辑」走口令门禁) +
/// 三段进度(转账申请提交→银联处理中→转账成功，红勾连线带时间) +
/// 「我行已转出…」提示 + 支付会员条 +
/// 字段表(收款人/收款银行+卡号+复制/付款人/付款银行/留言信息/流水号+复制/银联指令号+复制) +
/// 底部「再转一笔」(橙描边)「微信通知收款人」(橙实心)。
/// 收款人 / 收款银行 / 卡号 / 流水号 / 银联指令号直接读交易表字段
/// （counterparty / counterpartyBank / counterpartyAcct / serialNo / unionpayNo）；
/// 旧数据「转给-X-银行」仍按 '-' 拆；没有的值显示「—」，不再按 txnId 编假号。
class PixTransferDetailPage extends ConsumerWidget {
  const PixTransferDetailPage({super.key, required this.txnId});
  final String txnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txn = ref.watch(_pixTxnByIdProvider(txnId)).value;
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
          '转账交易详情',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: PixColors.textMain,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFFF7C46B),
              child: Text(
                '快',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: txn == null
          ? const Center(
              child: Text(
                '未找到该笔流水',
                style: TextStyle(fontSize: 14, color: PixColors.textSub),
              ),
            )
          : _DetailBody(txn: txn, ref: ref),
      bottomNavigationBar: txn == null ? null : _bottomBar(context, txn),
    );
  }

  Widget _bottomBar(BuildContext context, Txn txn) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pushNamed('/pix-transfers'),
              child: Container(
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: PixColors.brand, width: 1.2),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  '再转一笔',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: PixColors.brand,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('演示环境无微信通道')));
              },
              child: Container(
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: PixColors.brand,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  '微信通知收款人',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DetailBody extends ConsumerStatefulWidget {
  const _DetailBody({required this.txn, required this.ref});
  final Txn txn;
  final WidgetRef ref;

  @override
  ConsumerState<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends ConsumerState<_DetailBody> {
  /// 金额区「编辑」：先过口令门禁，通过后进入编辑表单（§三触发面）。
  Future<void> _editAmount() async {
    final ok = await requestAmountEditUnlock(context, widget.ref);
    if (!ok || !mounted) return;
    await Navigator.of(context)
        .pushNamed('/edit-txn', arguments: widget.txn.id);
    if (!mounted) return;
    invalidateData(widget.ref);
    ref.invalidate(_pixTxnByIdProvider(widget.txn.id));
  }

  void _copy(String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$label已复制')));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.txn;
    final d = DateTime.fromMillisecondsSinceEpoch(t.occurredAt);
    String two(int n) => n.toString().padLeft(2, '0');
    final stamp =
        '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';

    // v2 起交易表直接存对方户名 / 对方银行 / 对方账户 / 流水号 / 银联指令号；
    // 旧数据（v1）的「转给-X-银行」整串仍按 '-' 拆兜底。没有就显示「—」。
    final cp = (t.counterparty ?? '').trim();
    final parts = cp.split('-');
    final legacy = parts.length >= 3;
    final payee = legacy ? parts[1] : (cp.isEmpty ? '收款人' : cp);
    final bankRaw = (t.counterpartyBank ?? '').trim();
    final bank = bankRaw.isNotEmpty
        ? bankRaw
        : (legacy && parts[2].trim().isNotEmpty ? parts[2].trim() : '收款银行');
    final acctRaw = (t.counterpartyAcct ?? '').trim();
    final payeeAcct = acctRaw.isEmpty ? '—' : acctRaw;
    final serialRaw = (t.serialNo ?? '').trim();
    final serial = serialRaw.isEmpty ? '—' : serialRaw;
    final upiRaw = (t.unionpayNo ?? '').trim();
    final upi = upiRaw.isEmpty ? '—' : upiRaw;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // 深蓝卡（金额区可编辑 → 口令门禁）
        Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2B3352), Color(0xFF202A48)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '交易类型：${t.direction == 'transfer' ? '转账' : t.direction}',
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 8),
              TwoFingerLongPress(
                onTwoFingerLongPress: _editAmount,
                child: Row(
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${t.amountMinor < 0 ? "-" : "+"}¥${PixFmt.thousands(t.amountMinor).substring(1)}',
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // §三：转账详情金额区是门禁编辑触发面（双指长按/编辑按钮）。
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _editAmount,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white38, width: 0.8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '编辑',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // 三段进度（红勾连线 + 时间）
        _progress(stamp),
        const SizedBox(height: 14),
        const Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: 13,
              color: PixColors.textSub,
              height: 1.6,
            ),
            children: [
              TextSpan(text: '我行已转出，如未到账，可拨打银联客服'),
              TextSpan(
                text: '95516',
                style: TextStyle(color: Color(0xFF3A6EA8)),
              ),
              TextSpan(text: '联系客服'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // 支付会员条
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFDF3E7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.star_border, size: 20, color: PixColors.brand),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '支付会员',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: PixColors.textMain,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '免费领取5-10元立减金等',
                      style: TextStyle(fontSize: 12, color: PixColors.textSub),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: PixColors.brand, width: 1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  '去领取',
                  style: TextStyle(fontSize: 13, color: PixColors.brand),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // 字段表
        _field('收款人', payee),
        _fieldWithCopy('收款银行', '$bank\n$payeeAcct', payeeAcct, context),
        _field('付款人', '李赛'),
        _field('付款银行', '平安银行(4468)'),
        _field('留言信息', t.note ?? ''),
        _fieldWithCopy('流水号', serial, serial, context),
        _fieldWithCopy('银联指令号', upi, upi, context),
      ],
    );
  }

  Widget _progress(String stamp) {
    Widget step(String label, String time) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            border: Border.all(color: PixColors.brand, width: 1.6),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 15, color: PixColors.brand),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: PixColors.textMain,
            ),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            time,
            style: const TextStyle(fontSize: 12, color: PixColors.textSub),
          ),
        ),
      ],
    );
    Widget connector() => Expanded(
      child: Container(
        height: 1.6,
        color: PixColors.brand,
        margin: const EdgeInsets.symmetric(horizontal: 20),
      ),
    );
    return Column(
      children: [
        Row(children: [connector(), connector()]),
        const SizedBox(height: 2),
        Row(
          children: [
            Expanded(child: Center(child: step('转账申请提交', stamp))),
            Expanded(child: Center(child: step('银联处理中', stamp))),
            Expanded(child: Center(child: step('转账成功', stamp))),
          ],
        ),
      ],
    );
  }

  Widget _field(String label, String value) => _row(
    label,
    Text(
      value,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: PixColors.textMain,
      ),
    ),
  );

  Widget _fieldWithCopy(
    String label,
    String display,
    String copyValue,
    BuildContext ctx,
  ) => _row(
    label,
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            display,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: PixColors.textMain,
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _copy(label, copyValue),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: PixColors.chipBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              '复制',
              style: TextStyle(fontSize: 12, color: PixColors.textMain),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _row(String label, Widget value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: PixColors.textSub),
          ),
        ),
        Expanded(child: value),
      ],
    ),
  );
}
