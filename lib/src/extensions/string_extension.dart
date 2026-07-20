import 'package:decimal/decimal.dart';

import '../utils/fl_crypto_utils.dart';
import '../utils/fl_date_time_utils.dart';
import '../utils/fl_decimal_utils.dart';
import '../utils/fl_num_format_utils.dart';

/// 字符串加密扩展方法。
///
/// 提供 MD5、SHA-1/256/512 哈希、HMAC 签名、Base64 编解码、十六进制转换等操作。
extension CryptoStringExtension on String {
  /// MD5 哈希，返回 32 位小写十六进制字符串。
  String get md5 => FlCryptoUtils.md5(this);

  /// SHA-1 哈希，返回 40 位小写十六进制字符串。
  String get sha1 => FlCryptoUtils.sha1(this);

  /// SHA-256 哈希，返回 64 位小写十六进制字符串。
  String get sha256 => FlCryptoUtils.sha256(this);

  /// SHA-512 哈希，返回 128 位小写十六进制字符串。
  String get sha512 => FlCryptoUtils.sha512(this);

  /// HMAC 签名，默认使用 SHA-256。
  String hmac(
    String? key, {
    FlCryptoAlgorithm algorithm = FlCryptoAlgorithm.sha256,
  }) {
    return FlCryptoUtils.hmac(key, this, algorithm: algorithm);
  }

  /// 将十六进制字符串解码为字节列表。
  List<int> get hexDecode => FlCryptoUtils.hexDecode(this);

  /// Base64 编码。
  String get base64Encode => FlCryptoUtils.base64Encode(this);

  /// Base64 解码。
  String get base64Decode => FlCryptoUtils.base64Decode(this);
}

/// 数字格式化扩展方法。
extension NumFormatExtension on String {
  /// 千位分隔符格式化。
  ///
  /// ```dart
  /// '1234567.89'.formatWithSeparator();           // "1,234,567.89"
  /// '1234567.89'.formatWithSeparator(decimalDigits: 0); // "1,234,568"
  /// ```
  String formatWithSeparator({
    int decimalDigits = 2,
    String defVal = '0.00',
    FlRoundingMode roundingMode = FlRoundingMode.round,
  }) {
    return FlNumFormatUtils.formatWithSeparator(
      this,
      decimalDigits: decimalDigits,
      defVal: defVal,
      roundingMode: roundingMode,
    );
  }

  /// 普通数字格式化（无千分位）。
  ///
  /// ```dart
  /// '1234.5678'.formatNumber();                        // "1234.57"
  /// '1234.5678'.formatNumber(roundingMode: FlRoundingMode.floor); // "1234.56"
  /// ```
  String formatNumber({
    int decimalDigits = 2,
    String defVal = '0.00',
    FlRoundingMode roundingMode = FlRoundingMode.round,
  }) {
    return FlNumFormatUtils.format(
      this,
      decimalDigits: decimalDigits,
      defVal: defVal,
      roundingMode: roundingMode,
    );
  }

  /// 截断格式化（不四舍五入，等价于 `formatNumber` 的 `truncate` 模式）。
  ///
  /// ```dart
  /// '1234.56789'.formatTruncated(); // "1234.56"
  /// ```
  String formatTruncated({int decimalDigits = 2, String defVal = '0.00'}) {
    return FlNumFormatUtils.formatTruncated(
      this,
      decimalDigits: decimalDigits,
      defVal: defVal,
    );
  }

  /// 百分比格式化。[this] 为小数形式（如 `'0.1234'` → `'12.34%'`）。
  ///
  /// ```dart
  /// '0.1234'.formatPercent(); // "12.34%"
  /// ```
  String formatPercent({
    int decimalDigits = 2,
    String defVal = '0.00%',
    FlRoundingMode roundingMode = FlRoundingMode.round,
  }) {
    return FlNumFormatUtils.formatPercent(
      this,
      decimalDigits: decimalDigits,
      defVal: defVal,
      roundingMode: roundingMode,
    );
  }

  /// 紧凑数字格式化（如 `'1234567'` → `'1.23M'`）。
  String formatCompact({String defVal = '0.00'}) {
    return FlNumFormatUtils.formatCompactNumber(this, defVal: defVal);
  }

  /// 科学计数法格式化。
  String formatScientific({String defVal = '0.00'}) {
    return FlNumFormatUtils.formatScientific(this, defVal: defVal);
  }

  /// 货币格式化。
  ///
  /// ```dart
  /// '1234.56'.formatCurrency(symbol: '\$'); // "\$1,234.56"
  /// ```
  String formatCurrency({
    required String symbol,
    String defVal = '0.00',
    String? locale,
    int decimalDigits = 2,
    FlRoundingMode roundingMode = FlRoundingMode.round,
  }) {
    return FlNumFormatUtils.formatCurrency(
      this,
      symbol: symbol,
      defVal: defVal,
      locale: locale,
      decimalDigits: decimalDigits,
      roundingMode: roundingMode,
    );
  }

  /// 紧凑货币格式。
  String formatCompactCurrency({
    required String symbol,
    String defVal = '0.00',
    String? locale,
  }) {
    return FlNumFormatUtils.formatCompactCurrency(
      this,
      symbol: symbol,
      defVal: defVal,
      locale: locale,
    );
  }

  /// 保留 [maxCount] 位有效小数位（适合极小值）。
  ///
  /// ```dart
  /// '0.00001234567'.formatValidNumbers();  // "0.00001234"
  /// ```
  String formatValidNumbers({int maxCount = 4, String defValue = '0.00'}) {
    return FlNumFormatUtils.formatValidNumbers(
      this,
      maxCount: maxCount,
      defValue: defValue,
    );
  }
}

/// 高精度数值扩展方法。
///
/// 封装 [FlDecimalUtils]，基于 [Decimal] 避免浮点数精度问题。
extension DecimalExtension on String {
  /// 解析为 [Decimal]。失败返回 [Decimal.zero]。
  ///
  /// ```dart
  /// final d = '123.456'.toDecimal();
  /// ```
  Decimal get toDecimal => FlDecimalUtils.parse(this);

  /// 尝试解析为 [Decimal]，失败返回 `null`。
  Decimal? get tryToDecimal => FlDecimalUtils.tryParse(this);

  /// 是否为 `0`。
  bool get isZero => FlDecimalUtils.isZero(this);

  /// 与 [other] 比较：`[this] > [other]`。
  bool greaterThan(String other) => FlDecimalUtils.greaterThan(this, other);

  /// 与 [other] 比较：`[this] < [other]`。
  bool lessThan(String other) => FlDecimalUtils.lessThan(this, other);

  /// 与 [other] 中的较大值。
  ///
  /// ```dart
  /// '10.5'.max('20.3'); // "20.3"
  /// ```
  String? max(String? other) => FlDecimalUtils.max(this, other);

  /// 与 [other] 中的较小值。
  String? min(String? other) => FlDecimalUtils.min(this, other);

  /// 加法：`[this] + [other]`。
  ///
  /// ```dart
  /// '0.1'.add('0.2'); // "0.3"（非浮点数 0.300000...）
  /// ```
  String add(String? other) => FlDecimalUtils.add(this, other);

  /// 减法：`[this] - [other]`。
  String subtract(String? other) => FlDecimalUtils.subtract(this, other);

  /// 乘法：`[this] * [other]`。
  String multiply(String? other) => FlDecimalUtils.multiply(this, other);

  /// 除法：`[this] / [other]`。
  ///
  /// [precision] 控制无限小数时的截断位数（默认 18）。
  /// [other] 为零时返回 [defaultResult]（默认 `"0"`）。
  String divide(
    String? other, {
    int precision = 18,
    String defaultResult = '0',
  }) {
    return FlDecimalUtils.divide(
      this,
      other,
      precision: precision,
      defaultResult: defaultResult,
    );
  }

  /// 幂运算：`[this] ^ [exponent]`。[exponent] 必须为整数。
  String pow({required int exponent, int precision = 18}) {
    return FlDecimalUtils.pow(this, exponent: exponent, precision: precision);
  }

  /// 移位（移动小数点）。正数左移，负数右移。
  String shift({required int value}) =>
      FlDecimalUtils.shift(this, value: value);

  /// 将数值限制在 `[min, max]` 范围内。
  String clamp({String? min, String? max}) {
    return FlDecimalUtils.clamp(this, min: min, max: max);
  }

  /// 向下取整。[scale] 为保留小数位数（默认 0）。
  String floor({int scale = 0}) => FlDecimalUtils.floor(this, scale: scale);

  /// 向上取整。[scale] 为保留小数位数（默认 0）。
  String ceil({int scale = 0}) => FlDecimalUtils.ceil(this, scale: scale);

  /// 四舍五入。[scale] 为保留小数位数（默认 0）。
  String roundDecimal({int scale = 0}) =>
      FlDecimalUtils.round(this, scale: scale);
}

/// 日期时间扩展方法。
extension DateTimeStringExtension on String {
  /// 解析日期字符串为 [DateTime]。
  ///
  /// ```dart
  /// final dt = '2023-12-25'.toDateTime();
  /// ```
  DateTime? toDateTime() => FlDateTimeUtils.parse(this);

  /// 按 [format] 模式格式化日期字符串。
  ///
  /// 支持的占位符：`yyyy` / `MM` / `dd` / `HH` / `mm` / `ss` 等。
  ///
  /// ```dart
  /// '2023-12-25'.formatDate(format: 'yyyy/MM/dd'); // "2023/12/25"
  /// ```
  String? formatDate({required String format, bool isUtc = false}) {
    return FlDateTimeUtils.formatDateStr(this, format: format, isUtc: isUtc);
  }

  /// 使用 Jiffy 原生模式格式化。
  String? formatJiffy({required String format, bool isUtc = false}) {
    return FlDateTimeUtils.format(this, format: format, isUtc: isUtc);
  }

  /// 毫秒时间戳。解析失败返回 0。
  int get epochMs => FlDateTimeUtils.millisecondsSinceEpoch(this);

  /// 日期所在季度（1–4）。解析失败返回 0。
  int get quarter => FlDateTimeUtils.quarter(this);

  /// 日期是星期几（1 = 周一 … 7 = 周日）。解析失败返回 0。
  int get dayOfWeek => FlDateTimeUtils.dayOfWeek(this);

  /// 日期所在月份的天数（28–31）。解析失败返回 0。
  int get daysInMonth => FlDateTimeUtils.daysInMonth(this);

  /// 日期是一年中的第几天（1–366）。解析失败返回 0。
  int get dayOfYear => FlDateTimeUtils.dayOfYear(this);

  /// 日期是一年中的第几周（1–53）。解析失败返回 0。
  int get weekOfYear => FlDateTimeUtils.weekOfYear(this);

  /// 在日期基础上增加 [duration]。
  DateTime? addDuration(Duration duration) {
    return FlDateTimeUtils.addDuration(this, duration: duration);
  }

  /// 在日期基础上减去 [duration]。
  DateTime? subtractDuration(Duration duration) {
    return FlDateTimeUtils.subtractDuration(this, duration: duration);
  }
}
