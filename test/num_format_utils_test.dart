import 'package:flutter_test/flutter_test.dart';

import 'package:fl_core_third/src/utils/fl_num_format_utils.dart';

void main() {
  group('formatWithSeparator', () {
    test('正常千分位格式化', () {
      expect(FlNumFormatUtils.formatWithSeparator('1234567.89'), '1,234,567.89');
    });

    test('decimalDigits = 0 时四舍五入', () {
      expect(
        FlNumFormatUtils.formatWithSeparator('1234567.89', decimalDigits: 0),
        '1,234,568',
      );
    });

    test('floor 舍入模式', () {
      expect(
        FlNumFormatUtils.formatWithSeparator(
          '1234567.8999',
          roundingMode: FlRoundingMode.floor,
        ),
        '1,234,567.89',
      );
    });

    test('truncate 截断模式', () {
      expect(
        FlNumFormatUtils.formatWithSeparator(
          '1234567.1256',
          roundingMode: FlRoundingMode.truncate,
        ),
        '1,234,567.12',
      );
    });

    test('ceil 舍入模式', () {
      expect(
        FlNumFormatUtils.formatWithSeparator(
          '1234567.8911',
          roundingMode: FlRoundingMode.ceil,
        ),
        '1,234,567.90',
      );
    });

    test('空字符串返回 defVal', () {
      expect(FlNumFormatUtils.formatWithSeparator(''), '0.00');
      expect(FlNumFormatUtils.formatWithSeparator(null), '0.00');
    });

    test('无效输入返回 defVal', () {
      expect(FlNumFormatUtils.formatWithSeparator('abc'), '0.00');
      expect(FlNumFormatUtils.formatWithSeparator('abc', defVal: 'N/A'), 'N/A');
    });

    test('负数千分位', () {
      expect(
        FlNumFormatUtils.formatWithSeparator('-1234567.89'),
        '-1,234,567.89',
      );
    });
  });

  group('format', () {
    test('正常四舍五入', () {
      expect(FlNumFormatUtils.format('1234567.8999'), '1234567.90');
    });

    test('decimalDigits = 0', () {
      expect(
        FlNumFormatUtils.format('1234567.89', decimalDigits: 0),
        '1234568',
      );
    });

    test('ceil 舍入', () {
      expect(
        FlNumFormatUtils.format('1.2345', roundingMode: FlRoundingMode.ceil),
        '1.24',
      );
    });

    test('floor 舍入', () {
      expect(
        FlNumFormatUtils.format('1.2345', roundingMode: FlRoundingMode.floor),
        '1.23',
      );
    });

    test('truncate 舍入（正数）', () {
      expect(
        FlNumFormatUtils.format(
          '1.2399',
          roundingMode: FlRoundingMode.truncate,
        ),
        '1.23',
      );
    });

    test('truncate 舍入（负数）', () {
      expect(
        FlNumFormatUtils.format(
          '-1.2399',
          roundingMode: FlRoundingMode.truncate,
        ),
        '-1.23',
      );
    });

    test('无效输入返回 defVal', () {
      expect(FlNumFormatUtils.format(null), '0.00');
    });
  });

  group('formatTruncated', () {
    test('截断小数位（不四舍五入）', () {
      expect(FlNumFormatUtils.formatTruncated('1234.56789'), '1234.56');
    });

    test('等效于 format 的 truncate 模式', () {
      expect(
        FlNumFormatUtils.formatTruncated('1.2399'),
        FlNumFormatUtils.format(
          '1.2399',
          roundingMode: FlRoundingMode.truncate,
        ),
      );
    });

    test('decimalDigits = 0 返回整数部分', () {
      expect(
        FlNumFormatUtils.formatTruncated('1234.56789', decimalDigits: 0),
        '1234',
      );
    });
  });

  group('formatPercent', () {
    test('正常百分比', () {
      expect(FlNumFormatUtils.formatPercent('0.1234'), '12.34%');
    });

    test('整数百分比', () {
      expect(FlNumFormatUtils.formatPercent('0.5', decimalDigits: 0), '50%');
    });

    test('大于 100%', () {
      expect(FlNumFormatUtils.formatPercent('1.5'), '150.00%');
    });

    test('floor 舍入', () {
      expect(
        FlNumFormatUtils.formatPercent(
          '0.12345',
          roundingMode: FlRoundingMode.floor,
        ),
        '12.34%',
      );
    });

    test('ceil 舍入', () {
      expect(
        FlNumFormatUtils.formatPercent(
          '0.12341',
          roundingMode: FlRoundingMode.ceil,
        ),
        '12.35%',
      );
    });

    test('无效输入返回 defVal', () {
      expect(FlNumFormatUtils.formatPercent(null), '0.00%');
    });
  });

  group('formatCompactNumber', () {
    test('千', () {
      expect(FlNumFormatUtils.formatCompactNumber('1234'), '1.23K');
    });

    test('百万', () {
      expect(FlNumFormatUtils.formatCompactNumber('1234567'), '1.23M');
    });

    test('十亿', () {
      expect(FlNumFormatUtils.formatCompactNumber('1234567890'), '1.23B');
    });

    test('小数字', () {
      expect(FlNumFormatUtils.formatCompactNumber('123'), '123');
    });

    test('无效输入返回 defVal', () {
      expect(FlNumFormatUtils.formatCompactNumber(null), '0.00');
    });
  });

  group('formatScientific', () {
    test('正常科学计数法', () {
      expect(FlNumFormatUtils.formatScientific('1234567'), '1E6');
    });

    test('小数字', () {
      expect(FlNumFormatUtils.formatScientific('0.00123'), '1E-3');
    });

    test('零', () {
      expect(FlNumFormatUtils.formatScientific('0'), '0E0');
    });
  });

  group('formatCurrency', () {
    test('美元', () {
      expect(
        FlNumFormatUtils.formatCurrency('1234567.89', symbol: r'$'),
        r'$1,234,567.89',
      );
    });

    test('人民币', () {
      expect(
        FlNumFormatUtils.formatCurrency('1234567.89', symbol: '¥'),
        '¥1,234,567.89',
      );
    });

    test('decimalDigits = 0', () {
      expect(
        FlNumFormatUtils.formatCurrency(
          '1234.56',
          symbol: r'$',
          decimalDigits: 0,
        ),
        r'$1,235',
      );
    });

    test('floor 舍入', () {
      expect(
        FlNumFormatUtils.formatCurrency(
          '1234.567',
          symbol: r'$',
          roundingMode: FlRoundingMode.floor,
        ),
        r'$1,234.56',
      );
    });

    test('无效输入返回 符号 + defVal', () {
      expect(FlNumFormatUtils.formatCurrency(null, symbol: r'$'), r'$0.00');
    });
  });

  group('formatCompactCurrency', () {
    test('美元紧凑', () {
      expect(
        FlNumFormatUtils.formatCompactCurrency('1234567', symbol: r'$'),
        r'$1.23M',
      );
    });

    test('无效输入返回 符号 + defVal', () {
      expect(
        FlNumFormatUtils.formatCompactCurrency(null, symbol: '¥'),
        '¥0.00',
      );
    });
  });

  group('formatValidNumbers', () {
    test('保留 4 位有效小数', () {
      expect(
        FlNumFormatUtils.formatValidNumbers('0.00001234567'),
        '0.00001234',
      );
    });

    test('保留 2 位有效小数', () {
      expect(
        FlNumFormatUtils.formatValidNumbers('0.00001234567', maxCount: 2),
        '0.000012',
      );
    });

    test('去除末尾零', () {
      expect(FlNumFormatUtils.formatValidNumbers('0.12340000'), '0.1234');
    });

    test('全零返回 0', () {
      expect(FlNumFormatUtils.formatValidNumbers('0.00000000'), '0');
    });

    test('整数返回自身', () {
      expect(FlNumFormatUtils.formatValidNumbers('123'), '123');
    });

    test('空字符串返回 defValue', () {
      expect(FlNumFormatUtils.formatValidNumbers(''), '0.00');
      expect(FlNumFormatUtils.formatValidNumbers(null), '0.00');
    });
  });

  group('FlRoundingMode 综合', () {
    // ── format — 四种模式对比 ──

    test('format: 1.2345 @ scale=2', () {
      const input = '1.2345';
      expect(FlNumFormatUtils.format(input), '1.23');
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.floor),
        '1.23',
      );
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.ceil),
        '1.24',
      );
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.truncate),
        '1.23',
      );
    });

    test('format: -1.2345 @ scale=2', () {
      const input = '-1.2345';
      expect(FlNumFormatUtils.format(input), '-1.23');
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.floor),
        '-1.24',
      );
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.ceil),
        '-1.23',
      );
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.truncate),
        '-1.23',
      );
    });

    test('format: 1.2399 @ scale=2', () {
      const input = '1.2399';
      expect(FlNumFormatUtils.format(input), '1.24');
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.floor),
        '1.23',
      );
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.ceil),
        '1.24',
      );
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.truncate),
        '1.23',
      );
    });

    test('format: -1.2399 @ scale=2', () {
      const input = '-1.2399';
      expect(FlNumFormatUtils.format(input), '-1.24');
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.floor),
        '-1.24',
      );
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.ceil),
        '-1.23',
      );
      expect(
        FlNumFormatUtils.format(input, roundingMode: FlRoundingMode.truncate),
        '-1.23',
      );
    });

    // ── 边界值 ──

    test('format: 精确中间值 1.235 @ scale=2（round half-up 应为 1.24）', () {
      expect(FlNumFormatUtils.format('1.235'), '1.24');
      expect(
        FlNumFormatUtils.format('1.235', roundingMode: FlRoundingMode.floor),
        '1.23',
      );
      expect(
        FlNumFormatUtils.format('1.235', roundingMode: FlRoundingMode.ceil),
        '1.24',
      );
      expect(
        FlNumFormatUtils.format('1.235', roundingMode: FlRoundingMode.truncate),
        '1.23',
      );
    });

    test('format: 精确中间值 -1.235 @ scale=2（round half-up 应为 -1.24）', () {
      expect(FlNumFormatUtils.format('-1.235'), '-1.24');
      expect(
        FlNumFormatUtils.format('-1.235', roundingMode: FlRoundingMode.floor),
        '-1.24',
      );
      expect(
        FlNumFormatUtils.format('-1.235', roundingMode: FlRoundingMode.ceil),
        '-1.23',
      );
      expect(
        FlNumFormatUtils.format(
          '-1.235',
          roundingMode: FlRoundingMode.truncate,
        ),
        '-1.23',
      );
    });

    test('format: 已经是整数值 @ scale=2（舍入不影响）', () {
      expect(FlNumFormatUtils.format('5'), '5.00');
      expect(
        FlNumFormatUtils.format('5', roundingMode: FlRoundingMode.floor),
        '5.00',
      );
      expect(
        FlNumFormatUtils.format('5', roundingMode: FlRoundingMode.ceil),
        '5.00',
      );
      expect(
        FlNumFormatUtils.format('5', roundingMode: FlRoundingMode.truncate),
        '5.00',
      );
    });

    test('format: 零 @ scale=2', () {
      expect(FlNumFormatUtils.format('0'), '0.00');
      expect(
        FlNumFormatUtils.format('0', roundingMode: FlRoundingMode.floor),
        '0.00',
      );
      expect(
        FlNumFormatUtils.format('0', roundingMode: FlRoundingMode.ceil),
        '0.00',
      );
      expect(
        FlNumFormatUtils.format('0', roundingMode: FlRoundingMode.truncate),
        '0.00',
      );
    });

    test('format: scale=0 时四模式行为', () {
      expect(FlNumFormatUtils.format('1.5', decimalDigits: 0), '2');
      expect(
        FlNumFormatUtils.format(
          '1.5',
          decimalDigits: 0,
          roundingMode: FlRoundingMode.floor,
        ),
        '1',
      );
      expect(
        FlNumFormatUtils.format(
          '1.5',
          decimalDigits: 0,
          roundingMode: FlRoundingMode.ceil,
        ),
        '2',
      );
      expect(
        FlNumFormatUtils.format(
          '1.5',
          decimalDigits: 0,
          roundingMode: FlRoundingMode.truncate,
        ),
        '1',
      );
    });

    test('format: scale=0 负数', () {
      expect(FlNumFormatUtils.format('-1.5', decimalDigits: 0), '-2');
      expect(
        FlNumFormatUtils.format(
          '-1.5',
          decimalDigits: 0,
          roundingMode: FlRoundingMode.floor,
        ),
        '-2',
      );
      expect(
        FlNumFormatUtils.format(
          '-1.5',
          decimalDigits: 0,
          roundingMode: FlRoundingMode.ceil,
        ),
        '-1',
      );
      expect(
        FlNumFormatUtils.format(
          '-1.5',
          decimalDigits: 0,
          roundingMode: FlRoundingMode.truncate,
        ),
        '-1',
      );
    });

    test('format: scale=3 精度', () {
      expect(FlNumFormatUtils.format('1.12345', decimalDigits: 3), '1.123');
      expect(
        FlNumFormatUtils.format(
          '1.12345',
          decimalDigits: 3,
          roundingMode: FlRoundingMode.ceil,
        ),
        '1.124',
      );
    });

    // ── formatWithSeparator 舍入场景 ──

    test('formatWithSeparator: round 对比 truncate', () {
      expect(FlNumFormatUtils.formatWithSeparator('9999.9999'), '10,000.00');
      expect(
        FlNumFormatUtils.formatWithSeparator(
          '9999.9999',
          roundingMode: FlRoundingMode.floor,
        ),
        '9,999.99',
      );
      expect(
        FlNumFormatUtils.formatWithSeparator(
          '9999.9999',
          roundingMode: FlRoundingMode.truncate,
        ),
        '9,999.99',
      );
    });

    test('formatWithSeparator: ceil 进位', () {
      expect(
        FlNumFormatUtils.formatWithSeparator(
          '9999.0001',
          roundingMode: FlRoundingMode.ceil,
        ),
        '9,999.01',
      );
      expect(
        FlNumFormatUtils.formatWithSeparator(
          '9999.0001',
          roundingMode: FlRoundingMode.floor,
        ),
        '9,999.00',
      );
    });

    // ── formatPercent 舍入场景 ──

    test('formatPercent: round 对比 floor/ceil', () {
      expect(FlNumFormatUtils.formatPercent('0.12345'), '12.35%');
      expect(
        FlNumFormatUtils.formatPercent(
          '0.12345',
          roundingMode: FlRoundingMode.floor,
        ),
        '12.34%',
      );
      expect(
        FlNumFormatUtils.formatPercent(
          '0.12345',
          roundingMode: FlRoundingMode.ceil,
        ),
        '12.35%',
      );
      expect(
        FlNumFormatUtils.formatPercent(
          '0.12341',
          roundingMode: FlRoundingMode.ceil,
        ),
        '12.35%',
      );
      expect(
        FlNumFormatUtils.formatPercent(
          '0.12341',
          roundingMode: FlRoundingMode.truncate,
        ),
        '12.34%',
      );
    });

    test('formatPercent: 精确中间值', () {
      expect(FlNumFormatUtils.formatPercent('0.1250'), '12.50%');
      expect(
        FlNumFormatUtils.formatPercent(
          '0.1250',
          roundingMode: FlRoundingMode.floor,
        ),
        '12.50%',
      );
      expect(
        FlNumFormatUtils.formatPercent(
          '0.1250',
          roundingMode: FlRoundingMode.ceil,
        ),
        '12.50%',
      );
      expect(
        FlNumFormatUtils.formatPercent(
          '0.1250',
          roundingMode: FlRoundingMode.truncate,
        ),
        '12.50%',
      );
    });

    test('formatPercent: 大值场景', () {
      expect(FlNumFormatUtils.formatPercent('2.5', decimalDigits: 0), '250%');
      expect(
        FlNumFormatUtils.formatPercent(
          '2.5',
          decimalDigits: 0,
          roundingMode: FlRoundingMode.floor,
        ),
        '250%',
      );
      expect(
        FlNumFormatUtils.formatPercent(
          '2.5',
          decimalDigits: 0,
          roundingMode: FlRoundingMode.ceil,
        ),
        '250%',
      );
    });

    // ── formatCurrency 舍入场景 ──

    test('formatCurrency: round 对比 truncate', () {
      expect(
        FlNumFormatUtils.formatCurrency('1234.567', symbol: r'$'),
        r'$1,234.57',
      );
      expect(
        FlNumFormatUtils.formatCurrency(
          '1234.567',
          symbol: r'$',
          roundingMode: FlRoundingMode.floor,
        ),
        r'$1,234.56',
      );
      expect(
        FlNumFormatUtils.formatCurrency(
          '1234.567',
          symbol: r'$',
          roundingMode: FlRoundingMode.truncate,
        ),
        r'$1,234.56',
      );
      expect(
        FlNumFormatUtils.formatCurrency(
          '1234.567',
          symbol: r'$',
          roundingMode: FlRoundingMode.ceil,
        ),
        r'$1,234.57',
      );
    });

    test('formatCurrency: 负数舍入', () {
      expect(
        FlNumFormatUtils.formatCurrency(
          '-1234.567',
          symbol: r'$',
          roundingMode: FlRoundingMode.floor,
        ),
        r'-$1,234.57',
      );
      expect(
        FlNumFormatUtils.formatCurrency(
          '-1234.567',
          symbol: r'$',
          roundingMode: FlRoundingMode.ceil,
        ),
        r'-$1,234.56',
      );
      expect(
        FlNumFormatUtils.formatCurrency(
          '-1234.567',
          symbol: r'$',
          roundingMode: FlRoundingMode.truncate,
        ),
        r'-$1,234.56',
      );
    });

    // ── 统一验证：多方法同值同模式结果一致性 ──

    test('round 模式：format 与 formatWithSeparator 小数部分一致', () {
      final a = FlNumFormatUtils.format('1234.5678');
      final b = FlNumFormatUtils.formatWithSeparator('1234.5678');
      expect(a, '1234.57');
      expect(b, '1,234.57');
    });

    test('floor 模式：format 与 formatWithSeparator 小数部分一致', () {
      final a = FlNumFormatUtils.format(
        '1234.5678',
        roundingMode: FlRoundingMode.floor,
      );
      final b = FlNumFormatUtils.formatWithSeparator(
        '1234.5678',
        roundingMode: FlRoundingMode.floor,
      );
      expect(a, '1234.56');
      expect(b, '1,234.56');
    });
  });
}
