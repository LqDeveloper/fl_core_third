import 'package:flutter_test/flutter_test.dart';

import 'package:fl_core_third/src/utils/fl_date_time_utils.dart';

void main() {
  group('parse', () {
    test('标准日期', () {
      final dt = FlDateTimeUtils.parse('2024-01-15');
      expect(dt, isNotNull);
      expect(dt!.year, 2024);
      expect(dt.month, 1);
      expect(dt.day, 15);
    });

    test('带时间', () {
      final dt = FlDateTimeUtils.parse('2024-01-15 14:30:00');
      expect(dt, isNotNull);
      expect(dt!.hour, 14);
      expect(dt.minute, 30);
    });

    test('null/空/无效 返回 null', () {
      expect(FlDateTimeUtils.parse(null), isNull);
      expect(FlDateTimeUtils.parse(''), isNull);
      expect(FlDateTimeUtils.parse('not-a-date'), isNull);
    });

    test('isUtc=true 产生 UTC DateTime', () {
      final dt = FlDateTimeUtils.parse('2024-01-15', isUtc: true);
      expect(dt, isNotNull);
      expect(dt!.isUtc, isTrue);
      expect(dt.year, 2024);
    });
  });

  group('formatDate', () {
    test('基础格式', () {
      final dt = DateTime(2024, 1, 15, 14, 30, 0);
      expect(
        FlDateTimeUtils.formatDate(dt, format: 'yyyy-MM-dd'),
        '2024-01-15',
      );
      expect(FlDateTimeUtils.formatDate(dt, format: 'HH:mm'), '14:30');
    });

    test('null 返回 null', () {
      expect(FlDateTimeUtils.formatDate(null, format: 'yyyy-MM-dd'), isNull);
    });
  });

  group('formatDateStr', () {
    test('解析+格式化链路', () {
      expect(
        FlDateTimeUtils.formatDateStr('2024-01-15', format: 'yyyy/MM/dd'),
        '2024/01/15',
      );
    });

    test('null 返回 null', () {
      expect(FlDateTimeUtils.formatDateStr(null, format: 'yyyy-MM-dd'), isNull);
    });

    test('isUtc 透传', () {
      expect(
        FlDateTimeUtils.formatDateStr(
          '2024-01-15',
          format: 'yyyy-MM-dd',
          isUtc: true,
        ),
        '2024-01-15',
      );
    });
  });

  group('format', () {
    test('Jiffy 原生格式化', () {
      expect(
        FlDateTimeUtils.format('2024-01-15', format: 'yyyy/MM/dd'),
        '2024/01/15',
      );
    });

    test('null 返回 null', () {
      expect(FlDateTimeUtils.format(null, format: 'yyyy-MM-dd'), isNull);
    });
  });

  group('millisecondsSinceEpoch', () {
    test('有效日期', () {
      expect(
        FlDateTimeUtils.millisecondsSinceEpoch('2024-01-15'),
        greaterThan(0),
      );
    });

    test('无效输入返回 0', () {
      expect(FlDateTimeUtils.millisecondsSinceEpoch(null), 0);
      expect(FlDateTimeUtils.millisecondsSinceEpoch(''), 0);
      expect(FlDateTimeUtils.millisecondsSinceEpoch('bad'), 0);
    });
  });

  group('quarter', () {
    test('各季度', () {
      expect(FlDateTimeUtils.quarter('2024-01-15'), 1);
      expect(FlDateTimeUtils.quarter('2024-04-01'), 2);
      expect(FlDateTimeUtils.quarter('2024-07-01'), 3);
      expect(FlDateTimeUtils.quarter('2024-10-01'), 4);
    });

    test('null 返回 0', () {
      expect(FlDateTimeUtils.quarter(null), 0);
    });
  });

  group('dayOfWeek', () {
    test('有效日期返回 1-7', () {
      expect(FlDateTimeUtils.dayOfWeek('2024-01-15'), greaterThanOrEqualTo(1));
      expect(FlDateTimeUtils.dayOfWeek('2024-01-15'), lessThanOrEqualTo(7));
    });
  });

  group('daysInMonth', () {
    test('月份天数', () {
      expect(FlDateTimeUtils.daysInMonth('2024-01-15'), 31);
      expect(FlDateTimeUtils.daysInMonth('2024-04-15'), 30);
      expect(FlDateTimeUtils.daysInMonth('2024-02-15'), 29); // 闰年
      expect(FlDateTimeUtils.daysInMonth('2023-02-15'), 28); // 平年
    });

    test('null 返回 0', () {
      expect(FlDateTimeUtils.daysInMonth(null), 0);
    });
  });

  group('dayOfYear', () {
    test('一年中的天数', () {
      expect(FlDateTimeUtils.dayOfYear('2024-01-01'), 1);
      expect(FlDateTimeUtils.dayOfYear('2024-02-01'), 32);
      expect(FlDateTimeUtils.dayOfYear('2024-12-31'), 366); // 闰年
      expect(FlDateTimeUtils.dayOfYear('2023-12-31'), 365); // 平年
    });

    test('null 返回 0', () {
      expect(FlDateTimeUtils.dayOfYear(null), 0);
    });
  });

  group('weekOfYear', () {
    test('有效日期返回 1-53', () {
      expect(FlDateTimeUtils.weekOfYear('2024-06-15'), greaterThanOrEqualTo(1));
      expect(FlDateTimeUtils.weekOfYear('2024-06-15'), lessThanOrEqualTo(53));
    });
  });

  group('addDuration / subtractDuration', () {
    test('addDuration', () {
      final r = FlDateTimeUtils.addDuration(
        '2024-01-15',
        duration: const Duration(days: 10),
      );
      expect(r, isNotNull);
      expect(r!.day, 25);
    });

    test('addDuration 跨月', () {
      final r = FlDateTimeUtils.addDuration(
        '2024-01-25',
        duration: const Duration(days: 10),
      );
      expect(r, isNotNull);
      expect(r!.month, 2);
      expect(r.day, 4);
    });

    test('subtractDuration', () {
      final r = FlDateTimeUtils.subtractDuration(
        '2024-01-15',
        duration: const Duration(days: 5),
      );
      expect(r, isNotNull);
      expect(r!.day, 10);
    });

    test('subtractDuration 跨月', () {
      final r = FlDateTimeUtils.subtractDuration(
        '2024-01-05',
        duration: const Duration(days: 10),
      );
      expect(r, isNotNull);
      expect(r!.month, 12);
      expect(r.day, 26);
    });

    test('null 返回 null', () {
      expect(
        FlDateTimeUtils.addDuration(null, duration: Duration.zero),
        isNull,
      );
      expect(
        FlDateTimeUtils.subtractDuration(null, duration: Duration.zero),
        isNull,
      );
    });
  });
}
