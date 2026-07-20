import 'package:decimal/decimal.dart';

/// 高精度数值工具类。
///
/// 基于 [Decimal] 封装，避免浮点数精度问题，适合金额、比例等场景。
///
/// ```dart
/// final sum = DecimalUtils.add('0.1', '0.2'); // "0.3"（非浮点数 0.300000...）
/// final q   = DecimalUtils.divide('10', '3', precision: 2); // "3.33"
/// ```
class FlDecimalUtils {
  FlDecimalUtils._();

  // ────────────────────────────────────────────
  //  解析
  // ────────────────────────────────────────────

  /// 解析字符串为 [Decimal]。空值或异常返回 [Decimal.zero]。
  static Decimal parse(String? number) {
    if (number == null || number.isEmpty) return Decimal.zero;
    return Decimal.tryParse(number) ?? Decimal.zero;
  }

  /// 尝试解析字符串为 [Decimal]，失败返回 `null`。
  static Decimal? tryParse(String? number) {
    if (number == null || number.isEmpty) return null;
    return Decimal.tryParse(number);
  }

  /// 解析 `double` 为 [Decimal]。空值返回 [Decimal.zero]。
  static Decimal parseDouble(double? number) {
    if (number == null) return Decimal.zero;
    return Decimal.tryParse(number.toString()) ?? Decimal.zero;
  }

  /// 尝试解析 `double` 为 [Decimal]，失败返回 `null`。
  static Decimal? tryParseDouble(double? number) {
    if (number == null) return null;
    return Decimal.tryParse(number.toString());
  }

  // ────────────────────────────────────────────
  //  比较
  // ────────────────────────────────────────────

  /// 返回 [a] 和 [b] 中的较大值。都为空时返回 `null`。
  static String? max(String? a, String? b) {
    if (a == null || a.isEmpty) return b;
    if (b == null || b.isEmpty) return a;
    return parse(a) > parse(b) ? a : b;
  }

  /// 返回 [a] 和 [b] 中的较小值。都为空时返回 `null`。
  static String? min(String? a, String? b) {
    if (a == null || a.isEmpty) return b;
    if (b == null || b.isEmpty) return a;
    return parse(a) < parse(b) ? a : b;
  }

  /// 是否为 `0`。
  static bool isZero(String? number) {
    return parse(number) == Decimal.zero;
  }

  /// `[a] < [b]`。
  static bool lessThan(String? a, String? b) => parse(a) < parse(b);

  /// `[a] > [b]`。
  static bool greaterThan(String? a, String? b) => parse(a) > parse(b);

  // ────────────────────────────────────────────
  //  四则运算
  // ────────────────────────────────────────────

  /// 加法：`[a] + [b]`。
  static String add(String? a, String? b) => (parse(a) + parse(b)).toString();

  /// 减法：`[a] - [b]`。
  static String subtract(String? a, String? b) =>
      (parse(a) - parse(b)).toString();

  /// 乘法：`[a] * [b]`。
  static String multiply(String? a, String? b) =>
      (parse(a) * parse(b)).toString();

  /// 除法：`[a] / [b]`。
  ///
  /// [precision] 控制无限小数时的截断位数（默认 18）。
  /// 除数为零时返回 [defaultResult]（默认 `"0"`）。
  static String divide(
    String? a,
    String? b, {
    int precision = 18,
    String defaultResult = '0',
  }) {
    final divisor = parse(b);
    if (divisor == Decimal.zero) return defaultResult;
    return (parse(a) / divisor)
        .toDecimal(scaleOnInfinitePrecision: precision)
        .toString();
  }

  /// 幂运算：`[a] ^ [exponent]`。[exponent] 必须为整数。
  static String pow(String? a, {required int exponent, int precision = 18}) {
    return parse(
      a,
    ).pow(exponent).toDecimal(scaleOnInfinitePrecision: precision).toString();
  }

  /// 移位（移动小数点）。正数左移，负数右移。
  static String shift(String? a, {required int value}) =>
      parse(a).shift(value).toString();

  // ────────────────────────────────────────────
  //  范围与舍入
  // ────────────────────────────────────────────

  /// 将数值限制在 `[min, max]` 范围内。
  ///
  /// 当 `max < min` 时抛出 [ArgumentError]。
  static String clamp(String? a, {String? min, String? max}) {
    final minDec = tryParse(min);
    final maxDec = tryParse(max);
    final value = parse(a);

    if (minDec != null && maxDec != null) {
      if (maxDec < minDec) {
        throw ArgumentError('max ($max) must be >= min ($min)');
      }
      return value.clamp(minDec, maxDec).toString();
    }
    if (minDec != null) {
      return (value > minDec ? value : minDec).toString();
    }
    if (maxDec != null) {
      return (value < maxDec ? value : maxDec).toString();
    }
    return value.toString();
  }

  /// 向下取整。[scale] 为保留小数位数（默认 0）。
  static String floor(String? a, {int scale = 0}) =>
      parse(a).floor(scale: scale).toString();

  /// 向上取整。[scale] 为保留小数位数（默认 0）。
  static String ceil(String? a, {int scale = 0}) =>
      parse(a).ceil(scale: scale).toString();

  /// 四舍五入。[scale] 为保留小数位数（默认 0）。
  static String round(String? a, {int scale = 0}) =>
      parse(a).round(scale: scale).toString();
}
