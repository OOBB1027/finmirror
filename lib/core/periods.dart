/// 统计与流水展示用的时间区间/格式化工具。
/// 金额与时间规则对齐 tokens.md §8 与 data-model.md §7。
library;

/// 月份区间（本地时区，闭开区间 [start, end)）。
class MonthRange {
  const MonthRange(this.year, this.month);

  factory MonthRange.of(DateTime local) => MonthRange(local.year, local.month);

  /// 归属本月（本地时间）。
  factory MonthRange.containing(int utcMs) =>
      MonthRange.of(DateTime.fromMillisecondsSinceEpoch(utcMs));

  final int year;
  final int month;

  DateTime get startLocal => DateTime(year, month);
  int get startMs => startLocal.millisecondsSinceEpoch;

  DateTime get endLocal => DateTime(year, month + 1);
  int get endMs => endLocal.millisecondsSinceEpoch;

  MonthRange get previous =>
      month == 1 ? MonthRange(year - 1, 12) : MonthRange(year, month - 1);

  /// `2026-11`
  String get key =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';

  /// `11月`
  String get label => '$month月';

  /// `2026年11月`
  String get fullLabel => '$year年$month月';

  bool sameAs(MonthRange other) => year == other.year && month == other.month;

  @override
  bool operator ==(Object other) =>
      other is MonthRange && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);
}

/// 近 n 个月（含当前月，按时间升序）。
List<MonthRange> recentMonths(MonthRange current, int n) {
  var cursor = current;
  final out = <MonthRange>[];
  for (var i = 0; i < n; i++) {
    out.insert(0, cursor);
    cursor = cursor.previous;
  }
  return out;
}

DateTime localOf(int utcMs) => DateTime.fromMillisecondsSinceEpoch(utcMs);

String _two(int v) => v.toString().padLeft(2, '0');

/// 列表时间 `MM-dd HH:mm`（tokens.md §8）。
String formatListTime(int utcMs) {
  final d = localOf(utcMs);
  return '${_two(d.month)}-${_two(d.day)} ${_two(d.hour)}:${_two(d.minute)}';
}

/// 详情时间 `yyyy-MM-dd HH:mm:ss`。
String formatDetailTime(int utcMs) {
  final d = localOf(utcMs);
  return '${d.year}-${_two(d.month)}-${_two(d.day)} '
      '${_two(d.hour)}:${_two(d.minute)}:${_two(d.second)}';
}

/// 日期分组头 `MM月dd日 星期X`。
String formatDayHeader(int utcMs) {
  final d = localOf(utcMs);
  const weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
  return '${_two(d.month)}月${_two(d.day)}日 ${weekdays[d.weekday - 1]}';
}

/// 最近日期 `MM-dd`。
String formatMonthDay(int utcMs) {
  final d = localOf(utcMs);
  return '${_two(d.month)}-${_two(d.day)}';
}

/// 批次时间 `yyyy-MM-dd HH:mm`。
String formatBatchTime(int utcMs) {
  final d = localOf(utcMs);
  return '${d.year}-${_two(d.month)}-${_two(d.day)} '
      '${_two(d.hour)}:${_two(d.minute)}';
}

/// 同一天判定（本地时区）。
bool isSameLocalDay(int aMs, int bMs) {
  final a = localOf(aMs);
  final b = localOf(bMs);
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// 该毫秒是否落在 [fromMs, toMs)。
bool inRange(int ms, int fromMs, int toMs) => ms >= fromMs && ms < toMs;

/// 百分比：一位小数（tokens.md §8）。
String formatPercent(double ratio) => '${(ratio * 100).toStringAsFixed(1)}%';

/// 变化率：`+12.4% ↑` / `-8.0% ↓`。
String formatChange(double ratio) {
  final pct = (ratio * 100).toStringAsFixed(1);
  if (ratio > 0) return '+$pct% ↑';
  if (ratio < 0) return '-${pct.substring(1)}% ↓';
  return '0.0%';
}

/// 文件大小展示。
String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
}
