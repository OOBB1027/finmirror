import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ids.dart';
import '../../core/money.dart';
import '../../core/periods.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../shared/widgets/fm_amount_text.dart';
import '../../shared/widgets/fm_bottom_sheet.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_dialog.dart';
import '../../shared/widgets/fm_toast.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// 交易详情 sheet（C-13）：字段展示 + 备注/分类编辑 + 记住商户。
Future<void> openTransactionDetail(
  BuildContext context,
  String txnId, {
  String? accountMasked,
}) {
  return showFmBottomSheet(
    context,
    title: '交易详情',
    child: TransactionDetailContent(
      txnId: txnId,
      accountMasked: accountMasked,
    ),
  );
}

class TransactionDetailContent extends ConsumerStatefulWidget {
  const TransactionDetailContent({
    super.key,
    required this.txnId,
    this.accountMasked,
  });

  final String txnId;
  final String? accountMasked;

  @override
  ConsumerState<TransactionDetailContent> createState() =>
      _TransactionDetailContentState();
}

class _TransactionDetailContentState
    extends ConsumerState<TransactionDetailContent> {
  final TextEditingController _note = TextEditingController();
  Txn? _txn;
  String? _categoryId;
  bool _remember = false;
  bool _saving = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    ref.read(repositoryProvider).txnById(widget.txnId).then((txn) {
      if (!mounted) return;
      setState(() {
        _txn = txn;
        _note.text = txn?.note ?? '';
        _categoryId = txn?.categoryId;
        _loaded = true;
      });
    });
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    if (!_loaded) {
      return const Padding(
        padding: EdgeInsets.all(FmSpace.s32),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }
    final txn = _txn;
    if (txn == null) {
      return Padding(
        padding: const EdgeInsets.all(FmSpace.s16),
        child: Text(
          '该交易不存在或已删除',
          style: FmText.bodyS.copyWith(color: palette.textSecondary),
        ),
      );
    }
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    Category? category;
    for (final c in categories) {
      if (c.id == _categoryId) {
        category = c;
        break;
      }
    }
    final isIncome = txn.amountMinor > 0 || txn.direction == 'refund';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: FmAmountText(
            valueMinor: txn.amountMinor,
            style: FmText.display,
            sign: FmAmountSign.always,
            tone: txn.direction == 'transfer'
                ? FmAmountTone.neutral
                : (isIncome ? FmAmountTone.income : FmAmountTone.expense),
          ),
        ),
        const SizedBox(height: FmSpace.s16),
        _InfoRow(label: '交易类型', value: txn.type ?? '—'),
        _InfoRow(
          label: '分类',
          value: category?.name ?? (isIncome ? '其他收入' : '其他支出'),
        ),
        _InfoRow(label: '对方户名', value: txn.counterparty ?? '—'),
        _InfoRow(
          label: '交易时间',
          value: formatDetailTime(txn.occurredAt),
        ),
        if (txn.counterpartyAcct != null && txn.counterpartyAcct!.isNotEmpty)
          _InfoRow(label: '对方账户', value: txn.counterpartyAcct!),
        if (widget.accountMasked != null)
          _InfoRow(label: '卡号', value: widget.accountMasked!),
        _InfoRow(label: '交易单号', value: txn.id),
        if (txn.balanceAfterMinor != null)
          _InfoRow(
            label: '交易后余额',
            value: formatMinor(txn.balanceAfterMinor!),
          ),
        const SizedBox(height: FmSpace.s8),
        Text(
          '备注',
          style: FmText.caption.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: FmSpace.s4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: FmSpace.s12),
          decoration: BoxDecoration(
            color: palette.surfaceAlt,
            borderRadius: BorderRadius.circular(FmRadius.s),
          ),
          child: CupertinoTextField(
            controller: _note,
            maxLines: 2,
            minLines: 1,
            maxLength: 200,
            padding: const EdgeInsets.symmetric(vertical: FmSpace.s8),
            decoration: const BoxDecoration(),
            placeholder: '添加备注',
            style: FmText.body.copyWith(color: palette.textPrimary),
            placeholderStyle:
                FmText.bodyS.copyWith(color: palette.textTertiary),
          ),
        ),
        const SizedBox(height: FmSpace.s8),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _pickCategory,
          child: _InfoRow(
            label: '修改分类',
            value: category?.name ?? '请选择',
            action: true,
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _remember = !_remember),
          child: Row(
            children: [
              Icon(
                _remember
                    ? CupertinoIcons.checkmark_square_fill
                    : CupertinoIcons.square,
                size: 18,
                color: _remember ? palette.primary : palette.textTertiary,
              ),
              const SizedBox(width: FmSpace.s8),
              Text(
                '记住该商户',
                style: FmText.bodyS.copyWith(color: palette.textPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(height: FmSpace.s16),
        FmButton(
          label: '保存',
          expanded: true,
          loading: _saving,
          onPressed: _saving ? null : () => _save(txn),
        ),
        const SizedBox(height: FmSpace.s16),
      ],
    );
  }

  Future<void> _pickCategory() async {
    final categories = ref.read(categoriesProvider).value ?? const <Category>[];
    final options = [for (final c in categories) c.name];
    final currentIndex =
        categories.indexWhere((c) => c.id == _categoryId);
    final index = await showFmActionSheet(
      context,
      title: '选择分类',
      options: options,
      selectedIndex: currentIndex < 0 ? null : currentIndex,
    );
    if (index == null) return;
    setState(() => _categoryId = categories[index].id);
  }

  Future<void> _save(Txn txn) async {
    setState(() => _saving = true);
    final repo = ref.read(repositoryProvider);
    await repo.updateTxnCategoryAndNote(
      txn.id,
      note: _note.text.trim(),
      categoryId: _categoryId,
    );
    if (_remember &&
        _categoryId != null &&
        (txn.counterparty ?? '').trim().isNotEmpty) {
      await repo.insertCategoryRule(
        id: newLocalId('rule'),
        pattern: txn.counterparty!.trim(),
        categoryId: _categoryId!,
        now: DateTime.now().millisecondsSinceEpoch,
      );
    }
    if (!mounted) return;
    setState(() => _saving = false);
    invalidateData(ref);
    FmToast.show(context, '保存成功');
    Navigator.of(context).maybePop();
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.action = false,
  });

  final String label;
  final String value;
  final bool action;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(vertical: FmSpace.s8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: palette.divider, width: FmBorder.hairline),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: FmText.bodyS.copyWith(color: palette.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: FmText.bodyS.copyWith(
                color: action ? palette.primary : palette.textPrimary,
              ),
            ),
          ),
          if (action)
            Padding(
              padding: const EdgeInsets.only(left: FmSpace.s4),
              child: Icon(
                CupertinoIcons.chevron_right,
                size: 14,
                color: palette.primary,
              ),
            ),
        ],
      ),
    );
  }
}
