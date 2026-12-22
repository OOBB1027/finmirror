import 'package:flutter/widgets.dart';

import 'fm_dialog.dart';

/// 清空本地数据的统一二次确认（BUG-81）。
/// 导入中心与设置页共用同一文案与范围说明，避免入口文案与实际删除范围不符。
Future<bool> confirmClearLocalData(BuildContext context) async {
  final first = await showFmConfirmDialog(
    context,
    title: '清空本地数据',
    message: '清空后本地导入的账户与流水将全部删除，此操作不可恢复。',
    confirmText: '继续',
    destructive: true,
  );
  if (!first || !context.mounted) return false;
  final second = await showFmConfirmDialog(
    context,
    title: '请再次确认清空',
    message: '账户、流水、导入批次与分类规则都会被删除。',
    confirmText: '清空',
    destructive: true,
  );
  return second && context.mounted;
}
