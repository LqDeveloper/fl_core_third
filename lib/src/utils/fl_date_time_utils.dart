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
  /// 输入为空或解析失败时返回 `null`。
  static DateTime? parse(String? dateStr) {
    final jiffy = _safeParse(dateStr);
    return jiffy?.dateTime;
  }

  /// 将 [DateTime] 按 [format] 模式格式化为字符串。
  ///
  /// 支持的占位符：`yyyy` / `MM` / `dd` / `HH` / `mm` / `ss` 等。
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
  ///
  /// 等价于 `formatDate(parse(dateStr), format: format)`。
  static String? formatDateStr(String? dateStr, {required String format}) {
    final dateTime = parse(dateStr);
    return formatDate(dateTime, format: format);
  }

  /// 将日期字符串直接按 [format] 格式化（Jiffy 原生模式）。
  static String? format(String? dateStr, {required String format}) {
    final jiffy = _safeParse(dateStr);
    return jiffy?.format(pattern: format);
  }

  /// 毫秒时间戳。解析失败返回 0。
  static int millisecondsSinceEpoch(String? dateStr) {
    return parse(dateStr)?.millisecondsSinceEpoch ?? 0;
  }

  /// 日期所在季度（1–4）。解析失败返回 0。
  static int quarter(String? dateStr) {
    final jiffy = _safeParse(dateStr);
    return jiffy?.quarter ?? 0;
  }

  /// 日期是星期几（1 = 周一 … 7 = 周日）。解析失败返回 0。
  static int dayOfWeek(String? dateStr) {
    final jiffy = _safeParse(dateStr);
    return jiffy?.dayOfWeek ?? 0;
  }

  /// 日期所在月份的天数（28–31）。解析失败返回 0。
  static int daysInMonth(String? dateStr) {
    final jiffy = _safeParse(dateStr);
    return jiffy?.daysInMonth ?? 0;
  }

  /// 日期是一年中的第几天（1–366）。解析失败返回 0。
  static int dayOfYear(String? dateStr) {
    final jiffy = _safeParse(dateStr);
    return jiffy?.dayOfYear ?? 0;
  }

  /// 日期是一年中的第几周（1–53）。解析失败返回 0。
  static int weekOfYear(String? dateStr) {
    final jiffy = _safeParse(dateStr);
    return jiffy?.weekOfYear ?? 0;
  }

  /// 在 [dateStr] 基础上增加 [duration]。
  static DateTime? addDuration(String? dateStr, {required Duration duration}) {
    final jiffy = _safeParse(dateStr);
    return jiffy?.addDuration(duration).dateTime;
  }

  /// 在 [dateStr] 基础上减去 [duration]。
  static DateTime? subtractDuration(
    String? dateStr, {
    required Duration duration,
  }) {
    final jiffy = _safeParse(dateStr);
    return jiffy?.subtractDuration(duration).dateTime;
  }

  // ────────────────────────────────────────────
  //  内部辅助
  // ────────────────────────────────────────────

  /// 安全解析 [dateStr]，输入为空或格式异常时返回 `null`。
  static Jiffy? _safeParse(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      return Jiffy.parse(dateStr);
    } catch (_) {
      return null;
    }
  }
}
