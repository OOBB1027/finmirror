import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';

/// 金额编辑页共享纯函数：路由参数解析 / 金额解析 / 方向符号 / 分类候选。
/// 口令门禁本身在 edit_pin_service.dart，本文件不含 UI。

/// `/edit-txn` args 约定：
/// - 编辑既有流水：args = txnId
/// - 新建记账：args = `new:<accountId>`
const String editTxnNewPrefix = 'new:';

bool editTxnIsNew(String args) => args.startsWith(editTxnNewPrefix);

/// 新建模式的账户 id；非新建返回 null。
String? editTxnNewAccountId(String args) =>
    editTxnIsNew(args) && args.length > editTxnNewPrefix.length
        ? args.substring(editTxnNewPrefix.length)
        : null;

/// 编辑模式的流水 id；新建返回空串。
String editTxnIdPart(String args) =>
    editTxnIsNew(args) ? '' : args;

/// 金额输入解析：元（两位小数）→ 整数分；非法返回 null。
int? parseAmountField(String raw) => parseAmountToMinor(raw);

/// 方向与金额符号对齐（与导入链路同一规则，core/money.dart）。
int editSignedAmount(int amountMinor, String direction) =>
    applyDirectionSign(amountMinor, direction);

/// 方向 → 分类 kind（expense | income）。transfer 归支出侧。
String categoryKindOf(String direction) =>
    (direction == 'income' || direction == 'refund') ? 'income' : 'expense';

/// 分类候选：按方向侧过滤（kind 相同或 both）。
List<({String id, String name})> categoryChoices(
  List<Category> categories,
  String direction,
) {
  final kind = categoryKindOf(direction);
  return [
    for (final c in categories)
      if (c.kind == kind || c.kind == 'both') (id: c.id, name: c.name),
  ];
}

/// 编辑页载入流水（family 参数为流水 id）。
final editTxnProvider = FutureProvider.family<Txn?, String>(
    (ref, id) => ref.watch(repositoryProvider).txnById(id));
