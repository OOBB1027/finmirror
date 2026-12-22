/// 时间解析：统一落 UTC 毫秒，原串保留在 raw_time（data-model.md §4.1）。
/// 支持 layout-import.md §4.1 的 4 种格式 + ISO 8601。
library;

/// 解析结果；失败返回 null。
/// 无时区的时间串按本地时区解释后再转 UTC（银行流水时间均为本地时间）。
int? parseOccurredAtMs(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;

  // 归一全角数字/分隔符
  final normalized = s
      .replaceAll('／', '/')
      .replaceAll('－', '-')
      .replaceAll('：', ':')
      .replaceAll('　', ' ');

  // 纯数字：yyyyMMddHHmmss / yyyyMMddHHmm / yyyyMMdd
  final digitsOnly = RegExp(r'^\d{8,14}$');
  if (digitsOnly.hasMatch(normalized)) {
    final dt = _parseCompactDigits(normalized);
    if (dt != null) return _guardRange(dt);
  }

  // 常见分隔格式
  final patterns = <_Pattern>[
    _Pattern(RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})\s+(\d{1,2}):(\d{1,2}):(\d{1,2})$')),
    _Pattern(RegExp(r'^(\d{4})/(\d{1,2})/(\d{1,2})\s+(\d{1,2}):(\d{1,2})$')),
    _Pattern(RegExp(r'^(\d{4})/(\d{1,2})/(\d{1,2})\s+(\d{1,2}):(\d{1,2}):(\d{1,2})$')),
    _Pattern(RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})\s+(\d{1,2}):(\d{1,2})$')),
    _Pattern(RegExp(r'^(\d{4})年(\d{1,2})月(\d{1,2})日(?:\s+(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?)?$')),
    _Pattern(RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$')),
    _Pattern(RegExp(r'^(\d{4})/(\d{1,2})/(\d{1,2})$')),
  ];

  for (final p in patterns) {
    final m = p.regex.firstMatch(normalized);
    if (m != null) {
      final dt = _buildLocal(
        year: int.parse(m.group(1)!),
        month: int.parse(m.group(2)!),
        day: int.parse(m.group(3)!),
        hour: m.groupCount >= 4 ? int.parse(m.group(4) ?? '0') : 0,
        minute: m.groupCount >= 5 ? int.parse(m.group(5) ?? '0') : 0,
        second: m.groupCount >= 6 ? int.parse(m.group(6) ?? '0') : 0,
      );
      if (dt != null) return _guardRange(dt);
    }
  }

  // ISO 8601（含时区）：仅接受带 T 分隔符的形式。
  // 其余形式已被上面的显式模式覆盖；交给 DateTime.tryParse 会静默滚动
  // 非法日期（2 月 30 日、25 点），必须拒绝。
  if (normalized.contains('T')) {
    final iso = DateTime.tryParse(normalized);
    if (iso != null) return _guardRange(iso.toUtc().millisecondsSinceEpoch);
  }

  return null;
}

class _Pattern {
  _Pattern(this.regex);
  final RegExp regex;
}

int? _parseCompactDigits(String s) {
  // yyyyMMdd 8 位；yyyyMMddHHmm 12 位；yyyyMMddHHmmss 14 位
  if (s.length != 8 && s.length != 12 && s.length != 14) return null;
  final year = int.parse(s.substring(0, 4));
  final month = int.parse(s.substring(4, 6));
  final day = int.parse(s.substring(6, 8));
  final hour = s.length >= 12 ? int.parse(s.substring(8, 10)) : 0;
  final minute = s.length >= 12 ? int.parse(s.substring(10, 12)) : 0;
  final second = s.length >= 14 ? int.parse(s.substring(12, 14)) : 0;
  return _buildLocal(
    year: year,
    month: month,
    day: day,
    hour: hour,
    minute: minute,
    second: second,
  );
}

int? _buildLocal({
  required int year,
  required int month,
  required int day,
  required int hour,
  required int minute,
  required int second,
}) {
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  if (hour > 23 || minute > 59 || second > 59) return null;
  final dt = DateTime(year, month, day, hour, minute, second);
  // DateTime 会对非法日期滚动（如 2 月 30 日），这里回验
  if (dt.year != year || dt.month != month || dt.day != day) return null;
  return dt.toUtc().millisecondsSinceEpoch;
}

int? _guardRange(int ms) {
  // 时间范围 1970–2100（data-model.md §4.3），越界记 BAD_TIME
  const lo = 0; // 1970-01-01T00:00:00Z
  final hi = DateTime(2100, 1, 1).toUtc().millisecondsSinceEpoch;
  if (ms < lo || ms >= hi) return null;
  return ms;
}
