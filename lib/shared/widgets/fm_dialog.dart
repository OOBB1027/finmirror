import 'package:flutter/cupertino.dart';

import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// C-14 FmConfirmDialog：底部横排按钮（取消左 / 确认右）。
Future<bool> showFmConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  String confirmText = '确定',
  String cancelText = '取消',
  bool destructive = false,
}) async {
  final palette = FmTheme.paletteOf(context);
  final result = await showCupertinoDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (context) => CupertinoAlertDialog(
      title: Text(
        title,
        style: FmText.h3.copyWith(color: palette.textPrimary),
      ),
      content: message == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: FmSpace.s8),
              child: Text(
                message,
                style: FmText.bodyS.copyWith(color: palette.textSecondary),
              ),
            ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            cancelText,
            style: FmText.bodyL.copyWith(color: palette.textSecondary),
          ),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            confirmText,
            style: FmText.bodyL.copyWith(
              color: destructive ? FmColors.error : palette.primary,
            ),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// 动作面板（筛选/策略选择）：返回选中项下标。
Future<int?> showFmActionSheet(
  BuildContext context, {
  String? title,
  required List<String> options,
  int? selectedIndex,
  String cancelText = '取消',
}) {
  final palette = FmTheme.paletteOf(context);
  return showCupertinoModalPopup<int>(
    context: context,
    barrierColor: FmColors.overlayScrim,
    builder: (context) => CupertinoActionSheet(
      title: title == null
          ? null
          : Text(
              title,
              style: FmText.bodyS.copyWith(color: palette.textSecondary),
            ),
      actions: [
        for (var i = 0; i < options.length; i++)
          CupertinoActionSheetAction(
            isDefaultAction: selectedIndex == i,
            onPressed: () => Navigator.of(context).pop(i),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    options[i],
                    style: FmText.bodyL.copyWith(
                      color: selectedIndex == i
                          ? palette.primary
                          : palette.textPrimary,
                    ),
                  ),
                ),
                if (selectedIndex == i) ...[
                  const SizedBox(width: FmSpace.s8),
                  Icon(
                    CupertinoIcons.check_mark,
                    size: 16,
                    color: palette.primary,
                  ),
                ],
              ],
            ),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(
          cancelText,
          style: FmText.bodyL.copyWith(color: palette.textSecondary),
        ),
      ),
    ),
  );
}
