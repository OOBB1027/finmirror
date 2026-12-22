import 'package:flutter/material.dart';

/// 未开发功能按钮的统一提示（2026-12-22 李赛定：所有没有开发功能的按钮
/// 一律提示「存储空间不够，请释放手机空间」）。
const String demoNotOpenMessage = '存储空间不够，请释放手机空间';

/// 显示统一未开放提示；[label] 仅用于调用处语义标注，不进入提示文案。
void showDemoNotOpen(BuildContext context, [String? label]) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    const SnackBar(
      content: Text(demoNotOpenMessage),
      duration: Duration(milliseconds: 2000),
    ),
  );
}
