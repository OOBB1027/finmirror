import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Divider;

import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// C-13 FmBottomSheet（D）：底部弹层，圆角仅上两角 16。
Future<void> showFmBottomSheet(
  BuildContext context, {
  required String title,
  required Widget child,
  List<Widget>? actions,
  bool scrollable = true,
}) {
  return showCupertinoModalPopup<void>(
    context: context,
    barrierColor: FmColors.overlayScrim,
    builder: (context) {
      final palette = FmTheme.paletteOf(context);
      final maxHeight = MediaQuery.of(context).size.height * 0.6;
      return Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: const BoxDecoration(
          color: FmColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(FmRadius.xl),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: FmSpace.s8),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.dividerStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(
                height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      title,
                      style: FmText.title.copyWith(color: palette.textPrimary),
                    ),
                    Positioned(
                      right: FmSpace.s16,
                      child: CupertinoButton(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(44, 44),
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Icon(
                          CupertinoIcons.xmark,
                          size: 20,
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(
                height: FmBorder.hairline * 2,
                thickness: FmBorder.hairline,
              ),
              if (scrollable)
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(FmSpace.s16),
                    child: child,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(FmSpace.s16),
                  child: child,
                ),
              if (actions != null && actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    FmSpace.s16,
                    0,
                    FmSpace.s16,
                    FmSpace.s16,
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: FmSpace.s8),
                        Expanded(child: actions[i]),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
