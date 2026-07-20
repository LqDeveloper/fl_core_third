# dartx: ^1.2.0 使用文档

> **dartx** 是 Dart 语言的"超能力"扩展库，由 Simon Leier 开发（GitHub: [leisim/dartx](https://github.com/leisim/dartx)）。
>
> pub.dev 评分 160/160，1.03k likes，74 万+ 下载量，Apache-2.0 协议。

---

## 目录

1. [概述](#1-概述)
2. [安装与导入](#2-安装与导入)
3. [String 扩展](#3-string-扩展)
4. [Iterable / List 扩展](#4-iterable--list-扩展)
5. [Map 扩展](#5-map-扩展)
6. [num / int / double 扩展](#6-num--int--double-扩展)
7. [Comparator 扩展](#7-comparator-扩展)
8. [Range 与 Progression](#8-range-与-progression)
9. [函数式编程扩展](#9-函数式编程扩展)
10. [时间工具（time.dart 导出）](#10-时间工具timedart-导出)
11. [IO 扩展（dartx_io）](#11-io-扩展dartx_io)
12. [实际应用场景](#12-实际应用场景)
13. [注意事项与最佳实践](#13-注意事项与最佳实践)

---

## 1. 概述

`dartx` 是一套 Dart 静态扩展方法集合，受 Kotlin 标准库启发，为 Dart 原生类型（String、Iterable、Map、num、DateTime 等）提供了大量实用的链式调用方法。

**核心设计理念：**

- 零运行时开销的静态扩展（extension methods）
- 链式调用，减少临时变量和嵌套
- 与 Dart 原生 API 互补而非替代
- 不引入第三方依赖的黑魔法

> 如果你有 Kotlin 开发背景，会发现大量熟悉的 API（`.slice()`、`.sortedBy()`、`.distinctBy()`、`.groupBy()`、`.chunkWhile()` 等）。

---

## 2. 安装与导入

### pubspec.yaml

```yaml
dependencies:
  dartx: ^1.2.0
```

### 导入

```dart
// 核心扩展（String、Iterable、Map、num 等）
import 'package:dartx/dartx.dart';

// IO 相关扩展（File、Directory）
import 'package:dartx/dartx_io.dart';
```

---

## 3. String 扩展

dartx 为 `String` 提供了大量实用的扩展方法，覆盖了判空、大小写转换、编解码、子串操作等高频需求。

### 3.1 判空/判空系列

```dart
String? nullable;
String empty = '';
String blank = '   ';
String text = 'Hello';

// 对可空 String 安全调用
nullable.isNullOrEmpty;    // true
nullable.isNullOrBlank;    // true
nullable.isNotNullOrEmpty; // false
nullable.isNotNullOrBlank; // false

// 对非空 String
empty.isNullOrEmpty;   // true
blank.isNullOrBlank;   // true
blank.isBlank;         // true
blank.isNotBlank;      // false
text.isNotBlank;       // true
text.isNotNullOrEmpty; // true

// 安全兜底
final result = nullable.orEmpty(); // ''（而非 null）
```

### 3.2 大小写操作

```dart
'abcd'.capitalize();   // 'Abcd'
'Abcd'.capitalize();   // 'Abcd'（已大写则不变）
'ABCD'.decapitalize(); // 'aBCD'
'abcd'.decapitalize(); // 'abcd'（已小写则不变）

// 检查
'abc'.isLowerCase; // true
'ABC'.isUpperCase; // true
'abC'.isLowerCase; // false
'   '.isLowerCase; // true（空白字符）
```

### 3.3 前缀/后缀/环绕处理

```dart
'James Bond'.removePrefix('James ');     // 'Bond'
'100ms'.removeSuffix('ms');              // '100'
'<p>Some HTML</p>'
    .removeSurrounding(prefix: '<p>', suffix: '</p>'); // 'Some HTML'

// 链式使用
'  Hello World  '
    .removePrefix('  ')
    .removeSuffix('  '); // 'Hello World'
```

### 3.4 字符串解析与类型检查

```dart
// 类型检查
'123'.isInt;           // true
'12.5'.isDouble;       // true
'1,000'.isInt;         // false（带逗号）
'1.0'.isInt;           // false
'abc123'.isDouble;     // false

// 安全解析（返回 null 而非抛异常）
'12345'.toIntOrNull();       // 12345
'123-45'.toIntOrNull();      // null
'1'.toDoubleOrNull();        // 1.0
'1.2'.toDoubleOrNull();      // 1.2
''.toDoubleOrNull();         // null

// 带进制的解析
'100'.toInt(radix: 2);   // 4（二进制）
'100'.toInt(radix: 16);  // 256（十六进制）
'FF'.toInt(radix: 16);   // 255
```

### 3.5 子串操作

```dart
'awesomeString'.slice(0, 6);   // 'awesome'
'awesomeString'.slice(7);      // 'String'
'awesomeString'.slice(0, -4);  // 'awesomeStr'

// 反转
'abc🤔'.reversed; // '🤔cba'
```

### 3.6 编解码

```dart
// URL 编解码
const url = 'Hello Ladies + Gentlemen!';
url.urlEncode; // 'Hello%20Ladies%20+%20Gentlemen!'
'Hello%20World'.urlDecode; // 'Hello World'

// UTF-8 / UTF-16
'hi'.toUtf8();   // [104, 105]
'😄'.toUtf8();   // [240, 159, 152, 132]
'hi'.toUtf16();  // [104, 105]
'😄'.toUtf16();  // [55357, 56836]
```

### 3.7 其他实用方法

```dart
// MD5 哈希
'abc'.md5; // '900150983cd24fb0d6963f7d28e17f72'

// 编码检测
'abc123 !,.~'.isAscii;   // true
'§3'.isAscii;            // false
'§Êü'.isLatin1;          // true
'ő'.isLatin1;            // false

// 正则匹配
'as'.matches(RegExp(r'^.s$'));  // true
'mst'.matches(RegExp(r'^.s$')); // false
```

---

## 4. Iterable / List 扩展

这是 dartx 最强大的部分，为集合操作提供了堪比 Kotlin 标准库的体验。

### 4.1 切片与截取

```dart
final list = [0, 1, 2, 3, 4, 5];

list.slice(1);      // [1, 2, 3, 4, 5]
list.slice(1, 3);   // [1, 2, 3]
list.slice(0, -2);  // [0, 1, 2, 3]
list.slice(-1);     // [5]

// 取头部/尾部
[1, 2, 3, 4, 5].takeFirst(3); // [1, 2, 3]
[1, 2, 3, 4, 5].takeLast(2);  // [4, 5]
```

### 4.2 排序（多级排序）

```dart
class Dog {
  final String name;
  final int age;
  Dog({required this.name, required this.age});
  @override
  String toString() => '$name($age)';
}

final dogs = [
  Dog(name: 'Tom', age: 3),
  Dog(name: 'Charlie', age: 7),
  Dog(name: 'Bark', age: 1),
  Dog(name: 'Cookie', age: 4),
  Dog(name: 'Charlie', age: 2),
];

// 一级排序
dogs.sortedBy((d) => d.name);
// Bark(1), Charlie(7), Charlie(2), Cookie(4), Tom(3)

// 多级排序：先按 name 升序，再按 age 降序
dogs
    .sortedBy((d) => d.name)
    .thenByDescending((d) => d.age);
// Bark(1), Cookie(4), Charlie(7), Charlie(2), Tom(3)

// 降序
dogs.sortedByDescending((d) => d.name);
// Tom(3), Cookie(4), Charlie(7), Charlie(2), Bark(1)

// 完全降序
dogs.sortedDescending();
```

### 4.3 去重

```dart
[1, 2, 2, 3, 3, 3].distinct(); // [1, 2, 3]

// 按条件去重
['this', 'is', 'a', 'test']
    .distinctBy((it) => it.length);
// ['this', 'is', 'a']（长度 4、2、1 各保留一个）
```

### 4.4 分组

```dart
final list = ['a', 'ab', 'abc', 'd', 'ef'];

// 按条件分组
list.groupBy((it) => it.length);
// {1: ['a', 'd'], 2: ['ab', 'ef'], 3: ['abc']}

// 关联（associate）
final names = ['Alice', 'Bob', 'Charlie'];
names.associateBy((it) => it[0]);
// {'A': 'Alice', 'B': 'Bob', 'C': 'Charlie'}

names.associateWith((it) => it.length);
// {'Alice': 5, 'Bob': 3, 'Charlie': 7}
```

### 4.5 聚合运算

```dart
// 求和 / 平均 / 计数
[1, 2, 3, 4, 5].sum();       // 15（仅 num 类型）
[1, 2, 3, 4, 5].average();   // 3.0

// 按字段求和
dogs.sumBy((d) => d.age);     // 17

// 按字段求平均
dogs.averageBy((d) => d.age); // 3.4

// 最大值 / 最小值（需 Comparable）
dogs.maxBy((d) => d.age);     // Dog(Charlie, 7)
dogs.minBy((d) => d.age);     // Dog(Bark, 1)

// 中位数
[1, 2, 3, 4, 5].median();    // 3.0
```

### 4.6 集合运算

```dart
final a = [1, 2, 3, 4, 5];
final b = [3, 4, 5, 6, 7];

a.intersect(b); // [3, 4, 5]（交集）
a.union(b);     // [1, 2, 3, 4, 5, 6, 7]（并集）
a.minus(b);     // [1, 2]（差集）

// contains 增强
a.containsAll([1, 3, 5]);  // true
a.containsAll([1, 6]);     // false
a.containsAny([6, 7]);     // false
a.containsAny([5, 6]);     // true
```

### 4.7 分区与分块

```dart
// partition: 按条件分为两区
[1, 2, 3, 4, 5].partition((it) => it.isEven);
// ([2, 4], [1, 3, 5])

// chunked: 固定大小分块
[1, 2, 3, 4, 5].chunked(2);
// [[1, 2], [3, 4], [5]]

// chunkWhile: 按条件持续性分组
[1, 2, 4, 9, 10, 11, 12, 15, 16, 19, 20, 21]
    .chunkWhile((a, b) => a + 1 == b);
// [[1, 2], [4], [9, 10, 11, 12], [15, 16], [19, 20, 21]]

// splitWhen: chunkWhile 的反向——条件不满足时切分
[1, 2, 4, 9, 10, 11, 12, 15, 16, 19, 20, 21]
    .splitWhen((a, b) => a + 1 != b);
// 同上：[[1, 2], [4], [9, 10, 11, 12], [15, 16], [19, 20, 21]]
```

### 4.8 展平与映射

```dart
// 展平嵌套集合
[[1, 2, 3], [4, 5, 6]].flatten(); // [1, 2, 3, 4, 5, 6]

// flatMap
[
  [1, 2],
  [3, 4]
].flatMap((it) => it.map((e) => e * 2));
// [2, 4, 6, 8]

// 带索引的映射
['a', 'b', 'c'].mapIndexed((i, e) => '$i:$e');
// ['0:a', '1:b', '2:c']

// 非空映射
['a', null, 'b', null].mapNotNull((e) => e?.toUpperCase());
// ['A', 'B']

// forEachIndexed
['a', 'b', 'c'].forEachIndexed((i, e) {
  print('$i: $e');
});
// 0: a
// 1: b
// 2: c
```

### 4.9 过滤

```dart
// filter 别名（等价于 where，但命名更直观）
[1, 2, 3, 4, 5].filter((it) => it.isOdd); // [1, 3, 5]
[1, 2, 3, 4, 5].filterNot((it) => it.isOdd); // [2, 4]

// 去 null
['a', null, 'b', null].filterNotNull(); // ['a', 'b']

// 带索引过滤
['a', 'b', 'c'].filterIndexed((i, e) => i.isEven); // ['a', 'c']
```

### 4.10 元素安全访问

```dart
final list = [1, 2, 3];

list.firstOrNull();      // 1（等价于 isEmpty ? null : this[0]）
list.firstOrDefault(0);  // 1（等价于 isEmpty ? defaultValue : this[0]）
list.lastOrNull();       // 3
list.lastOrElse(-1);     // 3（空列表返回 -1）
list.elementAtOrNull(5); // null（越界不抛异常）
list.elementAtOrDefault(5, -1); // -1

[].firstOrNull();      // null
[].firstOrDefault(0);  // 0

// 安全的条件查询
list.firstOrNullWhere((e) => e > 5); // null
list.lastOrNullWhere((e) => e > 2);  // 3

// 取前几个满足条件的元素
[1, 2, 3, 4, 5].firstWhile((e) => e < 4); // [1, 2, 3]
[1, 2, 3, 4, 5].lastWhile((e) => e > 3);  // [4, 5]

// 索引
['a', 'b', 'c'].indices; // [0, 1, 2]
['a', 'b', 'c'].lastIndex; // 2
```

### 4.11 集合变换

```dart
// 追加 / 前置
[1, 2].plus([3, 4]);     // [1, 2, 3, 4]
[1, 2].minus([2]);       // [1]
[1, 2].append([3, 4]);   // [1, 2, 3, 4]
[1, 2].prepend([-1, 0]); // [-1, 0, 1, 2]

// 单元素操作
[1, 2].appendElement(3);   // [1, 2, 3]
[1, 2].prependElement(0);  // [0, 1, 2]

// 排除
[1, 2, 3, 4].except([2, 3]); // [1, 4]
[1, 2, 3, 4].exceptElement(3); // [1, 2, 4]
```

### 4.12 布尔判断

```dart
[1, 2, 3].all((e) => e > 0);   // true
[1, 2, 3].any((e) => e > 5);   // false
[1, 2, 3].none((e) => e > 5);  // true
[].none((e) => true);           // true

[1, 2, 3].count((e) => e > 1); // 2
```

### 4.13 List 特有操作

```dart
final list = [1, 2, 3, 4, 5];

// 交换元素
list.swap(0, 4);
list; // [5, 2, 3, 4, 1]

// 二分查找（要求已排序）
final sorted = [1, 3, 5, 7, 9];
sorted.binarySearch(5);   // 2（索引）
sorted.binarySearch(4);   // -3（插入点：-index - 1）
sorted.lowerBound(5);     // 2（第一个 >= 5 的索引）

// 排序变体
[3, 1, 4, 1, 5].sorted();   // [1, 1, 3, 4, 5]
[3, 1, 4, 1, 5].sortedDescending(); // [5, 4, 3, 1, 1]

// 丟弃
list.drop(2);        // [3, 4, 5]
list.dropLast(2);    // [1, 2, 3]
list.dropWhile((e) => e < 3); // [3, 4, 5]
list.dropLastWhile((e) => e > 3); // [1, 2, 3]
```

### 4.14 Iterable 新增类型

```dart
// SortedList: 自动保持有序的列表
final sortedList = SortedList<String>();
sortedList.addAll(['c', 'a', 'b']);
print(sortedList); // [a, b, c]

// 也可以传入自定义 Comparator
final customSorted = SortedList<String>(
  comparator: (a, b) => b.compareTo(a),
);
customSorted.addAll(['c', 'a', 'b']);
print(customSorted); // [c, b, a]

// Iterable 缓存（懒加载但只计算一次）
final cached = [1, 2, 3].cached();
// 后续多次遍历不会重复计算
```

---

## 5. Map 扩展

### 5.1 过滤

```dart
final map = {'a': 1, 'b': 2, 'c': 3, 'd': 4};

// 全过滤
map.filter((k, v) => v.isEven);          // {'b': 2, 'd': 4}
map.filterNot((k, v) => v.isEven);       // {'a': 1, 'c': 3}

// 按 key 过滤
map.filterKeys((k) => k != 'a');         // {'b': 2, 'c': 3, 'd': 4}

// 按 value 过滤
map.filterValues((v) => v > 2);          // {'c': 3, 'd': 4}
```

### 5.2 变换

```dart
final map = {'a': 1, 'b': 2};

// key/value 映射
map.mapKeys((k, v) => k.toUpperCase());  // {'A': 1, 'B': 2}
map.mapValues((k, v) => v * 2);          // {'a': 2, 'b': 4}

// 转为列表
map.toList();  // [MapEntry('a', 1), MapEntry('b', 2)]
```

### 5.3 布尔判断

```dart
final map = {'a': 1, 'b': 2};

map.all((k, v) => v > 0);   // true
map.any((k, v) => v > 5);   // false
map.none((k, v) => v > 5);  // true
map.count((k, v) => v > 1); // 1
```

### 5.4 安全取值

```dart
final map = {'a': 1, 'b': 2};

map.getOrElse('c', () => -1); // -1（key 不存在）
map.getOrElse('a', () => -1); // 1（key 存在）

Map<String, int>? nullableMap;
nullableMap.orEmpty(); // {}（非空安全兜底）
```

### 5.5 Map 聚合

```dart
final map = {'a': 1, 'b': 2, 'c': 3};

map.maxBy((k, v) => v); // MapEntry('c', 3)
map.minBy((k, v) => v); // MapEntry('a', 1)
```

---

## 6. num / int / double 扩展

### 6.1 数值约束

```dart
// coerceIn: 限制在范围内
123.coerceIn(0, 1000);    // 123
(-123).coerceIn(0, 1000); // 0
2000.coerceIn(0, 1000);   // 1000

// coerceAtLeast / coerceAtMost
5.coerceAtLeast(10);     // 10
15.coerceAtMost(10);     // 10
```

### 6.2 类型转换

```dart
97.toChar(); // 'a'
65.toChar(); // 'A'

1.ordinal();   // '1st'
2.ordinal();   // '2nd'
3.ordinal();   // '3rd'
4.ordinal();   // '4th'
11.ordinal();  // '11th'
21.ordinal();  // '21st'
108.ordinal(); // '108th'
```

### 6.3 字节转换

```dart
// 将数值转为字节数组
255.toBytes();        // [0, 0, 0, 255]（默认 4 字节大端序）
255.toBytes(2);       // [0, 255]（2 字节）
255.toBytes(1);       // [255]（1 字节，大端序）

// double 版
3.14.toBytes();       // [64, 9, 30, 184, 81, 235, 133, 31]（8 字节 IEEE 754）
```

### 6.4 数值比较

```dart
// num 范围判断
5.between(1, 10);  // true（闭区间）
5.between(5, 5);   // true
5.between(6, 10);  // false
```

### 6.5 时间转换（详见第 10 节）

```dart
5.seconds;  // Duration(seconds: 5)
2.minutes;  // Duration(minutes: 2)
1.5.hours;  // Duration(hours: 1, minutes: 30)
```

---

## 7. Comparator 扩展

### 7.1 组合与反转

```dart
// 反转比较器
final desc = compareNatural.reversed();

// 组合多个比较器
final complex = compareNatural
    .compose(compareAsciiUpperCase)
    .compose(compareAsciiLowerCase);
```

---

## 8. Range 与 Progression

dartx 提供了类似 Kotlin 的区间语法。

### 8.1 IntRange / IntProgression

```dart
// 升序区间（step 默认 1）
for (final i in 1.rangeTo(5)) {
  print(i); // 1, 2, 3, 4, 5
}

// 升序，自定义步长
for (final i in 0.rangeTo(10).step(3)) {
  print(i); // 0, 3, 6, 9
}

// 降序区间
for (final i in 10.rangeTo(2).step(2)) {
  print(i); // 10, 8, 6, 4, 2
}

// 包含关系
final range = 1.rangeTo(5);
range.contains(3);      // true
range.contains(0);      // false
```

### 8.2 DoubleRange

```dart
// double 区间
for (final i in 0.0.rangeTo(1.0).step(0.25)) {
  print(i); // 0.0, 0.25, 0.5, 0.75, 1.0
}
```

### 8.3 ComparableRange

```dart
// 字符串区间（按字典序）
final strRange = 'a'.rangeTo('e');
strRange.contains('c');  // true
strRange.contains('z');  // false

// DateTime 区间
final now = DateTime.now();
final later = now.add(Duration(days: 7));
final dateRange = now.rangeTo(later);
dateRange.contains(DateTime.now()); // true
```

---

## 9. 函数式编程扩展

dartx 为函数提供了偏函数应用（partial application）和柯里化（currying）支持。

### 9.1 偏函数应用（Partial Application）

```dart
// 1 个参数
void greet(String firstName, String lastName) {
  print('Hi $firstName $lastName!');
}

final greetStark = greet.partial('Stark');
greetStark('Sansa'); // Hi Sansa Stark!
greetStark('Tony');  // Hi Tony Stark!

// 2 个参数
int add(int a, int b) => a + b;
final add5 = add.partial(5);
add5(3); // 8
add5(7); // 12
```

### 9.2 柯里化与反柯里化

```dart
int add(int a, int b) => a + b;

// 柯里化：将两个参数的函数转为单个参数链式调用
final curriedAdd = add.curry();
final add5 = curriedAdd(5);
add5(3); // 8

// 反柯里化
final uncurriedAdd = curriedAdd.uncurry();
uncurriedAdd(5, 3); // 8

// 翻转参数
String concat(String a, String b) => '$a $b';
final flipped = concat.flip();
flipped('world', 'hello'); // 'hello world'
```

### 9.3 多参数支持

dartx 支持 1~4 个参数的函数偏函数与柯里化：

```dart
// Function3
void logWithLevel(String level, String tag, String message) {
  print('[$level][$tag] $message');
}

final logInfo = logWithLevel.partial('INFO');
final logInfoNetwork = logInfo.partial('Network');
logInfoNetwork('Request sent'); // [INFO][Network] Request sent
```

---

## 10. 时间工具（time.dart 导出）

dartx 重新导出了 [time.dart](https://github.com/jogboms/time.dart) 包，为数字和 Duration 提供了直观的时间语义。

### 10.1 Duration 构造

```dart
// 从数字创建 Duration（比原生语法更直观）
5.seconds;      // Duration(seconds: 5)
10.minutes;     // Duration(minutes: 10)
3.hours;        // Duration(hours: 3)
2.days;         // Duration(days: 2)
1.weeks;        // Duration(days: 7)
7.milliseconds; // Duration(milliseconds: 7)
100.microseconds; // Duration(microseconds: 100)

// 支持小数
2.5.minutes;    // Duration(minutes: 2, seconds: 30)
0.5.hours;      // Duration(minutes: 30)
```

### 10.2 Duration 单位转换

```dart
final duration = 1.days;

duration.inSeconds;    // 86400
duration.inMinutes;    // 1440
duration.inHours;      // 24
duration.inDays;       // 1
duration.inWeeks;      // 1（time.dart 特有）
duration.inMonths;     // 0（time.dart 特有，约 30 天）
duration.inYears;      // 0（time.dart 特有，约 365 天）
```

### 10.3 DateTime 操作

```dart
final now = DateTime.now();

// 加减时间
final nextWeek = now + 1.weeks;
final lastMonth = now - 30.days;
final tomorrow = now + 1.days;

// Duration 聚合
final total = [5.seconds, 100.milliseconds, 2.minutes].sum();
// total = Duration(seconds: 127, milliseconds: 100)
```

### 10.4 常见用法

```dart
// 超时控制
Future.delayed(3.seconds, () => print('Done'));

// 定时器
Timer.periodic(1.minutes, (timer) {
  refreshToken();
});

// 缓存过期
class CacheEntry<T> {
  final T data;
  final DateTime createdAt = DateTime.now();

  bool get isExpired =>
      DateTime.now() - createdAt > 5.minutes;
}
```

---

## 11. IO 扩展（dartx_io）

需要额外导入：

```dart
import 'package:dartx/dartx_io.dart';
```

### 11.1 File 扩展

```dart
final file = File('some/path/testFile.dart');

// 文件名操作（无需手动 split）
file.name;                 // 'testFile.dart'
file.nameWithoutExtension; // 'testFile'

// 追加文本（无需先 read 再 write）
await File('log.json').appendText('{"event": "start"}\n');

// 路径判断
final dir = Directory('some/path');
File('some/path/file.dart').isWithin(dir);         // true
File('other/file.dart').isWithin(dir);             // false
```

### 11.2 Directory 扩展

```dart
final androidDir = Directory('flutter-app/android');

// 快速获取子文件/子目录
File manifestFile = androidDir.file(
  'app/src/main/AndroidManifest.xml',
);
Directory mainSrc = androidDir.directory(
  'app/src/main',
);

// 包含判断
final someFile = File('someFile.txt');
final someDir = Directory('some/dir');
final parentDir = Directory('parent/dir');

// 异步
await parentDir.contains(someFile);
await parentDir.contains(someDir);
await parentDir.contains(someFile, recursive: true);

// 同步版
parentDir.containsSync(someFile);
parentDir.containsSync(someDir, recursive: true);
```

---

## 12. 实际应用场景

### 12.1 数据层：列表转换与分组

```dart
// 原始数据
final rawUsers = [
  {'name': 'Alice', 'age': 30, 'role': 'admin'},
  {'name': 'Bob', 'age': 25, 'role': 'user'},
  {'name': 'Charlie', 'age': 35, 'role': 'admin'},
  {'name': 'Diana', 'age': 28, 'role': 'user'},
];

// 使用 dartx 链式处理
final result = rawUsers
    .map((m) => User.fromJson(m))
    .sortedBy((u) => u.name)
    .groupBy((u) => u.role);

// {admin: [Alice(30), Charlie(35)], user: [Bob(25), Diana(28)]}
```

### 12.2 UI 层：表单验证

```dart
class FormValidator {
  static String? validateName(String? value) {
    if (value.isNullOrBlank) return '名称不能为空';
    if (value!.length < 2) return '名称至少 2 个字符';
    return null;
  }

  static String? validateAge(String? value) {
    if (value.isNullOrBlank) return '年龄不能为空';
    if (!value!.isInt) return '请输入有效数字';
    final age = value.toInt();
    if (age!.coerceIn(0, 150) != age) return '年龄超出范围';
    return null;
  }

  static String? validateEmail(String? value) {
    if (value.isNullOrBlank) return '邮箱不能为空';
    if (!value!.matches(RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$'))) {
      return '邮箱格式不正确';
    }
    return null;
  }
}
```

### 12.3 业务逻辑：排行榜

```dart
class Leaderboard {
  final List<PlayerScore> _scores = [];

  void addScore(PlayerScore score) => _scores.add(score);

  List<PlayerScore> getTopPlayers(int n) => _scores
      .sortedByDescending((s) => s.score)
      .thenBy((s) => s.playerName)
      .takeFirst(n);

  Map<String, List<PlayerScore>> groupByRank() => _scores
      .sortedByDescending((s) => s.score)
      .groupBy((s) {
        if (s.score >= 1000) return '钻石';
        if (s.score >= 500) return '黄金';
        if (s.score >= 100) return '白银';
        return '青铜';
      });
}
```

### 12.4 日期时间处理

```dart
// 计算剩余时间
Duration timeUntilDeadline(DateTime deadline) {
  final remaining = deadline.difference(DateTime.now());
  if (remaining.isNegative) return Duration.zero;
  return remaining;
}

// 使用 time.dart 语法
String formatRemaining(Duration duration) {
  if (duration > 1.days) {
    return '剩余 ${duration.inDays} 天';
  } else if (duration > 1.hours) {
    return '剩余 ${duration.inHours} 小时';
  } else {
    return '剩余 ${duration.inMinutes} 分钟';
  }
}
```

### 12.5 数据去重与聚合

```dart
// 日志分析：统计每个用户的最近一次操作
List<LogEntry> getLatestPerUser(List<LogEntry> logs) => logs
    .sortedByDescending((log) => log.timestamp)
    .distinctBy((log) => log.userId);

// 订单统计
class OrderStatistics {
  static Map<String, double> categoryRevenue(List<Order> orders) => orders
      .groupBy((o) => o.category)
      .mapValues((_, orders) => orders.sumBy((o) => o.amount));

  static double averageOrderValue(List<Order> orders) =>
      orders.averageBy((o) => o.amount);

  static List<Order> topCategories(List<Order> orders, int n) => orders
      .groupBy((o) => o.category)
      .entries
      .map((e) => Order(
            category: e.key,
            amount: e.value.sumBy((o) => o.amount),
          ))
      .sortedByDescending((o) => o.amount)
      .takeFirst(n);
}
```

### 12.6 文件操作

```dart
// 递归收集 Dart 文件
Future<List<File>> collectDartFiles(Directory dir) async {
  final entities = await dir.list(recursive: true).toList();
  return entities
      .whereType<File>()
      .filter((f) => f.name.endsWith('.dart'))
      .toList();
}

// 检查文件是否在项目内
bool isInProject(File file) {
  final projectDir = Directory('lib');
  return file.isWithin(projectDir);
}
```

### 12.7 状态管理中的使用

```dart
// 在 Riverpod/Bloc 中使用
class UserListNotifier extends StateNotifier<List<User>> {
  UserListNotifier() : super([]);

  List<User> get admins => state
      .filter((u) => u.role == 'admin')
      .sortedBy((u) => u.name);

  List<String> get allTags => state
      .flatMap((u) => u.tags)
      .distinct()
      .sorted();

  Map<String, List<User>> get groupedByDepartment => state
      .groupBy((u) => u.department);
}
```

### 12.8 Widget 中的链式处理

```dart
class UserListView extends StatelessWidget {
  final List<User> users;
  final String? searchQuery;

  @override
  Widget build(BuildContext context) {
    final filtered = users
        .filter((u) => u.isActive)
        .sortedBy((u) => u.name)
        .let((list) => searchQuery.isNotNullOrBlank
            ? list.filter((u) =>
                u.name.contains(searchQuery!))
            : list);

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (_, i) => UserTile(filtered[i]),
    );
  }
}
```

---

## 13. 注意事项与最佳实践

### 13.1 性能考量

- **dartx 扩展是静态扩展**，没有运行时开销，不会被 tree-shaking 移除，但也不影响性能。
- `.sortedBy()` / `.thenBy()` 会创建新的排序列表，原列表不变（不可变风格）。
- `.distinct()` 内部使用 `Set` 去重，时间复杂度 O(n)。
- `.groupBy()` 返回 `Map`，时间复杂度 O(n)。
- `.cached()` 适用于需要多次遍历的懒加载 Iterable。

### 13.2 命名冲突

dartx 的某些方法名可能与原生 Dart API 或其他扩展库冲突：

| 方法 | 原生同名 | 说明 |
|------|----------|------|
| `.sorted()` | 无（List 有 `sort()`） | 返回新列表，不修改原列表 |
| `.distinct()` | 无（有 `toSet().toList()`） | 更直观 |
| `.containsAll()` | 无（`Set` 有 `containsAll`） | 扩展到 `Iterable` |
| `.elementAtOrNull()` | Flutter SDK 中可能存在 | 注意导入顺序 |

**解决方案：** 使用 `hide` 或 `show` 精确控制导入。

```dart
// 如果发生冲突，隐藏特定扩展
import 'package:dartx/dartx.dart' hide StringCapitalizeExtension;
```

### 13.3 与 Kotlin 的差异

- `let` / `run` / `also` / `apply`：dartx **未实现**这些 Kotlin 作用域函数，需要自行封装或使用 Dart 的 cascade 操作符（`..`）。
- `Pair` 类：dartx 提供了 `Pair<A, B>` 类，但 Dart 3.0+ 原生支持 Record 类型（`(A, B)`），在 Dart 3 项目中优先使用 Record。

### 13.4 版本兼容性

- dartx 1.2.0 支持 Dart 2.x 和 3.x。
- 时间相关的扩展（`.seconds`、`.minutes` 等）来自 `time.dart` 包的重新导出。
- IO 扩展（`dartx_io`）仅适用于 Dart 原生平台（非 Web）。

### 13.5 推荐用法

```dart
// ✅ 推荐：链式处理
users
    .filter((u) => u.isActive)
    .sortedBy((u) => u.name)
    .takeFirst(10);

// ❌ 不推荐：过度链式导致难以调试
users
    .filter((u) => u.isActive)
    .sortedByDescending((u) => u.lastLogin)
    .map((u) => u.name)
    .distinct()
    .mapIndexed((i, n) => '$i. $n')
    .joinToString('\n');
// 建议：超过 3-4 步时拆分为有意义的中间变量
```

---

> **参考链接**
>
> - [dartx on pub.dev](https://pub.dev/packages/dartx)
> - [dartx API 文档](https://pub.dev/documentation/dartx/latest/)
> - [dartx GitHub](https://github.com/leisim/dartx)
> - [time.dart (重新导出)](https://github.com/jogboms/time.dart)
> - [Dart extension methods 官方文档](https://dart.dev/language/extension-methods)
