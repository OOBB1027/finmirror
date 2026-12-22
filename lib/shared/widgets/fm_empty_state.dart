import 'package:flutter/material.dart';

import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import 'fm_button.dart';

/// C-15 FmEmptyState：标准 / 筛选为空 / 错误 / 紧凑。
class FmEmptyState extends StatelessWidget {
  const FmEmptyState({
    super.key,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.slot = 'P32',
    this.compact = false,
  });

  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String slot;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    if (compact) {
      return Padding(
        padding: const EdgeInsets.all(FmSpace.s16),
        child: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: FmText.bodyS.copyWith(color: palette.textTertiary),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FmSpace.s32,
        FmSpace.s48,
        FmSpace.s32,
        FmSpace.s32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Illustration(slot: slot),
          const SizedBox(height: FmSpace.s24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: FmText.bodyL.copyWith(color: palette.textPrimary),
          ),
          if (description != null) ...[
            const SizedBox(height: FmSpace.s8),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: FmText.bodyS.copyWith(color: palette.textSecondary),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: FmSpace.s24),
            FmButton(
              label: actionLabel!,
              onPressed: onAction,
              expanded: false,
            ),
          ],
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.slot});

  final String slot;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(FmRadius.l),
        border: Border.all(color: palette.divider,
            width: FmBorder.hairline),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_outlined, size: 28, color: palette.textTertiary),
          const SizedBox(height: FmSpace.s8),
          Text(
            slot,
            style: FmText.caption.copyWith(color: palette.textTertiary),
          ),
        ],
      ),
    );
  }
}
