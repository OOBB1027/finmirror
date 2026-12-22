import '../models/import_models.dart';
import 'csv_parser.dart' show StandardTemplate;

/// 字段映射：标准模板自动映射；通用格式按列名启发式预选，允许用户覆盖。
/// 依据 layout-import.md §3.5 / §4。
class TemplateMapping {
  /// 标准模板：表头与系统字段一一对应。
  static FieldMapping standard(List<String> headers) {
    final normalized = headers
        .map((h) => StandardTemplate.normalizeHeader(h))
        .toList();
    final map = <SystemField, int?>{};
    for (final field in SystemField.values) {
      final idx = normalized.indexOf(_standardHeader(field));
      map[field] = idx >= 0 ? idx : null;
    }
    return FieldMapping(map);
  }

  /// 通用格式：按列名关键词启发式预选（用户可在映射页修改）。
  static FieldMapping heuristic(List<String> headers) {
    final normalized = headers
        .map((h) => StandardTemplate.normalizeHeader(h))
        .toList();
    final map = <SystemField, int?>{};
    final used = <int>{};

    // 第一轮：精确命中列名优先占位。否则「对方」这类弱关键词会在
    // 枚举顺序靠前的字段上抢占「对方账号」列，导致精确列反而无位可用。
    for (final field in SystemField.values) {
      for (var i = 0; i < normalized.length; i++) {
        if (used.contains(i)) continue;
        if (_score(field, normalized[i]) == 100) {
          map[field] = i;
          used.add(i);
          break;
        }
      }
    }

    // 第二轮：剩余字段按包含关键词打分择优。
    for (final field in SystemField.values) {
      if (map.containsKey(field)) continue;
      int? bestIndex;
      var bestScore = 0;
      for (var i = 0; i < normalized.length; i++) {
        if (used.contains(i)) continue;
        final score = _score(field, normalized[i]);
        if (score > bestScore) {
          bestScore = score;
          bestIndex = i;
        }
      }
      if (bestIndex != null) {
        map[field] = bestIndex;
        used.add(bestIndex);
      } else {
        map[field] = null;
      }
    }
    return FieldMapping(map);
  }

  static const Map<SystemField, String> _standard = {
    SystemField.occurredAt: '交易时间',
    SystemField.type: '交易类型',
    SystemField.direction: '收支方向',
    SystemField.amount: '金额',
    SystemField.accountNumber: '账户号',
    SystemField.accountName: '账户名称',
    SystemField.counterparty: '对方户名',
    SystemField.counterpartyAccount: '对方账号',
    SystemField.note: '备注',
    SystemField.category: '分类',
    SystemField.currency: '币种',
    SystemField.balanceAfter: '余额',
  };

  static String _standardHeader(SystemField field) =>
      StandardTemplate.normalizeHeader(_standard[field]!);

  /// 关键词打分：精确命中 100 分，包含 60 分，排除词一票否决。
  static int _score(SystemField field, String header) {
    if (header.isEmpty) return 0;
    final patterns = _patterns[field]!;
    for (final p in patterns) {
      if (header == p) return 100;
    }
    for (final p in patterns) {
      if (header.contains(p) && _allowed(field, header)) return 60;
    }
    return 0;
  }

  static bool _allowed(SystemField field, String header) {
    // 「账户号」不能匹配「对方账号」或「账户名称」；
    // 「对方户名」不能匹配账户名称。
    if (field == SystemField.accountNumber) {
      if (header.contains('对方') ||
          header.contains('名称') ||
          header.endsWith('名') ||
          header.contains('户名')) {
        return false;
      }
    }
    if (field == SystemField.accountName) {
      if (header.contains('对方')) return false;
    }
    if (field == SystemField.counterparty ||
        field == SystemField.counterpartyAccount) {
      if (header.contains('账户名称') || header.contains('账号') &&
          !header.contains('对方')) {
        return false;
      }
    }
    if (field == SystemField.balanceAfter &&
        header.contains('可用') == false &&
        header.contains('余额') == false) {
      return false;
    }
    return true;
  }

  static const Map<SystemField, List<String>> _patterns = {
    SystemField.occurredAt: [
      '交易时间', '交易日期', '记账日期', '入账日期', '发生日期',
      '时间', '日期', 'transactiondate', 'date', 'time',
    ],
    SystemField.amount: [
      '金额', '发生额', '交易金额', '收支金额', '发生金额', 'amount', '交易额',
    ],
    SystemField.direction: [
      '收支方向', '借贷标志', '借贷', '收付标志', '方向', '借/贷', 'debitcredit',
    ],
    SystemField.type: ['交易类型', '类型', '业务类型', 'type'],
    SystemField.accountNumber: [
      '账户号', '账号', '卡号', '账户', 'accountno', 'account',
    ],
    SystemField.accountName: ['账户名称', '账户名', '账户别名', 'accountname'],
    SystemField.counterparty: [
      '对方户名', '对方账户名称', '对方名称', '对方', '商户名称', '收款方',
      'counterparty', 'payee',
    ],
    SystemField.counterpartyAccount: ['对方账号', '对方账户', '收款账号'],
    SystemField.note: ['备注', '摘要', '附言', '说明', '用途', 'memo', 'note', 'remark'],
    SystemField.category: ['分类', '类别', 'category'],
    SystemField.currency: ['币种', '货币', 'currency'],
    SystemField.balanceAfter: ['余额', '账户余额', '可用余额', 'balance'],
  };
}
