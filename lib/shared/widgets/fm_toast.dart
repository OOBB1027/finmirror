import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/fm_tokens.dart';

/// C-16 FmToast：居中偏下，2 s 自动消失，不阻断交互。
abstract final class FmToast {
  static OverlayEntry? _entry;
  static Timer? _timer;

  static void show(BuildContext context, String message) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    dismiss();
    final entry = OverlayEntry(
      builder: (context) => Positioned(
        left: FmSpace.s32,
        right: FmSpace.s32,
        bottom: 96,
        child: IgnorePointer(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: FmSpace.s16,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: FmColors.toastBg,
                borderRadius: BorderRadius.circular(FmRadius.m),
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: FmText.bodyS.copyWith(color: FmColors.surface),
              ),
            ),
          ),
        ),
      ),
    );
    _entry = entry;
    overlay.insert(entry);
    _timer = Timer(const Duration(seconds: 2), dismiss);
  }

  static void dismiss() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }
}
