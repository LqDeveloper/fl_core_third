import '../../fl_core_third.dart';

/// [DateTime] 扩展方法。
///
/// 提供格式化、日期信息查询等便捷方法。
///
/// ```dart
/// final now = DateTime.now();
/// now.formatDate(format: 'yyyy-MM-dd'); // "2025-01-01"
/// now.quarter;                           // 1
/// now.daysInMonth;                       // 31
/// ```
extension DateTimeExtension on DateTime {
  /// 按 [format] 模式格式化日期时间。
  ///
  /// 支持的占位符：`yyyy` / `MM` / `dd` / `HH` / `mm` / `ss` 等。
  /// 格式化失败时返回 `null`。
  ///
  /// ```dart
  /// final dt = DateTime(2025, 1, 15, 14, 30, 0);
  /// dt.formatDate(format: 'yyyy/MM/dd');       // "2025/01/15"
  /// dt.formatDate(format: 'HH:mm:ss');          // "14:30:00"
  /// dt.formatDate(format: 'yyyy-MM-dd HH:mm');  // "2025-01-15 14:30"
  /// ```
  String? formatDate({required String format}) {
    return FlDateTimeUtils.formatDate(this, format: format);
  }

  /// 日期所在季度（1–4）。
  ///
  /// ```dart
  /// DateTime(2025, 3, 1).quarter;  // 1
  /// DateTime(2025, 4, 1).quarter;  // 2
  /// DateTime(2025, 10, 1).quarter; // 4
  /// ```
  int get quarter => (month - 1) ~/ 3 + 1;

  /// 日期是星期几（1 = 周一 … 7 = 周日）。
  ///
  /// Dart 的 [DateTime.weekday] 已满足此语义，此处为显式别名。
  int get dayOfWeek => weekday;

  /// 日期所在月份的天数（28–31）。
  ///
  /// ```dart
  /// DateTime(2024, 2, 15).daysInMonth; // 29（闰年）
  /// DateTime(2023, 2, 15).daysInMonth; // 28
  /// DateTime(2025, 1, 1).daysInMonth;  // 31
  /// ```
  int get daysInMonth => DateTime(year, month + 1, 0).day;

  /// 日期是一年中的第几天（1–366）。
  ///
  /// ```dart
  /// DateTime(2024, 12, 31).dayOfYear; // 366（闰年）
  /// DateTime(2025, 1, 1).dayOfYear;   // 1
  /// ```
  int get dayOfYear => difference(DateTime(year)).inDays + 1;

  /// 日期是一年中的第几周（ISO 8601，1–53）。
  ///
  /// ```dart
  /// DateTime(2025, 1, 1).weekOfYear; // 1
  /// ```
  int get weekOfYear => FlDateTimeUtils.weekOfYear(toIso8601String());

  /// 当天开始时间（00:00:00.000）。
  ///
  /// ```dart
  /// final dt = DateTime(2025, 1, 15, 14, 30);
  /// dt.startOfDay; // 2025-01-15 00:00:00.000
  /// ```
  DateTime get startOfDay => DateTime(year, month, day);

  /// 当天结束时间（23:59:59.999）。
  ///
  /// ```dart
  /// dt.endOfDay; // 2025-01-15 23:59:59.999
  /// ```
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// 当月第一天。
  DateTime get startOfMonth => DateTime(year, month);

  /// 当月最后一天（23:59:59.999）。
  DateTime get endOfMonth =>
      DateTime(year, month, daysInMonth, 23, 59, 59, 999);

  /// 是否为今天。
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// 是否为昨天。
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// 是否为明天。
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// 是否为闰年。
  bool get isLeapYear =>
      (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);

  /// 年龄（周岁）。基于当前日期计算。
  int get age {
    final now = DateTime.now();
    var result = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      result--;
    }
    return result;
  }

  /// 是否是周末（周六或周日）。
  bool get isWeekend =>
      weekday == DateTime.saturday || weekday == DateTime.sunday;

  /// 是否是工作日（周一至周五）。
  bool get isWeekday => !isWeekend;

  /// 格式化为 `yyyy-MM-dd`。
  String get ymd =>
      '${year.toString().padLeft(4, '0')}'
      '-${month.toString().padLeft(2, '0')}'
      '-${day.toString().padLeft(2, '0')}';

  /// 格式化为 `HH:mm:ss`。
  String get hms =>
      '${hour.toString().padLeft(2, '0')}'
      ':${minute.toString().padLeft(2, '0')}'
      ':${second.toString().padLeft(2, '0')}';

  /// 格式化为 `yyyy-MM-dd HH:mm:ss`。
  String get ymdHms => '$ymd $hms';
}
