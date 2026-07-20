import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

enum FlRoundingMode {
  /// 1. 截断 (直接去掉小数部分，正数向下取，负数向上取。例如: 1.11 -> 1.1, 1.15 -> 1.1)
  truncate,

  /// 2. 四舍五入 (往数轴正方向靠拢。例如: 1.16，保留一位小数，是1.2)
  round,

  /// 3. 向上取整 (往数轴正方向靠拢。例如: 1.11，保留一位小数，是1.2)
  ceil,

  /// 4. 向下取整 (往数轴负方向靠拢。例如: 1.11，保留一位小数，是1.1)
  floor,
}

/// 数字格式化工具类。
///
/// 封装 [NumberFormat] + [Decimal] 提供格式化、截断、百分比、紧凑、科学计数法、货币等能力。
///
/// ```dart
/// FlNumFormatUtils.formatWithSeparate('1234567.89');       // "1,234,567.89"
/// FlNumFormatUtils.formatPercent('0.1234');                // "12.34%"
/// FlNumFormatUtils.formatCompactNumber('1234567');          // "1.2M"
/// FlNumFormatUtils.formatCurrency('1234.56', symbol: '\$'); // "\$1,234.56"
/// ```
class FlNumFormatUtils {
  FlNumFormatUtils._();

  /// 解析字符串为 [num]。空值或格式异常返回 `null`。
  static num? _getNumVal(String? numStr) {
    if (numStr == null || numStr.isEmpty) return null;
    return num.tryParse(numStr);
  }

  /// 根据 [decimalDigits] 构建 [NumberFormat] 小数位模式（不含千分位），
  /// 如 `decimalDigits=2` → `"0.00"`。
  static NumberFormat _buildPattern(int decimalDigits) {
    if (decimalDigits <= 0) return NumberFormat('0');
    return NumberFormat('0.${'0' * decimalDigits}');
  }

  /// 构建千分位模式，如 `decimalDigits=2` → `"#,###.00"`。
  static NumberFormat _buildSeparatePattern(int decimalDigits) {
    if (decimalDigits <= 0) return NumberFormat('#,###');
    return NumberFormat('#,###.${'0' * decimalDigits}');
  }

  // ────────────────────────────────────────────
  //  基础格式化
  // ────────────────────────────────────────────

  /// 对 [value] 按 [mode] 舍入到 [decimalDigits] 位小数。
  static Decimal _applyRounding(
    Decimal value,
    int decimalDigits,
    FlRoundingMode mode,
  ) {
    final scale = decimalDigits < 0 ? 0 : decimalDigits;
    switch (mode) {
      case FlRoundingMode.round:
        return value.round(scale: scale);
      case FlRoundingMode.floor:
        return value.floor(scale: scale);
      case FlRoundingMode.ceil:
        return value.ceil(scale: scale);
      case FlRoundingMode.truncate:
        return value < Decimal.zero
            ? value.ceil(scale: scale)
            : value.floor(scale: scale);
    }
  }

  /// 千位分隔符格式化。
  ///
  /// ```dart
  /// FlNumFormatUtils.formatWithSeparate('1234567.89');                 // "1,234,567.89"
  /// FlNumFormatUtils.formatWithSeparate('1234567.8999', decimalDigits: 0); // "1,234,568"
  /// ```
  static String formatWithSeparate(
    String? numStr, {
    int decimalDigits = 2,
    String defVal = '0.00',
    FlRoundingMode roundingMode = FlRoundingMode.round,
  }) {
    final numVal = _getNumVal(numStr);
    if (numVal == null) return defVal;
    try {
      final decimal = Decimal.tryParse(numVal.toString()) ?? Decimal.zero;
      final rounded = _applyRounding(decimal, decimalDigits, roundingMode);
      return _buildSeparatePattern(decimalDigits).format(rounded.toDouble());
    } catch (_) {
      return defVal;
    }
  }

  /// 普通格式化（无千分位）。
  ///
  /// ```dart
  /// FlNumFormatUtils.format('1234567.8999');                     // "1234567.90"
  /// FlNumFormatUtils.format('1234567.8999', roundingMode: FlRoundingMode.floor); // "1234567.89"
  /// ```
  static String format(
    String? numStr, {
    int decimalDigits = 2,
    String defVal = '0.00',
    FlRoundingMode roundingMode = FlRoundingMode.round,
  }) {
    final numVal = _getNumVal(numStr);
    if (numVal == null) return defVal;
    try {
      final decimal = Decimal.tryParse(numVal.toString()) ?? Decimal.zero;
      final rounded = _applyRounding(decimal, decimalDigits, roundingMode);
      return _buildPattern(decimalDigits).format(rounded.toDouble());
    } catch (_) {
      return defVal;
    }
  }

  /// 截断格式化（不四舍五入，等价于 `format` 的 `FlRoundingMode.truncate`）。
  static String formatTruncated(
    String? numStr, {
    int decimalDigits = 2,
    String defVal = '0.00',
  }) {
    return format(
      numStr,
      decimalDigits: decimalDigits,
      defVal: defVal,
      roundingMode: FlRoundingMode.truncate,
    );
  }

  // ────────────────────────────────────────────
  //  百分比 / 紧凑 / 科学计数法
  // ────────────────────────────────────────────

  /// 百分比格式化。[numStr] 为小数形式（如 `0.1234` → `"12.34%"`）。
  ///
  /// ```dart
  /// FlNumFormatUtils.formatPercent('0.1234');        // "12.34%"
  /// FlNumFormatUtils.formatPercent('0.1234', decimalDigits: 0); // "12%"
  /// FlNumFormatUtils.formatPercent('0.12345', roundingMode: FlRoundingMode.floor); // "12.34%"
  /// ```
  static String formatPercent(
    String? numStr, {
    int decimalDigits = 2,
    String defVal = '0.00%',
    FlRoundingMode roundingMode = FlRoundingMode.round,
  }) {
    final numVal = _getNumVal(numStr);
    if (numVal == null) return defVal;
    try {
      // 先转为百分比值（*100），再按指定模式舍入
      final decimal =
          (Decimal.tryParse(numVal.toString()) ?? Decimal.zero) *
          Decimal.fromInt(100);
      final rounded = _applyRounding(decimal, decimalDigits, roundingMode);
      return '${_buildPattern(decimalDigits).format(rounded.toDouble())}%';
    } catch (_) {
      return defVal;
    }
  }

  /// 紧凑数字：`1234567` → `"1.2M"`。
  static String formatCompactNumber(String? numStr, {String defVal = "0.00"}) {
    final numVal = _getNumVal(numStr);
    if (numVal == null) return defVal;
    try {
      return NumberFormat.compact().format(numVal);
    } catch (_) {
      return defVal;
    }
  }

  /// 科学计数法：`1234567` → `"1.234567E6"`。
  static String formatScientific(String? numStr, {String defVal = "0.00"}) {
    final numVal = _getNumVal(numStr);
    if (numVal == null) return defVal;
    try {
      return NumberFormat.scientificPattern().format(numVal);
    } catch (_) {
      return defVal;
    }
  }

  // ────────────────────────────────────────────
  //  货币
  // ────────────────────────────────────────────

  /// 货币格式化。
  ///
  /// ```dart
  /// FlNumFormatUtils.formatCurrency('1234567.89', symbol: '\$');   // "\$1,234,567.89"
  /// FlNumFormatUtils.formatCurrency('1234567.89', symbol: '¥', decimalDigits: 0); // "¥1,234,568"
  /// FlNumFormatUtils.formatCurrency('1234.567', symbol: '\$', roundingMode: FlRoundingMode.floor); // "\$1,234.56"
  /// ```
  static String formatCurrency(
    String? numStr, {
    required String symbol,
    String defVal = "0.00",
    String? locale,
    int decimalDigits = 2,
    FlRoundingMode roundingMode = FlRoundingMode.round,
  }) {
    final numVal = _getNumVal(numStr);
    if (numVal == null) return "$symbol$defVal";
    try {
      final decimal = Decimal.tryParse(numVal.toString()) ?? Decimal.zero;
      final rounded = _applyRounding(decimal, decimalDigits, roundingMode);
      return NumberFormat.currency(
        locale: locale,
        symbol: symbol,
        decimalDigits: decimalDigits,
      ).format(rounded.toDouble());
    } catch (_) {
      return "$symbol$defVal";
    }
  }

  /// 紧凑货币格式：`1234567` + `\$` → `"\$1.2M"`。
  static String formatCompactCurrency(
    String? numStr, {
    required String symbol,
    String defVal = "0.00",
    String? locale,
  }) {
    final numVal = _getNumVal(numStr);
    if (numVal == null) return "$symbol$defVal";
    try {
      return NumberFormat.compactCurrency(
        locale: locale,
        symbol: symbol,
      ).format(numVal);
    } catch (_) {
      return "$symbol$defVal";
    }
  }

  // ────────────────────────────────────────────
  //  有效数字
  // ────────────────────────────────────────────

  /// 保留 [maxCount] 位有效小数位。
  ///
  /// 去除前导零和末尾无效零，适合显示极小值（如 `0.00001234567`）。
  ///
  /// ```dart
  /// FlNumFormatUtils.formatValidNumbers('0.00001234567');        // "0.00001234"
  /// FlNumFormatUtils.formatValidNumbers('0.00001234567', maxCount: 2); // "0.000012"
  /// FlNumFormatUtils.formatValidNumbers('0.12340000');           // "0.1234"
  /// FlNumFormatUtils.formatValidNumbers('0.00000000');           // "0"
  /// ```
  static String formatValidNumbers(
    String? value, {
    int maxCount = 4,
    String defValue = "0.00",
  }) {
    if (value == null || value.isEmpty) return defValue;
    final decimal = Decimal.tryParse(value) ?? Decimal.zero;
    if (decimal == Decimal.zero) return decimal.toString();

    final str = decimal.toString();
    final dotIndex = str.indexOf('.');
    if (dotIndex == -1) return str; // 无小数部分

    final intPart = str.substring(0, dotIndex);
    final fracPart = str.substring(dotIndex + 1);

    // 找到第一个非零小数位
    var firstNonZero = -1;
    for (var i = 0; i < fracPart.length; i++) {
      if (fracPart[i] != '0') {
        firstNonZero = i;
        break;
      }
    }
    // 全零 → 返回整数部分
    if (firstNonZero == -1) return intPart;

    // 截取到 maxCount 位有效数字
    final end = firstNonZero + maxCount;
    final trimmedFrac = fracPart.substring(
      0,
      end > fracPart.length ? fracPart.length : end,
    );

    return _removeTrailingZeros('$intPart.$trimmedFrac');
  }

  /// 移除小数末尾的无效零。
  ///
  /// `"1.2300"` → `"1.23"`, `"1.0000"` → `"1"`。
  static String _removeTrailingZeros(String number) {
    if (!number.contains('.')) return number;
    // 先去掉末尾零，如果小数点后全为零则去掉小数点
    var result = number;
    while (result.endsWith('0')) {
      result = result.substring(0, result.length - 1);
    }
    if (result.endsWith('.')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }
}
