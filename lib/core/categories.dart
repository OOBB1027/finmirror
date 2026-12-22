/// 系统分类种子（data-model.md §5：12 类 + 2 兜底）。
library;

class CategorySeed {
  const CategorySeed({
    required this.id,
    required this.name,
    required this.kind,
    required this.icon,
    required this.colorIndex,
    required this.sortOrder,
  });

  final String id;
  final String name;

  /// expense | income | both
  final String kind;
  final String icon;
  final int colorIndex;
  final int sortOrder;
}

const List<CategorySeed> systemCategories = [
  CategorySeed(id: 'food', name: '餐饮', kind: 'expense', icon: 'restaurant', colorIndex: 1, sortOrder: 1),
  CategorySeed(id: 'transport', name: '交通', kind: 'expense', icon: 'commute', colorIndex: 2, sortOrder: 2),
  CategorySeed(id: 'shopping', name: '购物', kind: 'expense', icon: 'shopping_bag', colorIndex: 3, sortOrder: 3),
  CategorySeed(id: 'housing', name: '居住', kind: 'expense', icon: 'home', colorIndex: 4, sortOrder: 4),
  CategorySeed(id: 'entertainment', name: '娱乐', kind: 'expense', icon: 'movie', colorIndex: 5, sortOrder: 5),
  CategorySeed(id: 'medical', name: '医疗', kind: 'expense', icon: 'hospital', colorIndex: 6, sortOrder: 6),
  CategorySeed(id: 'education', name: '教育', kind: 'expense', icon: 'school', colorIndex: 7, sortOrder: 7),
  CategorySeed(id: 'communication', name: '通讯', kind: 'expense', icon: 'phone', colorIndex: 8, sortOrder: 8),
  CategorySeed(id: 'salary', name: '工资', kind: 'income', icon: 'payments', colorIndex: 9, sortOrder: 9),
  CategorySeed(id: 'investment', name: '投资', kind: 'both', icon: 'trending_up', colorIndex: 10, sortOrder: 10),
  CategorySeed(id: 'transfer', name: '转账', kind: 'both', icon: 'swap', colorIndex: 11, sortOrder: 11),
  CategorySeed(id: 'other_expense', name: '其他支出', kind: 'expense', icon: 'more_horiz', colorIndex: 12, sortOrder: 12),
  CategorySeed(id: 'other_income', name: '其他收入', kind: 'income', icon: 'more_horiz', colorIndex: 12, sortOrder: 13),
];

/// 「未指定账户」固定账户 id（layout-import.md §9 验收 6）。
const String unspecifiedAccountId = 'acct-unspecified';
const String unspecifiedAccountName = '未指定账户';

/// 内置分类推断关键词表（layout-import.md §6）。
/// 对「对方户名 + 备注」匹配，命中返回分类 id。
class BuiltinCategoryRules {
  static const List<(String, String)> rules = [
    // 餐饮
    ('餐', 'food'), ('饭', 'food'), ('外卖', 'food'), ('咖啡', 'food'), ('奶茶', 'food'),
    // 交通
    ('滴滴', 'transport'), ('地铁', 'transport'), ('公交', 'transport'), ('打车', 'transport'),
    ('加油', 'transport'), ('停车', 'transport'),
    // 购物
    ('超市', 'shopping'), ('商场', 'shopping'), ('淘宝', 'shopping'), ('京东', 'shopping'),
    // 居住
    ('房租', 'housing'), ('物业', 'housing'), ('水费', 'housing'), ('电费', 'housing'),
    // 娱乐
    ('电影', 'entertainment'), ('游戏', 'entertainment'), ('健身', 'entertainment'),
    // 医疗
    ('医院', 'medical'), ('药房', 'medical'), ('诊所', 'medical'),
    // 教育
    ('学费', 'education'), ('培训', 'education'), ('书店', 'education'),
    // 通讯
    ('话费', 'communication'), ('流量', 'communication'), ('宽带', 'communication'),
    // 收入
    ('工资', 'salary'), ('薪', 'salary'), ('奖金', 'salary'),
  ];

  /// 返回分类 id；无命中返回 null。
  static String? match(String counterparty, String note) {
    final haystack = '$counterparty $note';
    for (final rule in rules) {
      if (haystack.contains(rule.$1)) return rule.$2;
    }
    return null;
  }
}
