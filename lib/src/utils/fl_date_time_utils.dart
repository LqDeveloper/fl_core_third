import 'package:jiffy/jiffy.dart';

/// 日期时间工具类。
///
/// 基于 [Jiffy] 封装，提供日期解析、格式化、计算和信息查询。
///
/// ```dart
/// final date = DateTimeUtils.parse('2023-12-25');
/// final str  = DateTimeUtils.formatDate(DateTime.now(), format: 'yyyy-MM-dd');
/// final q    = DateTimeUtils.quarter('2023-12-25'); // 4
/// ```
class FlDateTimeUtils {
  FlDateTimeUtils._();

  /// 解析日期字符串为 [DateTime]。
  ///
  /// [isUtc] 为 `true` 时将字符串视为 UTC 时间。
  /// 输入为空或解析失败时返回 `null`。
  static DateTime? parse(String? dateStr, {bool isUtc = false}) {
    final jiffy = _safeParse(dateStr, isUtc: isUtc);
    return jiffy?.dateTime;
  }

  /// 将 [DateTime] 按 [format] 模式格式化为字符串。
  ///
  /// [dateTime] 为 `null` 时返回 `null`。
  static String? formatDate(DateTime? dateTime, {required String format}) {
    if (dateTime == null) return null;
    try {
      return Jiffy.parseFromDateTime(dateTime).format(pattern: format);
    } catch (_) {
      return null;
    }
  }

  /// 解析 [dateStr] 后按 [format] 重新格式化。
  static String? formatDateStr(
    String? dateStr, {
    required String format,
    bool isUtc = false,
  }) {
    final dateTime = parse(dateStr, isUtc: isUtc);
    return formatDate(dateTime, format: format);
  }

  /// Jiffy 原生格式化，[isUtc] 控制解析时是否视为 UTC。
  static String? format(
    String? dateStr, {
    required String format,
    bool isUtc = false,
  }) {
    final jiffy = _safeParse(dateStr, isUtc: isUtc);
    return jiffy?.format(pattern: format);
  }

  /// 毫秒时间戳。解析失败返回 0。
  static int millisecondsSinceEpoch(String? dateStr, {bool isUtc = false}) {
    return parse(dateStr, isUtc: isUtc)?.millisecondsSinceEpoch ?? 0;
  }

  /// 日期所在季度（1–4）。解析失败返回 0。
  static int quarter(String? dateStr, {bool isUtc = false}) {
    final jiffy = _safeParse(dateStr, isUtc: isUtc);
    return jiffy?.quarter ?? 0;
  }

  /// 日期是星期几（1 = 周一 … 7 = 周日）。解析失败返回 0。
  static int dayOfWeek(String? dateStr, {bool isUtc = false}) {
    final jiffy = _safeParse(dateStr, isUtc: isUtc);
    return jiffy?.dayOfWeek ?? 0;
  }

  /// 日期所在月份的天数（28–31）。解析失败返回 0。
  static int daysInMonth(String? dateStr, {bool isUtc = false}) {
    final jiffy = _safeParse(dateStr, isUtc: isUtc);
    return jiffy?.daysInMonth ?? 0;
  }

  /// 日期是一年中的第几天（1–366）。解析失败返回 0。
  static int dayOfYear(String? dateStr, {bool isUtc = false}) {
    final jiffy = _safeParse(dateStr, isUtc: isUtc);
    return jiffy?.dayOfYear ?? 0;
  }

  /// 日期是一年中的第几周（1–53）。解析失败返回 0。
  static int weekOfYear(String? dateStr, {bool isUtc = false}) {
    final jiffy = _safeParse(dateStr, isUtc: isUtc);
    return jiffy?.weekOfYear ?? 0;
  }

  /// 在 [dateStr] 基础上增加 [duration]。
  static DateTime? addDuration(
    String? dateStr, {
    required Duration duration,
    bool isUtc = false,
  }) {
    final jiffy = _safeParse(dateStr, isUtc: isUtc);
    return jiffy?.addDuration(duration).dateTime;
  }

  /// 在 [dateStr] 基础上减去 [duration]。
  static DateTime? subtractDuration(
    String? dateStr, {
    required Duration duration,
    bool isUtc = false,
  }) {
    final jiffy = _safeParse(dateStr, isUtc: isUtc);
    return jiffy?.subtractDuration(duration).dateTime;
  }

  // ────────────────────────────────────────────
  //  内部辅助
  // ────────────────────────────────────────────

  /// 安全解析 [dateStr]，委托给 [Jiffy.parse] 的 [isUtc] 参数。
  ///
  /// 注意：Jiffy 对 ISO 格式日期字符串（如 `"2024-01-15"`）存在 bug，
  /// `fromString` 内部走了 `DateTime.parse()` 分支，忽略了 [isUtc] 参数。
  /// 此处做了兼容处理：当 [isUtc] 为 `true` 但返回的 DateTime 不是 UTC 时，
  /// 手动构造 UTC DateTime。
  static Jiffy? _safeParse(String? dateStr, {bool isUtc = false}) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      final jiffy = Jiffy.parse(dateStr, isUtc: isUtc);
      if (isUtc && !jiffy.dateTime.isUtc) {
        // Jiffy bug 兼容：ISO 分支未应用 copyWith(isUtc: true)
        final dt = jiffy.dateTime;
        return Jiffy.parseFromDateTime(DateTime.utc(
          dt.year,
          dt.month,
          dt.day,
          dt.hour,
          dt.minute,
          dt.second,
          dt.millisecond,
          dt.microsecond,
        ));
      }
      return jiffy;
    } catch (_) {
      return null;
    }
  }
}
