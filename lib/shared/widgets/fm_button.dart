import 'package:flutter/cupertino.dart';

import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// C-06 FmButton（D）。
enum FmButtonVariant { primary, secondary, small, text, danger }

class FmButton extends StatelessWidget {
  const FmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = FmButtonVariant.primary,
    this.loading = false,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final FmButtonVariant variant;
  final bool loading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final enabled = onPressed != null && !loading;
    final height = switch (variant) {
      FmButtonVariant.primary || FmButtonVariant.danger => 44.0,
      FmButtonVariant.secondary => 36.0,
      FmButtonVariant.small || FmButtonVariant.text => 32.0,
    };
    final radius = switch (variant) {
      FmButtonVariant.primary || FmButtonVariant.small => FmRadius.pill,
      FmButtonVariant.secondary || FmButtonVariant.danger => FmRadius.m,
      FmButtonVariant.text => 0.0,
    };

    final (Color bg, Color fg, Border? border) = switch (variant) {
      FmButtonVariant.primary => (
          enabled ? palette.primary : FmColors.primaryDisabled,
          FmColors.surface,
          null,
        ),
      FmButtonVariant.secondary => (
          palette.surface,
          palette.textPrimary,
          Border.all(color: palette.dividerStrong, width: FmBorder.hairline),
        ),
      FmButtonVariant.small => (
          palette.primaryContainer,
          palette.primary,
          null,
        ),
      FmButtonVariant.text => (CupertinoColors.transparent, palette.primary, null),
      FmButtonVariant.danger => (
          CupertinoColors.transparent,
          FmColors.error,
          Border.all(color: FmColors.error, width: FmBorder.hairline),
        ),
    };

    final textStyle = switch (variant) {
      FmButtonVariant.primary || FmButtonVariant.secondary => FmText.button,
      _ => FmText.bodyS,
    };

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CupertinoActivityIndicator(radius: 7, color: fg),
          ),
          const SizedBox(width: FmSpace.s8),
        ],
        Text(label, style: textStyle.copyWith(color: fg)),
      ],
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onPressed : null,
      child: Container(
        height: height,
        width: expanded ? double.infinity : null,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
          border: border,
        ),
        child: content,
      ),
    );
  }
}
