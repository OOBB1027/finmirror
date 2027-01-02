import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../theme/pix_tokens.dart';
import 'edit_services.dart';

/// 金额编辑表单页（口令门禁后进入）。入口保证已解锁：
/// - 编辑模式 args=txnId；新建（记账）模式 args=`new:<accountId>`。
/// 字段：金额(元,两位小数,必填) / 方向 / 日期 / 分类 / 备注(+新建的对方户名)。
/// 保存调 editTxnAmount（含余额级联）或 insertManualTxn（新建），
/// 保存后 invalidate 数据 provider 并返回。
class EditTxnPage extends ConsumerStatefulWidget {
  const EditTxnPage({super.key, required this.txnId});
  final String txnId;

  @override
  ConsumerState<EditTxnPage> createState() => _EditTxnPageState();
}

class _EditTxnPageState extends ConsumerState<EditTxnPage> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _counterparty = TextEditingController();
  String _direction = 'expense';
  DateTime _date = DateTime.now();
  String? _categoryId;
  bool _loading = true;
  bool _loadFailed = false;
  bool _saving = false;
  String _error = '';

  bool get _isNew => editTxnIsNew(widget.txnId);
  String? get _newAccountId => editTxnNewAccountId(widget.txnId);

  @override
  void initState() {
    super.initState();
    if (!_isNew) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    } else {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _counterparty.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final txn =
        await ref.read(editTxnProvider(editTxnIdPart(widget.txnId)).future);
    if (!mounted) return;
    if (txn == null) {
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
      return;
    }
    _originalOccurredMs = txn.occurredAt;
    _amount.text = (txn.amountMinor.abs() / 100).toStringAsFixed(2);
    _note.text = txn.note ?? '';
    _counterparty.text = txn.counterparty ?? '';
    setState(() {
      _direction = txn.direction;
      _date = DateTime.fromMillisecondsSinceEpoch(txn.occurredAt);
      _categoryId = txn.categoryId;
      _loading = false;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final minor = parseAmountField(_amount.text);
    if (minor == null || minor == 0) {
      setState(() => _error = '请输入有效金额（元，最多两位小数）');
      return;
    }
    final signed = editSignedAmount(minor, _direction);
    // 保留原时刻（时/分/秒），只改年月日；新建取当天 12:00。
    final occurredAt = _isNew
        ? DateTime(_date.year, _date.month, _date.day, 12).millisecondsSinceEpoch
        : _dateOfExisting();

    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      final repo = ref.read(repositoryProvider);
      if (_isNew) {
        await repo.insertManualTxn(
          accountId: _newAccountId!,
          occurredAt: occurredAt,
          amountMinor: signed,
          direction: _direction,
          counterparty: _counterparty.text.trim().isEmpty
              ? null
              : _counterparty.text.trim(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          categoryId: _categoryId,
        );
      } else {
        final id = editTxnIdPart(widget.txnId);
        await repo.editTxnAmount(
          id,
          newAmountMinor: signed,
          direction: _direction,
          occurredAt: occurredAt,
        );
        await repo.updateTxnCategoryAndNote(
          id,
          note: _note.text.trim(),
          categoryId: _categoryId,
          clearCategory: _categoryId == null,
        );
      }
      invalidateData(ref);
      if (mounted) Navigator.of(context).maybePop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = '保存失败：$e';
        });
      }
    }
  }

  /// 编辑模式：日期组件只带年月日，拼回原流水的时分秒。
  int _dateOfExisting() {
    final old = DateTime.fromMillisecondsSinceEpoch(
        _originalOccurredMs ?? DateTime.now().millisecondsSinceEpoch);
    return DateTime(_date.year, _date.month, _date.day, old.hour, old.minute,
            old.second)
        .millisecondsSinceEpoch;
  }

  int? _originalOccurredMs;

  @override
  Widget build(BuildContext context) {
    final categories =
        ref.watch(categoriesProvider).value ?? const [];
    final cats = categoryChoices(categories, _direction);

    return Scaffold(
      backgroundColor: PixColors.pageBg,
      appBar: AppBar(
        backgroundColor: PixColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(_isNew ? '记账' : '编辑金额',
            style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: PixColors.textMain)),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? '保存中' : '保存',
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: PixColors.brand)),
          ),
        ],
      ),
      body: _loadFailed
          ? const Center(
              child: Text('未找到该笔流水',
                  style:
                      TextStyle(fontSize: 14, color: PixColors.textSub)))
          : _loading
              ? const Center(
                  child: CupertinoActivityIndicator())
              : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _card([
                  _label('金额（元）'),
                  CupertinoLikeField(
                    controller: _amount,
                    placeholder: '0.00',
                    keyboard: const TextInputType.numberWithOptions(
                        decimal: true),
                  ),
                  const SizedBox(height: 12),
                  _label('方向'),
                  _directionChips(),
                  const SizedBox(height: 12),
                  _label('日期'),
                  _dateRow(),
                  if (_isNew) ...[
                    const SizedBox(height: 12),
                    _label('对方户名'),
                    CupertinoLikeField(
                        controller: _counterparty, placeholder: '选填'),
                  ],
                  const SizedBox(height: 12),
                  _label('分类'),
                  _categoryDropdown(cats),
                  const SizedBox(height: 12),
                  _label('备注'),
                  CupertinoLikeField(
                      controller: _note, placeholder: '记录生活点滴（仅自己可见）'),
                ]),
                if (_error.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(_error,
                      style: const TextStyle(color: PixColors.badge)),
                ],
              ],
            ),
    );
  }

  Widget _card(List<Widget> children) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PixColors.card,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );

  Widget _label(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(s,
            style: const TextStyle(
                fontSize: 13, color: PixColors.textSub)),
      );

  Widget _directionChips() {
    const options = [
      ('expense', '支出'),
      ('income', '收入'),
      ('transfer', '转账'),
      ('refund', '退款'),
      ('repay', '还款'),
    ];
    return Wrap(
      spacing: 8,
      children: [
        for (final (value, label) in options)
          GestureDetector(
            onTap: () => setState(() => _direction = value),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _direction == value
                    ? PixColors.chipActiveBg
                    : PixColors.chipBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 13,
                      color: _direction == value
                          ? PixColors.chipActiveText
                          : PixColors.textMain)),
            ),
          ),
      ],
    );
  }

  Widget _dateRow() => GestureDetector(
        onTap: _pickDate,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: PixColors.pageBg,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.centerLeft,
          child: Text(
            '${_date.year}-${_date.month.toString().padLeft(2, '0')}-'
            '${_date.day.toString().padLeft(2, '0')}',
            style: const TextStyle(
                fontSize: 14, color: PixColors.textMain),
          ),
        ),
      );

  Widget _categoryDropdown(List<({String id, String name})> cats) {
    final value =
        cats.any((c) => c.id == _categoryId) ? _categoryId : null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: PixColors.pageBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: value,
          isExpanded: true,
          hint: const Text('未分类',
              style: TextStyle(
                  fontSize: 14, color: PixColors.textSub)),
          items: [
            for (final c in cats)
              DropdownMenuItem(
                value: c.id,
                child: Text(c.name,
                    style: const TextStyle(
                        fontSize: 14, color: PixColors.textMain)),
              ),
          ],
          onChanged: (v) => setState(() => _categoryId = v),
        ),
      ),
    );
  }
}

/// 输入框（沿用编辑壳 Cupertino 观感，Material 端用 TextField 保持键盘行为）。
class CupertinoLikeField extends StatelessWidget {
  const CupertinoLikeField({
    super.key,
    required this.controller,
    this.placeholder,
    this.keyboard,
  });
  final TextEditingController controller;
  final String? placeholder;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: PixColors.pageBg,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        style: const TextStyle(fontSize: 15, color: PixColors.textMain),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle:
              const TextStyle(fontSize: 14, color: PixColors.textSub),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 8, vertical: 10),
        ),
      ),
    );
  }
}
