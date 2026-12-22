
import 'package:drift/drift.dart' show Value;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ids.dart';
import '../../core/money.dart';
import '../../core/sha256.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_dialog.dart';
import '../../shared/widgets/fm_nav_bar.dart';
import '../../shared/widgets/fm_section_header.dart';
import '../../shared/widgets/fm_toast.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import 'account_widgets.dart';

/// M2 手动添加 / 编辑账户（替代绑卡五步）。
class AccountEditPage extends ConsumerStatefulWidget {
  const AccountEditPage({super.key, this.accountId});

  final String? accountId;

  @override
  ConsumerState<AccountEditPage> createState() => _AccountEditPageState();
}

class _AccountEditPageState extends ConsumerState<AccountEditPage> {
  final _name = TextEditingController();
  final _number = TextEditingController();
  final _balance = TextEditingController();
  final _limit = TextEditingController();
  final _available = TextEditingController();
  final _billDay = TextEditingController();
  final _repayDay = TextEditingController();

  String _institution = kInstitutions.first;
  String _type = kAccountTypeDebit;
  int _colorIndex = 0;
  bool _ready = false;
  bool _saving = false;
  Account? _editing;

  bool get _isEdit => widget.accountId != null;

  @override
  void initState() {
    super.initState();
    final id = widget.accountId;
    if (id == null) {
      _ready = true;
      return;
    }
    ref.read(repositoryProvider).accountById(id).then((account) {
      if (!mounted) return;
      if (account == null) {
        setState(() => _ready = true);
        return;
      }
      _editing = account;
      _name.text = account.name;
      _institution = account.institution ?? kInstitutions.first;
      _type = account.type;
      _number.text = account.numberMasked ?? '';
      _balance.text = _amountText(account.balanceMinor);
      _limit.text =
          account.creditLimitMinor == null ? '' : _amountText(account.creditLimitMinor!);
      _available.text =
          account.availableMinor == null ? '' : _amountText(account.availableMinor!);
      _billDay.text = account.billDay?.toString() ?? '';
      _repayDay.text = account.repayDay?.toString() ?? '';
      _colorIndex = account.colorIndex;
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    _balance.dispose();
    _limit.dispose();
    _available.dispose();
    _billDay.dispose();
    _repayDay.dispose();
    super.dispose();
  }

  String _amountText(int minor) {
    final sign = minor < 0 ? '-' : '';
    final abs = minor.abs();
    return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Scaffold(
      backgroundColor: palette.background,
      appBar: FmNavBar(
        title: _isEdit ? '编辑账户' : '手动添加账户',
      ),
      body: !_ready
          ? const Center(child: CupertinoActivityIndicator())
          : ListView(
          padding: const EdgeInsets.only(bottom: FmSpace.s16),
          children: [
            const FmSectionHeader(title: '基本信息'),
            _FormCard(
              children: [
                _TextRow(
                  label: '账户名称',
                  controller: _name,
                  hint: '如：工资卡',
                ),
                _PickerRow(
                  label: '开户机构',
                  value: _institution,
                  onTap: () => _pick(
                    options: kInstitutions,
                    current: _institution,
                    onPicked: (v) => setState(() => _institution = v),
                  ),
                ),
                _PickerRow(
                  label: '账户类型',
                  value: fmAccountTypeLabel(_type),
                  onTap: () => _pick(
                    options: const ['借记卡', '信用卡', '互联网账户', '现金', '其他账户'],
                    current: fmAccountTypeLabel(_type),
                    onPicked: (v) => setState(() => _type = _typeFromLabel(v)),
                  ),
                ),
                const _ReadonlyRow(label: '币种', value: 'CNY'),
              ],
            ),
            const FmSectionHeader(title: '卡号与额度'),
            _FormCard(
              children: [
                _TextRow(
                  label: '卡号',
                  controller: _number,
                  hint: '选填，仅保存脱敏卡号',
                  keyboardType: TextInputType.number,
                  digitsOnly: true,
                ),
                _TextRow(
                  label: '账户余额',
                  controller: _balance,
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                ),
                if (_type == kAccountTypeCredit) ...[
                  _TextRow(
                    label: '信用额度',
                    controller: _limit,
                    hint: '必填',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  _TextRow(
                    label: '可用额度',
                    controller: _available,
                    hint: '选填，留空按额度派生',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  _TextRow(
                    label: '账单日',
                    controller: _billDay,
                    hint: '1–28',
                    keyboardType: TextInputType.number,
                    digitsOnly: true,
                  ),
                  _TextRow(
                    label: '还款日',
                    controller: _repayDay,
                    hint: '1–28',
                    keyboardType: TextInputType.number,
                    digitsOnly: true,
                  ),
                ],
              ],
            ),
            const FmSectionHeader(title: '卡片配色'),
            _FormCard(
              children: [
                Padding(
                  padding: const EdgeInsets.all(FmSpace.s16),
                  child: Wrap(
                    spacing: FmSpace.s12,
                    runSpacing: FmSpace.s12,
                    children: [
                      for (var i = 0; i < 12; i++)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _colorIndex = i),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: fmAccountColor(i),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: i == _colorIndex
                                    ? palette.textPrimary
                                    : palette.divider,
                                width: i == _colorIndex ? 2 : FmBorder.hairline,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                FmSpace.s16,
                FmSpace.s16,
                FmSpace.s16,
                0,
              ),
              child: Text(
                '卡号仅在本机用于去重校验，保存时只保留脱敏片段。',
                style: FmText.caption.copyWith(color: palette.textTertiary),
              ),
            ),
          ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(
            top: BorderSide(color: palette.divider, width: FmBorder.hairline),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              FmSpace.s8,
              FmSpace.s16,
              FmSpace.s8,
            ),
            child: FmButton(
              label: '保存',
              expanded: true,
              loading: _saving,
              onPressed: _ready && !_saving ? _save : null,
            ),
          ),
        ),
      ),
    );
  }

  String _typeFromLabel(String label) {
    for (final type in kAccountTypes) {
      if (fmAccountTypeLabel(type) == label) return type;
    }
    return kAccountTypeOther;
  }

  Future<void> _pick({
    required List<String> options,
    required String current,
    required ValueChanged<String> onPicked,
  }) async {
    final index = await showFmActionSheet(
      context,
      options: options,
      selectedIndex: options.indexOf(current),
    );
    if (index == null) return;
    onPicked(options[index]);
  }

  Future<void> _save() async {
    // BUG-03：编辑时卡号框预填的是脱敏文本，未改动则必须保留原哈希，
    // 否则会把 6222****1234 这类掩码再次哈希写成 number_hash。
    final rawNumber = _number.text.trim();
    final numberChanged = !_isEdit || rawNumber != (_editing?.numberMasked ?? '');
    final digits = numberChanged ? rawNumber.replaceAll(RegExp(r'\D'), '') : '';
    final balance = _parseMoney(_balance.text);
    final limit = _limit.text.trim().isEmpty ? null : _parseMoney(_limit.text);
    final available =
        _available.text.trim().isEmpty ? null : _parseMoney(_available.text);

    if (balance == null || (_type == kAccountTypeCredit && limit == null)) {
      FmToast.show(
        context,
        _type == kAccountTypeCredit ? '请输入有效的余额与信用额度' : '请输入有效的账户余额',
      );
      return;
    }

    setState(() => _saving = true);
    final repo = ref.read(repositoryProvider);
    if (numberChanged && digits.isNotEmpty) {
      final existing = await repo.accountByNumberHash(sha256Hex(digits));
      if (existing != null && existing.id != widget.accountId) {
        if (!mounted) return;
        setState(() => _saving = false);
        FmToast.show(context, '此卡已绑定，请勿重复申请');
        return;
      }
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final bool isFirst;
    final int sortOrder;
    if (_isEdit) {
      isFirst = false;
      sortOrder = _editing?.sortOrder ?? 0;
    } else {
      final list = await repo.accounts(includeArchived: true);
      isFirst = list.isEmpty;
      sortOrder = list.isEmpty
          ? 0
          : list.fold<int>(0, (prev, a) => a.sortOrder > prev ? a.sortOrder : prev) +
              1;
    }

    final targetId = widget.accountId ?? newLocalId('acct');
    final masked = !numberChanged
        ? _editing?.numberMasked
        : (digits.isEmpty
            ? null
            : (digits.length <= 8
                ? digits
                : '${digits.substring(0, 4)}****${digits.substring(digits.length - 4)}'));
    final numberHash = !numberChanged
        ? _editing?.numberHash
        : (digits.isEmpty ? null : sha256Hex(digits));

    await repo.upsertAccount(
      AccountTableCompanion(
        id: Value(targetId),
        name: Value(
          _name.text.trim().isEmpty ? '未指定账户' : _name.text.trim(),
        ),
        numberMasked: Value(masked),
        numberHash: Value(numberHash),
        institution: Value(_institution),
        type: Value(_type),
        currency: const Value('CNY'),
        balanceMinor: Value(balance),
        creditLimitMinor: Value(limit),
        availableMinor: Value(available),
        billDay: Value(_intOrNull(_billDay.text)),
        repayDay: Value(_intOrNull(_repayDay.text)),
        colorIndex: Value(_colorIndex),
        sortOrder: Value(sortOrder),
        isArchived: Value(_editing?.isArchived ?? 0),
        createdAt: Value(_editing?.createdAt ?? now),
        updatedAt: Value(now),
      ),
    );

    if (isFirst) {
      await repo.setSetting('account_default_id', targetId);
    }
    if (!mounted) return;
    invalidateData(ref);
    FmToast.show(context, '保存成功');
    Navigator.of(context).maybePop();
  }

  int? _intOrNull(String raw) {
    final v = int.tryParse(raw.trim());
    if (v == null) return null;
    return v < 1 ? 1 : (v > 28 ? 28 : v);
  }

  int? _parseMoney(String raw) {
    if (raw.trim().isEmpty) return null;
    return parseAmountToMinor(raw);
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        FmSpace.s16,
        FmSpace.s8,
        FmSpace.s16,
        0,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++)
            DecoratedBox(
              decoration: i == children.length - 1
                  ? const BoxDecoration()
                  : BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: palette.divider,
                          width: FmBorder.hairline,
                        ),
                      ),
                    ),
              child: children[i],
            ),
        ],
      ),
    );
  }
}

class _TextRow extends StatelessWidget {
  const _TextRow({
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.digitsOnly = false,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final bool digitsOnly;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: FmText.body.copyWith(color: palette.textPrimary),
            ),
          ),
          Expanded(
            child: CupertinoTextField(
              controller: controller,
              placeholder: hint,
              padding: EdgeInsets.zero,
              decoration: const BoxDecoration(),
              keyboardType: keyboardType,
              inputFormatters: digitsOnly
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : null,
              textAlign: TextAlign.right,
              style: FmText.body.copyWith(color: palette.textPrimary),
              placeholderStyle: FmText.bodyS.copyWith(
                color: palette.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 56,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
          child: Row(
            children: [
              SizedBox(
                width: 84,
                child: Text(
                  label,
                  style: FmText.body.copyWith(color: palette.textPrimary),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: FmText.body.copyWith(color: palette.textSecondary),
                ),
              ),
              Icon(
                CupertinoIcons.chevron_right,
                size: 14,
                color: palette.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadonlyRow extends StatelessWidget {
  const _ReadonlyRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
        child: Row(
          children: [
            SizedBox(
              width: 84,
              child: Text(
                label,
                style: FmText.body.copyWith(color: palette.textPrimary),
              ),
            ),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: FmText.body.copyWith(color: palette.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
