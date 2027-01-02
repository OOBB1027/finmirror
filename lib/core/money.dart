/// 金额工具：内部统一用整数分（minor units），展示层再格式化。
/// 依据 data-model.md §4.1 / §7：金额一律整数分，避免浮点误差。
library;

/// 解析金额字符串为整数分。支持 `¥`、`￥`、`,`、空格、`元`、正负号。
/// 无法识别返回 null。最多两位小数，多余位数按四舍五入到分。
int? parseAmountToMinor(String raw) {
  var s = raw.trim();
  if (s.isEmpty) return null;

  // 全角字符归一（¥/￥/，/－/＋/．）
  const fullWidthMap = {
    '，': ',',
    '－': '-',
    '＋': '+',
    '．': '.',
    '￥': '¥',
  };
  for (final e in fullWidthMap.entries) {
    s = s.replaceAll(e.key, e.value);
  }

  var negative = false;
  var positive = false;
  // 括号表示负数（部分银行导出格式）
  if (s.startsWith('(') && s.endsWith(')')) {
    negative = true;
    s = s.substring(1, s.length - 1);
  }
  if (s.startsWith('-')) {
    negative = true;
    s = s.substring(1);
  } else if (s.startsWith('+')) {
    positive = true;
    s = s.substring(1);
  }

  // 去除币种符号、千分位、空白、单位
  s = s
      .replaceAll('¥', '')
      .replaceAll(r'$', '')
      .replaceAll('元', '')
      .replaceAll(',', '')
      .replaceAll(' ', '')
      .replaceAll(' ', '')
      .replaceAll('RMB', '')
      .replaceAll('CNY', '')
      .trim();

  if (s.isEmpty) return null;

  // 只允许数字与最多一个小数点
  final parts = s.split('.');
  if (parts.length > 2) return null;
  final intPart = parts[0];
  final fracPart = parts.length == 2 ? parts[1] : '';
  if (!RegExp(r'^\d*$').hasMatch(intPart) ||
      !RegExp(r'^\d*$').hasMatch(fracPart)) {
    return null;
  }
  if (intPart.isEmpty && fracPart.isEmpty) return null;

  var minor = 0;
  if (intPart.isNotEmpty) {
    final v = int.tryParse(intPart);
    if (v == null) return null;
    minor = v * 100;
  }
  if (fracPart.isNotEmpty) {
    if (fracPart.length <= 2) {
      minor += int.parse(fracPart.padRight(2, '0'));
    } else {
      final head = int.parse(fracPart.substring(0, 2));
      final next = int.parse(fracPart.substring(2, 3));
      minor += head + (next >= 5 ? 1 : 0);
    }
  }

  if (negative) minor = -minor;
  if (positive && minor < 0) minor = -minor;
  return minor;
}

/// 金额符号推断：正数收入、负数支出。
/// direction 缺省时使用（layout-import.md §4.1）。
String inferDirection(int amountMinor) =>
    amountMinor < 0 ? 'expense' : 'income';

/// 方向归一：中英文 → income/expense/transfer/refund，无法识别返回 null。
String? parseDirection(String? raw, {int? amountMinor}) {
  if (raw == null || raw.trim().isEmpty) {
    return amountMinor == null ? null : inferDirection(amountMinor);
  }
  final s = raw.trim().toLowerCase();
  const incomeWords = {'收入', '借', 'credit', 'in', 'income', '+', '入账', '存入'};
  const expenseWords = {'支出', '贷', 'debit', 'out', 'expense', '-', '出账', '支取'};
  const transferWords = {'转账', 'transfer', '内部转账'};
  const refundWords = {'退款', 'refund', '退货'};
  if (transferWords.contains(s)) return 'transfer';
  if (refundWords.contains(s)) return 'refund';
  if (incomeWords.contains(s)) return 'income';
  if (expenseWords.contains(s)) return 'expense';
  // 兼容「收入」「支出」出现在长文本中的情况
  if (s.contains('退款')) return 'refund';
  if (s.contains('转账')) return 'transfer';
  if (s.contains('收入') || s.contains('存入') || s.contains('入账')) {
    return 'income';
  }
  if (s.contains('支出') || s.contains('支取') || s.contains('出账')) {
    return 'expense';
  }
  return amountMinor == null ? null : inferDirection(amountMinor);
}

/// 方向与金额符号对齐：以 direction 为准，返回带符号金额。
/// 依据 layout-import.md §4.2：冲突时以 direction 为准。
int applyDirectionSign(int amountMinor, String direction) {
  switch (direction) {
    case 'expense':
      return -amountMinor.abs();
    case 'income':
    case 'refund':
      return amountMinor.abs();
    case 'transfer':
      // 契约 §六·补.3：当前范围内「转账」恒为出款 → 金额取负。
      // 编辑表单加载用 abs() 显示正数、方向仍选「转账」，保存回来必须重新判负，
      // 否则符号翻转、余额链反向平移（r2 P1 根因）。
      return -amountMinor.abs();
    case 'repay':
      // v5 起演示数据有真实「还款」方向（6 笔）：同支出侧，恒为出款。
      return -amountMinor.abs();
    default:
      return amountMinor;
  }
}

/// 展示态金额：`¥1,234.56`，负数前缀 `-`，不使用括号。
String formatMinor(int minor, {String symbol = '¥', bool withSymbol = true}) {
  final negative = minor < 0;
  final abs = minor.abs();
  final yuan = abs ~/ 100;
  final cents = (abs % 100).toString().padLeft(2, '0');
  final grouped = _groupThousands(yuan.toString());
  final body = '$grouped.$cents';
  final sign = negative ? '-' : '';
  return withSymbol ? '$sign$symbol$body' : '$sign$body';
}

/// 隐藏态金额：固定 6 个点，不随位数变化（data-model.md §7）。
const String amountHiddenPlaceholder = '••••••';

/// 图表轴缩写：≥ 10000 → `1.2万`。
String formatCompact(int minor) {
  final abs = minor.abs();
  final sign = minor < 0 ? '-' : '';
  if (abs >= 1000000) {
    return '$sign${(abs / 10000).toStringAsFixed(2)}万';
  }
  return formatMinor(minor);
}

String _groupThousands(String digits) {
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
    buf.write(digits[i]);
  }
  return buf.toString();
}
