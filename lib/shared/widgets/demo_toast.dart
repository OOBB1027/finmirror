import 'package:flutter/material.dart';

/// 演示版未开放入口的统一反馈。
///
/// 2026-12-22 李赛反馈：总资产页顶部贴图里的「投资订单」等入口点击无任何反应，
/// 用户会以为界面卡死。凡是看起来可点但本轮没有实现的入口，统一用短提示回应，
/// 不用「无反应」冒充交互。
void showDemoNotOpen(BuildContext context, String label) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text('「$label」演示版暂未开放'),
      duration: const Duration(milliseconds: 2000),
    ),
  );
}
