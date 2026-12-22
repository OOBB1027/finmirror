import 'package:flutter/cupertino.dart';

import '../../data/db/app_database.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

const String kAccountTypeDebit = 'debit';
const String kAccountTypeCredit = 'credit';
const String kAccountTypeInternet = 'internet';
const String kAccountTypeCash = 'cash';
const String kAccountTypeOther = 'other';

const List<String> kAccountTypes = [
  kAccountTypeDebit,
  kAccountTypeCredit,
  kAccountTypeInternet,
  kAccountTypeCash,
  kAccountTypeOther,
];

const List<String> kInstitutions = [
  '平安银行',
  '招商银行',
  '中国工商银行',
  '中国建设银行',
  '中国银行',
  '交通银行',
  '其他银行',
];

String fmAccountTypeLabel(String type) {
  switch (type) {
    case kAccountTypeDebit:
      return '借记卡';
    case kAccountTypeCredit:
      return '信用卡';
    case kAccountTypeInternet:
      return '互联网账户';
    case kAccountTypeCash:
      return '现金';
    default:
      return '其他账户';
  }
}

/// 展示用卡号：前4 + **** + 后4；不足 8 位按实际片段补星。
String fmAccountNumber(Account account) {
  final raw = account.numberMasked;
  if (raw == null || raw.trim().isEmpty) return '—';
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return raw;
  if (digits.length < 8) {
    return '**** ${digits.length <= 4 ? digits : digits.substring(digits.length - 4)}';
  }
  final head = digits.substring(0, 4);
  final tail = digits.substring(digits.length - 4);
  return '$head **** **** $tail';
}

String fmCardTail(Account account) {
  final raw = account.numberMasked;
  if (raw == null) return '';
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length <= 4) return digits;
  return digits.substring(digits.length - 4);
}

/// 带千分位的金额展示（账户页专用，保留两位小数）。
String formatAccountAmount(int minor) {
  final yuan = minor ~/ 100;
  final cents = (minor % 100).abs().toString().padLeft(2, '0');
  final grouped = yuan.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]},',
  );
  return '¥$grouped.$cents';
}

Color fmAccountColor(int colorIndex) =>
    FmColors.category(colorIndex.clamp(0, 11) + 1);

/// 48×30 卡片缩略（P27 占位样式）。
class FmCardThumb extends StatelessWidget {
  const FmCardThumb({super.key, required this.colorIndex, this.size = 48});

  final int colorIndex;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final base = fmAccountColor(colorIndex);
    return Container(
      width: size,
      height: size * 0.625,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base.withValues(alpha: 0.85), base],
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Icon(
        CupertinoIcons.creditcard,
        size: size * 0.3,
        color: palette.surface,
      ),
    );
  }
}

/// 银行卡列表行（72 高）。
class FmAccountRow extends StatelessWidget {
  const FmAccountRow({
    super.key,
    required this.account,
    required this.isDefault,
    required this.onTap,
    this.onMore,
    this.showDivider = true,
    this.archived = false,
  });

  final Account account;
  final bool isDefault;
  final VoidCallback onTap;
    final VoidCallback? onMore;
  final bool showDivider;
  final bool archived;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 72,
        padding: const EdgeInsets.only(left: FmSpace.s16, right: FmSpace.s4),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
                  bottom: BorderSide(
                    color: palette.divider,
                    width: FmBorder.hairline,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            FmCardThumb(colorIndex: account.colorIndex),
            const SizedBox(width: FmSpace.s12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          account.name.isEmpty ? '未指定账户' : account.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FmText.body.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      if (isDefault) ...[
                        const SizedBox(width: FmSpace.s4),
                        const FmDefaultTag(),
                      ],
                      if (archived) ...[
                        const SizedBox(width: FmSpace.s4),
                        const FmArchivedTag(),
                      ],
                    ],
                  ),
                  const SizedBox(height: FmSpace.s2),
                  Text(
                    '${fmAccountTypeLabel(account.type)} ${fmAccountNumber(account)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FmText.caption.copyWith(color: palette.textSecondary),
                  ),
                ],
              ),
            ),
            if (onMore != null && !archived)
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 44),
                onPressed: onMore,
                child: Icon(
                  CupertinoIcons.ellipsis,
                  size: 18,
                  color: palette.textSecondary,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(right: FmSpace.s12),
                child: Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: palette.textTertiary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class FmDefaultTag extends StatelessWidget {
  const FmDefaultTag({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: palette.primaryContainer,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '默认卡',
        style: FmText.nano.copyWith(color: palette.primary),
      ),
    );
  }
}

class FmArchivedTag extends StatelessWidget {
  const FmArchivedTag({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: Text(
        '已解绑',
        style: FmText.nano.copyWith(color: palette.textSecondary),
      ),
    );
  }
}

/// 页面内联提示条（36 高，D）。
class FmTipBar extends StatelessWidget {
  const FmTipBar({super.key, required this.message, this.icon});

  final String message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      height: 36,
      margin: const EdgeInsets.fromLTRB(FmSpace.s16, FmSpace.s8, FmSpace.s16, 0),
      padding: const EdgeInsets.symmetric(horizontal: FmSpace.s12),
      decoration: BoxDecoration(
        color: palette.primaryContainer,
        borderRadius: BorderRadius.circular(FmRadius.s),
      ),
      child: Row(
        children: [
          Icon(
            icon ?? CupertinoIcons.info_circle,
            size: 14,
            color: palette.primary,
          ),
          const SizedBox(width: FmSpace.s4),
          Expanded(
            child: Text(
              message,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FmText.caption.copyWith(color: palette.primary),
            ),
          ),
        ],
      ),
    );
  }
}
