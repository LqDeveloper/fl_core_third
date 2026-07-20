# quiver: ^3.2.2 使用文档

> **quiver** 是 Google 官方出品的一套 Dart 实用工具库集合，旨在让 Dart 开发更便捷、更高效。
>
> pub.dev 评分 140/160，662 likes，228 万+ 下载量，Google 官方维护，Apache-2.0 协议。
>
> 仓库: [google/quiver-dart](https://github.com/google/quiver-dart)

---

## 目录

1. [概述](#1-概述)
2. [安装与导入](#2-安装与导入)
3. [quiver.collection — 集合库](#3-quivercollection--集合库)
4. [quiver.iterables — 可迭代对象工具](#4-quiveriterables--可迭代对象工具)
5. [quiver.async — 异步工具](#5-quiverasync--异步工具)
6. [quiver.cache — 缓存抽象](#6-quivercache--缓存抽象)
7. [quiver.check — 前置条件检查](#7-quivercheck--前置条件检查)
8. [quiver.core — 核心工具](#8-quivercore--核心工具)
9. [quiver.pattern — 模式匹配](#9-quiverpattern--模式匹配)
10. [quiver.strings — 字符串工具](#10-quiverstrings--字符串工具)
11. [quiver.time — 时间工具](#11-quivertime--时间工具)
12. [测试库](#12-测试库)
13. [实际应用场景](#13-实际应用场景)
14. [注意事项与最佳实践](#14-注意事项与最佳实践)

---

## 1. 概述

**quiver** 是一个工具箱式（utility belt）的库，不解决"大问题"，而是解决日常开发中反复出现的"小麻烦"。与 `dartx` 不同，quiver 不是通过 extension methods 扩展原生类型，而是通过**独立的类和顶层函数**来提供功能。

**核心设计理念：**

- **按需导入**：每个子库独立，只导入你需要的部分
- **偏底层工具**：不绑定任何框架，纯 Dart 可用
- **测试友好**：自带测试工具（FakeAsync、FakeStopwatch、areEqualityGroups）
- **Google 品质**：经过大规模生产环境验证

**quiver 与 dartx 的定位差异：**

| 特性 | dartx | quiver |
|------|-------|--------|
| 方式 | extension methods | 独立类 + 顶层函数 |
| 类型 | 增强原生类型 | 提供新数据结构和工具 |
| 集合 | Iterable 扩展方法 | Multimap、BiMap、LruMap、TreeSet |
| 字符串 | `.capitalize()` 等 | `isBlank/loop/center` 等顶层函数 |
| 时间 | 数字转 Duration | Clock 抽象 + 时间常量 |

---

## 2. 安装与导入

### pubspec.yaml

```yaml
dependencies:
  quiver: ^3.2.2
```

### 导入方式

quiver 由多个独立子库组成，按需导入：

```dart
// 集合（Multimap、BiMap、LruMap、TreeSet 等）
import 'package:quiver/collection.dart';

// 可迭代对象工具（concat、range、zip、partition 等）
import 'package:quiver/iterables.dart';

// 异步工具（CountdownTimer、Metronome、StreamBuffer 等）
import 'package:quiver/async.dart';

// 缓存抽象
import 'package:quiver/cache.dart';

// 前置条件检查
import 'package:quiver/check.dart';

// 核心工具（hash2、hashObjects 等）
import 'package:quiver/core.dart';

// 模式匹配（Glob、escapeRegex 等）
import 'package:quiver/pattern.dart';

// 字符串工具（isBlank、loop、center 等）
import 'package:quiver/strings.dart';

// 时间工具（Clock、时间常量）
import 'package:quiver/time.dart';

// 测试工具
import 'package:quiver/testing/async.dart';   // FakeAsync
import 'package:quiver/testing/time.dart';    // FakeStopwatch
import 'package:quiver/testing/equality.dart'; // areEqualityGroups
```

---

## 3. quiver.collection — 集合库

最常用、最强大的子库，提供了 Dart 标准库中缺失的集合类型。

### 3.1 Multimap — 多值映射

标准 `Map` 每个 key 只能对应一个 value，`Multimap` 允许一个 key 对应多个 value。

```dart
import 'package:quiver/collection.dart';

void main() {
  // ListMultimap: 每个 key 对应一个 List
  final listMultimap = ListMultimap<String, String>();
  listMultimap.add('fruits', 'apple');
  listMultimap.add('fruits', 'banana');
  listMultimap.add('fruits', 'apple'); // 允许重复
  listMultimap.add('vegetables', 'carrot');

  print(listMultimap); // {fruits: [apple, banana, apple], vegetables: [carrot]}
  print(listMultimap['fruits']); // [apple, banana, apple]

  // SetMultimap: 每个 key 对应一个 Set（自动去重）
  final setMultimap = SetMultimap<String, String>();
  setMultimap.add('fruits', 'apple');
  setMultimap.add('fruits', 'banana');
  setMultimap.add('fruits', 'apple'); // 去重

  print(setMultimap); // {fruits: {apple, banana}}

  // 常用操作
  listMultimap.containsKey('fruits');      // true
  listMultimap.containsValue('carrot');    // true
  listMultimap.containsEntry('fruits', 'apple'); // true
  listMultimap.remove('fruits', 'apple');  // 移除一个 apple
  listMultimap.removeAll('fruits');        // 移除整个 key
  listMultimap.keys;    // 所有 key
  listMultimap.values;  // 所有 value（平展）
  listMultimap.entries; // MapEntry 集合
}
```

### 3.2 BiMap — 双向映射

key 和 value 之间是一对一关系，可以通过 value 反向查找 key。

```dart
import 'package:quiver/collection.dart';

void main() {
  // HashBiMap: 基于哈希表的双向映射
  final biMap = HashBiMap<String, String>();
  biMap['cn'] = 'China';
  biMap['us'] = 'United States';
  biMap['jp'] = 'Japan';

  // 正向查找
  print(biMap['cn']); // China

  // 反向查找（通过 inverse 属性）
  final inverse = biMap.inverse;
  print(inverse['China']); // cn

  // 插入重复 value 会抛异常（一对一的约束）
  // biMap['uk'] = 'China'; // 抛出 ArgumentError
}
```

### 3.3 LruMap — LRU 淘汰缓存 Map

当元素数量超过阈值时，自动淘汰"最久未使用"的元素。

```dart
import 'package:quiver/collection.dart';

void main() {
  // 最多保留 3 个元素
  final cache = LruMap<String, String>(maximumSize: 3);

  cache['a'] = '1';
  cache['b'] = '2';
  cache['c'] = '3';
  print(cache); // {a: 1, b: 2, c: 3}

  // 访问一次 'a'（使其成为最近使用）
  print(cache['a']); // 1

  // 添加新元素，淘汰最久未使用的 'b'
  cache['d'] = '4';
  print(cache); // {a: 1, c: 3, d: 4}（b 被淘汰）

  // 也支持 LinkedLruHashMap（可预测迭代顺序）
  final linkedCache = LinkedLruHashMap<String, String>(maximumSize: 100);
}
```

### 3.4 TreeSet — 有序集合

基于平衡二叉树的有序 `Set`，支持双向迭代和邻近搜索。

```dart
import 'package:quiver/collection.dart';

void main() {
  // 默认按自然序（Comparable）
  final treeSet = TreeSet<String>();
  treeSet.addAll(['banana', 'apple', 'cherry', 'date']);
  print(treeSet); // {apple, banana, cherry, date}（自动排序）

  // 自定义比较器
  final descSet = TreeSet<String>(
    comparator: (a, b) => b.compareTo(a),
  );
  descSet.addAll(['banana', 'apple', 'cherry']);
  print(descSet); // {cherry, banana, apple}（降序）

  // 双向迭代
  final iterator = treeSet.fromIterator('cherry');
  iterator.moveNext();   // cherry
  iterator.movePrevious(); // banana

  // 反向迭代
  final reverseIter = treeSet.reverseIterator();
  reverseIter.moveNext(); // date

  // 邻近搜索
  final result = treeSet.searchNearest('c'); // TreeSearch
  // 返回最接近 'c' 的元素（cherry 或 date 等）
}
```

### 3.5 Delegating* 系列 — 装饰器模式基类

用于快速创建自定义集合类型的基类。

```dart
import 'package:quiver/collection.dart';

// 创建只读的 List 包装
class ReadOnlyList<E> extends DelegatingList<E> {
  ReadOnlyList(List<E> delegate) : super(delegate);

  @override
  void operator []=(int index, E value) {
    throw UnsupportedError('Read-only list');
  }

  @override
  void add(E value) => throw UnsupportedError('Read-only list');

  // ... 其他修改方法同理
}

// DelegatingIterable / DelegatingSet / DelegatingMap / DelegatingQueue 类似
```

### 3.6 集合相等性判断

```dart
import 'package:quiver/collection.dart';

void main() {
  // 深比较两个 List 是否相等（元素依次 equals）
  listsEqual([1, 2, 3], [1, 2, 3]); // true
  listsEqual([1, 2, 3], [1, 2]);    // false

  // 深比较两个 Map
  mapsEqual({'a': 1}, {'a': 1}); // true

  // 深比较两个 Set
  setsEqual({1, 2, 3}, {3, 2, 1}); // true（无序）

  // indexOf: 按条件查找索引
  indexOf(['a', 'b', 'c', 'd'], (s) => s == 'c'); // 2
  indexOf(['a', 'b', 'c'], (s) => s == 'z');       // -1
}
```

---

## 4. quiver.iterables — 可迭代对象工具

提供类似 Python `itertools` 的惰性迭代器工具。

### 4.1 concat — 拼接多个 Iterable

```dart
import 'package:quiver/iterables.dart';

void main() {
  final result = concat([
    [1, 2, 3],
    [4, 5],
    [6, 7, 8],
  ]);
  print(result.toList()); // [1, 2, 3, 4, 5, 6, 7, 8]
}
```

### 4.2 range — 数值范围

```dart
import 'package:quiver/iterables.dart';

void main() {
  // 单参数：stop
  range(5).toList();        // [0, 1, 2, 3, 4]

  // 双参数：start, stop
  range(2, 5).toList();     // [2, 3, 4]

  // 三参数：start, stop, step
  range(0, 10, 2).toList(); // [0, 2, 4, 6, 8]
  range(5, 0, -1).toList(); // [5, 4, 3, 2, 1]

  // 支持 double
  range(0.0, 1.0, 0.25).toList(); // [0.0, 0.25, 0.5, 0.75]
}
```

### 4.3 count — 无限计数器

```dart
import 'package:quiver/iterables.dart';

void main() {
  // 从 0 开始无限递增
  count().take(5).toList();         // [0, 1, 2, 3, 4]

  // 指定起始和步长
  count(10, 2).take(5).toList();    // [10, 12, 14, 16, 18]
  count(10, -1).take(5).toList();   // [10, 9, 8, 7, 6]
}
```

### 4.4 cycle — 无限循环

```dart
import 'package:quiver/iterables.dart';

void main() {
  final cycling = cycle(['a', 'b', 'c']);
  cycling.take(7).toList(); // [a, b, c, a, b, c, a]

  // 空列表的 cycle 也为空
  cycle([]).toList(); // []
}
```

### 4.5 enumerate — 带索引迭代

```dart
import 'package:quiver/iterables.dart';

void main() {
  final fruits = ['apple', 'banana', 'cherry'];

  for (final item in enumerate(fruits)) {
    print('${item.index}: ${item.value}');
  }
  // 0: apple
  // 1: banana
  // 2: cherry
}
```

### 4.6 zip — 多列表压缩

```dart
import 'package:quiver/iterables.dart';

void main() {
  final names = ['Alice', 'Bob', 'Charlie'];
  final ages = [30, 25, 35];
  final cities = ['Beijing', 'Shanghai', 'Shenzhen'];

  // 将多个列表对应位置压缩为组
  for (final group in zip([names, ages, cities])) {
    print('${group[0]} is ${group[1]} from ${group[2]}');
  }
  // Alice is 30 from Beijing
  // Bob is 25 from Shanghai
  // Charlie is 35 from Shenzhen

  // 以最短的为准
  zip([['a', 'b', 'c'], [1, 2]]).toList(); // [[a, 1], [b, 2]]
}
```

### 4.7 partition — 固定大小分块

```dart
import 'package:quiver/iterables.dart';

void main() {
  partition([1, 2, 3, 4, 5, 6, 7], 3).toList();
  // [[1, 2, 3], [4, 5, 6], [7]]

  partition([1, 2, 3, 4], 2).toList();
  // [[1, 2], [3, 4]]
}
```

### 4.8 merge — 合并多个有序列表

```dart
import 'package:quiver/iterables.dart';

void main() {
  final sorted1 = [1, 3, 5, 7];
  final sorted2 = [2, 4, 6, 8];
  final sorted3 = [0, 9];

  // 要求每个子列表已经是有序的
  merge([sorted1, sorted2, sorted3]).toList();
  // [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]

  // 自定义比较器
  merge([['z', 'x'], ['m', 'a']], (a, b) => b.compareTo(a)).toList();
  // [z, x, m, a]（降序）
}
```

### 4.9 min / max / extent — 极值

```dart
import 'package:quiver/iterables.dart';

void main() {
  final numbers = [3, 1, 4, 1, 5, 9, 2, 6];

  min(numbers);     // 1
  max(numbers);     // 9

  // 自定义比较器
  min(['aaa', 'bb', 'c'], (a, b) => a.length.compareTo(b.length)); // 'c'
  max(['aaa', 'bb', 'c'], (a, b) => a.length.compareTo(b.length)); // 'aaa'

  // extent: 同时返回最小值和最大值
  final ext = extent(numbers);
  ext.min; // 1
  ext.max; // 9

  // 空列表
  min(<int>[]); // null
}
```

### 4.10 GeneratingIterable — 惰性生成序列

```dart
import 'package:quiver/iterables.dart';

void main() {
  // 生成链表的所有父节点
  class TreeNode {
    final String name;
    final TreeNode? parent;
    TreeNode(this.name, this.parent);
  }

  final root = TreeNode('root', null);
  final child = TreeNode('child', root);
  final grandchild = TreeNode('grandchild', child);

  // 从 grandchild 开始，沿 parent 链向上遍历
  final ancestors = GeneratingIterable<TreeNode>(
    () => grandchild,
    (node) => node.parent,
  );

  for (final node in ancestors) {
    print(node.name);
  }
  // grandchild
  // child
  // root
}
```

### 4.11 InfiniteIterable — 无限迭代器基类

```dart
import 'package:quiver/iterables.dart';

class FibonacciSequence extends InfiniteIterable<int> {
  @override
  Iterator<int> get iterator => _FibonacciIterator();
}

class _FibonacciIterator implements Iterator<int> {
  int _a = 0, _b = 1;
  int _current = 0;

  @override
  int get current => _current;

  @override
  bool moveNext() {
    _current = _a + _b;
    _a = _b;
    _b = _current;
    return true;
  }
}

// 使用
final fib = FibonacciSequence();
fib.take(10).toList(); // [1, 2, 3, 5, 8, 13, 21, 34, 55, 89]
```

---

## 5. quiver.async — 异步工具

### 5.1 collect — Future 集合转 Stream

```dart
import 'package:quiver/async.dart';

void main() async {
  final futures = [
    Future.delayed(Duration(milliseconds: 300), () => 'A'),
    Future.delayed(Duration(milliseconds: 100), () => 'B'),
    Future.delayed(Duration(milliseconds: 200), () => 'C'),
  ];

  // 按完成顺序输出（非原始顺序）
  await for (final result in collect(futures)) {
    print(result);
  }
  // B（100ms 完成）
  // C（200ms 完成）
  // A（300ms 完成）
}
```

### 5.2 CountdownTimer — 倒计时器

```dart
import 'package:quiver/async.dart';

void main() {
  // 5 秒倒计时，每秒触发一次
  final timer = CountdownTimer(
    Duration(seconds: 5),
    Duration(seconds: 1),
  );

  timer.listen((tick) {
    print('剩余: ${tick.remaining.inSeconds} 秒');
  }, onDone: () {
    print('倒计时结束！');
  });

  // 剩余: 4 秒
  // 剩余: 3 秒
  // 剩余: 2 秒
  // 剩余: 1 秒
  // 剩余: 0 秒
  // 倒计时结束！
}
```

### 5.3 Metronome — 自校正节拍器

比 `Timer.periodic` 更精确的定时器——它会根据实际执行时间自校正，避免漂移。

```dart
import 'package:quiver/async.dart';

void main() {
  // 每秒触发一次，基于某个锚点时间
  final metronome = Metronome(
    interval: Duration(seconds: 1),
    anchor: DateTime(2024, 1, 1, 0, 0, 0), // 可选锚点
  );

  final subscription = metronome.listen((now) {
    print('当前时间: $now');

    // 第 5 次后取消
    if (tickCount >= 5) {
      subscription.cancel();
    }
  });
}
```

### 5.4 StreamBuffer — 流缓冲区

将无序到达的流数据块重新组织为有序读取。

```dart
import 'package:quiver/async.dart';
import 'dart:io';

void main() async {
  // 模拟网络 socket 读取
  final socket = await Socket.connect('example.com', 80);
  socket.write('GET / HTTP/1.1\r\nHost: example.com\r\n\r\n');

  final buffer = StreamBuffer(socket);

  // 按需读取固定长度的数据
  final header = await buffer.read(1024); // 读取 1024 字节
  print(String.fromCharCodes(header));
}
```

### 5.5 StreamRouter — 流路由

根据条件将流事件分发到多个子流。

```dart
import 'package:quiver/async.dart';

void main() {
  final source = StreamController<int>();

  final router = StreamRouter<int>(source.stream);

  // 按条件分路
  final evens = router.route((n) => n.isEven);
  final odds = router.route((n) => n.isOdd);

  evens.listen((n) => print('偶数: $n'));
  odds.listen((n) => print('奇数: $n'));

  // 分发事件
  for (var i = 0; i < 5; i++) {
    source.add(i);
  }
  // 偶数: 0
  // 奇数: 1
  // 偶数: 2
  // 奇数: 3
  // 偶数: 4
}
```

### 5.6 FutureStream — Future 转 Stream

```dart
import 'package:quiver/async.dart';

void main() async {
  // 将 Future<Stream> 展平为 Stream
  Future<Stream<int>> futureStream = Future.value(
    Stream.fromIterable([1, 2, 3]),
  );

  final flattened = FutureStream(futureStream);
  await for (final value in flattened) {
    print(value); // 1, 2, 3
  }
}
```

### 5.7 byteStreamToString — 字节流转字符串

```dart
import 'package:quiver/async.dart';

void main() async {
  final byteStream = Stream.fromIterable([
    [72, 101, 108, 108, 111], // "Hello"
    [32, 87, 111, 114, 108, 100], // " World"
  ]);

  final text = await byteStreamToString(byteStream);
  print(text); // Hello World
}
```

---

## 6. quiver.cache — 缓存抽象

轻量级的异步缓存接口，适合封装远程或本地缓存。

```dart
import 'package:quiver/cache.dart';

void main() async {
  // MapCache: 基于内存 Map 的缓存
  final cache = MapCache<String, String>();

  // 设置缓存
  await cache.set('greeting', 'Hello');

  // 读取缓存
  final value = await cache.get('greeting');
  print(value); // Hello

  // 未命中时自动加载
  final result = await cache.get('user_123', ifAbsent: (key) async {
    // 模拟从数据库加载
    return await fetchUserFromDatabase(key);
  });

  // 失效
  await cache.invalidate('greeting');

  // LruCache: 基于 LRU 策略的缓存
  final lruCache = MapCache<String, String>.lru(maximumSize: 100);
  await lruCache.set('key1', 'value1');
}

Future<String> fetchUserFromDatabase(String key) async {
  // 模拟数据库查询
  return 'User data for $key';
}
```

---

## 7. quiver.check — 前置条件检查

受 Google Guava Preconditions 启发，提供强于 `assert` 的条件检查。

```dart
import 'package:quiver/check.dart';

class UserService {
  void createUser(String name, int age, String? email) {
    // checkArgument: 参数验证
    checkArgument(name.isNotEmpty, message: '用户名不能为空');
    checkArgument(age >= 0 && age <= 150, message: '年龄超出范围');

    // checkNotNull: 非空检查（返回非空值，方便链式）
    final validEmail = checkNotNull(email, message: '邮箱不能为空');

    // checkState: 状态检查
    checkState(_isDatabaseConnected(), message: '数据库未连接');

    // checkListIndex: 列表索引检查
    final list = [1, 2, 3];
    checkListIndex(1, list.length);  // ✅
    // checkListIndex(5, list.length); // ❌ RangeError

    // 消息可以是惰性函数（仅在失败时构建）
    checkArgument(name.length >= 2, message: () =>
        '用户名长度不足: ${name.length} < 2');
  }

  bool _isDatabaseConnected() => true;
}
```

**checkNotNull 的典型用法：**

```dart
void processOrder(Order? order) {
  final validOrder = checkNotNull(order); // 若 null 则抛 ArgumentError
  // validOrder 不再是可空类型
  print(validOrder.id);
}
```

---

## 8. quiver.core — 核心工具

### 8.1 哈希工具

用于自定义 `hashCode` 实现。

```dart
import 'package:quiver/core.dart';

class Person {
  final String name;
  final int age;
  final String? email;

  Person(this.name, this.age, this.email);

  @override
  bool operator ==(Object other) =>
      other is Person &&
      other.name == name &&
      other.age == age &&
      other.email == email;

  @override
  int get hashCode {
    // 2 个字段
    // return hash2(name, age);

    // 3 个字段
    // return hash3(name, age, email);

    // 4 个字段
    // return hash4(a, b, c, d);

    // 多个字段（列表）
    return hashObjects([name, age, email]);
  }
}
```

### 8.2 Optional — 可选值（已废弃）

> **⚠️ 已废弃：** Dart 2.12+ 已全面支持 NNBD（空安全），`Optional` 已被 `T?` 替代。仅在 Dart 2.12 之前的老代码中可能见到。

```dart
// ❌ 不要再使用
// Optional.of('value');
// Optional.absent();

// ✅ 使用 Dart 原生空安全
String? maybeValue;
final value = maybeValue ?? 'default';
```

---

## 9. quiver.pattern — 模式匹配

### 9.1 Glob — 文件路径通配符

```dart
import 'package:quiver/pattern.dart';

void main() {
  // 创建 glob 模式
  final glob = Glob('lib/**/*.dart');

  // Glob 实现了 Pattern 接口
  print(glob.matchAsPrefix('lib/main.dart'));       // Match
  print(glob.matchAsPrefix('lib/src/utils.dart'));  // Match
  print(glob.matchAsPrefix('test/test.dart'));      // null

  // 字符串匹配
  'lib/models/user.dart'.contains(glob); // true
  'pubspec.yaml'.contains(glob);         // false

  // 常用模式
  Glob('*.dart');          // 所有 .dart 文件
  Glob('**/*.test.dart');  // 所有测试文件（递归）
  Glob('lib/*.dart');      // lib 目录下的 .dart 文件（非递归）
  Glob('images/**');       // images 目录下的所有文件（递归）
}
```

### 9.2 escapeRegex — 转义正则特殊字符

```dart
import 'package:quiver/pattern.dart';

void main() {
  // 将普通字符串转为安全的正则字面量
  final userInput = '(Hello) [world] {2024} $100.50 ^end$';
  final escaped = escapeRegex(userInput);

  print(escaped);
  // \\(Hello\\) \\[world\\] \\{2024\\} \\$100\\.50 \\^end\\$

  // 可以安全地用于 RegExp 构造
  final regex = RegExp(escaped);
  regex.hasMatch('(Hello) [world] {2024} \$100.50 ^end\$'); // true
}
```

### 9.3 matchesAny — 多模式匹配

```dart
import 'package:quiver/pattern.dart';

void main() {
  // 匹配任意一个模式（OR）
  final pattern = matchesAny([
    Glob('*.dart'),
    Glob('*.yaml'),
  ]);

  'main.dart'.contains(pattern);     // true
  'pubspec.yaml'.contains(pattern);  // true
  'README.md'.contains(pattern);     // false

  // 排除某些模式
  final withExclusion = matchesAny(
    [Glob('lib/**')],
    exclude: [Glob('lib/generated/**')],
  );

  'lib/main.dart'.contains(withExclusion);                    // true
  'lib/generated/model.dart'.contains(withExclusion);        // false
}
```

### 9.4 matchesFull — 完整匹配

```dart
import 'package:quiver/pattern.dart';

void main() {
  matchesFull(RegExp(r'\d+'), '123');     // true（完整匹配）
  matchesFull(RegExp(r'\d+'), 'abc123');  // false（部分匹配）
  matchesFull(RegExp(r'\d+'), '123abc');  // false（部分匹配）
}
```

---

## 10. quiver.strings — 字符串工具

### 10.1 判空系列

```dart
import 'package:quiver/strings.dart';

void main() {
  // 空白字符串判断
  isBlank(null);      // true
  isBlank('');        // true
  isBlank('   ');     // true
  isBlank('  .  ');   // false

  isNotBlank('hello'); // true
  isNotBlank('   ');   // false

  isEmpty(null);   // true
  isEmpty('');     // true
  isEmpty(' ');    // false

  isNotEmpty('hello'); // true
  isNotEmpty('');      // false
  isNotEmpty(null);    // false（注意：null 也返回 false）
}
```

### 10.2 大小写不敏感比较

```dart
import 'package:quiver/strings.dart';

void main() {
  equalsIgnoreCase('Hello', 'hello');     // true
  equalsIgnoreCase('HELLO', 'hello');     // true
  equalsIgnoreCase('hello', 'world');     // false
  equalsIgnoreCase(null, null);           // true（两个 null 也算相等）

  compareIgnoreCase('apple', 'Apple');  // 0（相等）
  compareIgnoreCase('apple', 'Banana'); // < 0
  compareIgnoreCase('Banana', 'apple'); // > 0
}
```

### 10.3 loop — 安全的环状子串

`loop` 是 quiver 中最有特色的字符串函数——它不会抛 `RangeError`，支持负索引和越界索引。

```dart
import 'package:quiver/strings.dart';

void main() {
  // 基本用法：类似 substring
  loop('hello', 0, 3);   // 'hel'

  // 负索引：从末尾开始计数
  loop('/path/to/file.txt', -3); // 'txt'（取最后 3 个字符）

  // 旋转（Rotating）
  loop('lohel', -3, 2);  // 'hello'（将 "lohel" 旋转得到 "hello"）

  // 重复（Repeating）
  loop('la ', 0, 8);     // 'la la la'（无尾部空格）

  // 反向（Reversing）
  loop('top', 3, 0);     // 'pot'

  // 永远不会抛 RangeError
  loop('abc', 0, 100);   // 'abcabcabcabc...'（自动循环）
}
```

### 10.4 center — 居中对齐

```dart
import 'package:quiver/strings.dart';

void main() {
  center('hello', 11, '-*'); // '--hello-*-*'（填充到 11 字符，左侧 2 个 '-'，右侧 4 个 '-*-*'）

  center('hi', 10, '_');     // '____hi____'
  center('hi', 3, '_');      // '_hi'
  center('hello', 5, '_');   // 'hello'（已够长则不填充）
}
```

### 10.5 字符类型判断

```dart
import 'package:quiver/strings.dart';

void main() {
  isDigit('5'.runes.first);  // true
  isDigit('a'.runes.first);  // false
  isDigit(' '.runes.first);  // false

  isWhitespace(' '.runes.first);  // true
  isWhitespace('\t'.runes.first); // true
  isWhitespace('\n'.runes.first); // true
  isWhitespace('a'.runes.first);  // false
}
```

---

## 11. quiver.time — 时间工具

### 11.1 时间常量

```dart
import 'package:quiver/time.dart';

void main() {
  // 常用时间常量（const Duration）
  aMicrosecond;  // Duration(microseconds: 1)
  aMillisecond;  // Duration(milliseconds: 1)
  aSecond;       // Duration(seconds: 1)
  aMinute;       // Duration(minutes: 1)
  anHour;        // Duration(hours: 1)
  aDay;          // Duration(days: 1)
  aWeek;         // Duration(days: 7)

  // 使用场景
  final timeout = aSecond * 30;       // 30 秒
  final ttl = aDay * 7;               // 7 天
  final interval = aMinute * 15;      // 15 分钟
  final delay = aMillisecond * 500;   // 500 毫秒
}
```

### 11.2 Clock — 可测试的时间抽象

`Clock` 是 quiver 中最有价值的设计之一——它让你在测试中自由控制时间。

```dart
import 'package:quiver/time.dart';

// 生产代码：使用 Clock 而非 DateTime.now()
class SessionManager {
  final Clock clock;

  SessionManager(this.clock);

  bool isSessionExpired(DateTime lastActive, Duration timeout) {
    return lastActive.add(timeout).isBefore(clock.now());
  }

  DateTime get nextExpiration =>
      clock.now().add(aDay * 30);
}

// 生产中使用系统时钟
final manager = SessionManager(Clock.system);

// 测试中使用 FakeAsync 提供的时钟
// final fakeAsync = FakeAsync();
// await fakeAsync.run((async) {
//   final clock = async.getClock(DateTime(2024, 1, 1));
//   final manager = SessionManager(clock);
//   // ...
// });
```

### 11.3 日期计算工具

```dart
import 'package:quiver/time.dart';

void main() {
  // 闰年判断
  isLeapYear(2024); // true
  isLeapYear(2023); // false

  // 月份天数
  daysInMonth(2024, 2);   // 29（闰年）
  daysInMonth(2023, 2);   // 28

  // 安全限制日期
  clampDayOfMonth(year: 2024, month: 2, day: 30); // 29（2 月最大 29 天）
  clampDayOfMonth(year: 2023, month: 2, day: 30); // 28
}
```

---

## 12. 测试库

### 12.1 FakeAsync — 假异步时间控制器

最强大的测试工具——让基于 `Timer`、`Future.delayed` 的代码变得可测。

```dart
import 'package:quiver/testing/async.dart';
import 'package:test/test.dart';

void main() {
  test('FakeAsync 可以控制时间推进', () {
    FakeAsync().run((async) {
      var result = '';

      // 安排一个 5 秒后的定时器
      Timer(Duration(seconds: 5), () {
        result = '5 seconds later';
      });

      // 安排一个 3 秒后的定时器
      Timer(Duration(seconds: 3), () {
        result = '3 seconds later';
      });

      // 推进 4 秒
      async.elapse(Duration(seconds: 4));
      expect(result, '3 seconds later'); // 3 秒的已触发

      // 再推进 2 秒
      async.elapse(Duration(seconds: 2));
      expect(result, '5 seconds later'); // 5 秒的也触发了
    });
  });

  test('FakeAsync 支持周期性定时器', () {
    FakeAsync().run((async) {
      var count = 0;

      Timer.periodic(Duration(seconds: 1), (_) {
        count++;
      });

      async.elapse(Duration(seconds: 3));
      expect(count, 3);

      async.elapse(Duration(seconds: 2));
      expect(count, 5);
    });
  });

  test('flushMicrotasks / flushTimers', () {
    FakeAsync().run((async) {
      var microtaskRan = false;
      var timerRan = false;

      Future.microtask(() => microtaskRan = true);
      Timer.run(() => timerRan = true);

      async.flushMicrotasks();
      expect(microtaskRan, true);
      expect(timerRan, false); // Timer 不是 microtask

      async.flushTimers();
      expect(timerRan, true);
    });
  });

  test('FakeAsync 的 Clock', () {
    FakeAsync().run((async) {
      final clock = async.getClock(DateTime(2024, 1, 1));
      expect(clock.now(), DateTime(2024, 1, 1));

      async.elapse(Duration(days: 7));
      expect(clock.now(), DateTime(2024, 1, 8));
    });
  });
}
```

### 12.2 FakeStopwatch — 假秒表

```dart
import 'package:quiver/testing/time.dart';
import 'package:test/test.dart';

void main() {
  test('FakeStopwatch 使用自定义时间函数', () {
    var now = 0;
    final stopwatch = FakeStopwatch(() => now);

    stopwatch.start();
    now = 1000; // 微秒
    stopwatch.stop();

    expect(stopwatch.elapsedMicroseconds, 1000);
    expect(stopwatch.elapsed, Duration(microseconds: 1000));
  });
}
```

### 12.3 areEqualityGroups — 相等性测试匹配器

用于测试 `==` 和 `hashCode` 实现是否正确。

```dart
import 'package:quiver/testing/equality.dart';
import 'package:test/test.dart';

class Point {
  final int x, y;
  Point(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      other is Point && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

void main() {
  test('Point 的 == 和 hashCode 实现正确', () {
    expect([
      // 同一组内的实例应该相等（相同的 hashCode）
      [Point(1, 2), Point(1, 2)],
      // 不同组之间应该不相等（不同的 hashCode）
      [Point(3, 4)],
      [Point(5, 6)],
    ], areEqualityGroups);
  });
}
```

---

## 13. 实际应用场景

### 13.1 数据缓存层

```dart
import 'package:quiver/cache.dart';
import 'package:quiver/collection.dart';
import 'package:quiver/time.dart';

class UserService {
  final Cache<String, User> _userCache = MapCache<String, User>.lru(
    maximumSize: 1000,
  );

  Future<User> getUser(String id) => _userCache.get(
        id,
        ifAbsent: (_) => _fetchFromApi(id),
      );

  Future<void> invalidateUser(String id) => _userCache.invalidate(id);
}
```

### 13.2 分组统计（Multimap 应用）

```dart
import 'package:quiver/collection.dart';

class OrderAnalyzer {
  /// 按分类统计订单
  static ListMultimap<String, Order> categorize(List<Order> orders) {
    final result = ListMultimap<String, Order>();
    for (final order in orders) {
      result.add(order.category, order);
    }
    return result;
  }

  /// 按用户分组订单
  static ListMultimap<String, Order> groupByUser(List<Order> orders) {
    return orders.fold(
      ListMultimap<String, Order>(),
      (map, order) => map..add(order.userId, order),
    );
  }
}
```

### 13.3 TreeSet 实现有序排重

```dart
import 'package:quiver/collection.dart';

class Leaderboard {
  final TreeSet<ScoreEntry> _entries;

  Leaderboard()
      : _entries = TreeSet<ScoreEntry>(
          comparator: (a, b) {
            // 分数高的在前，分数相同则按名字排序
            final scoreCmp = -a.score.compareTo(b.score);
            return scoreCmp != 0 ? scoreCmp : a.name.compareTo(b.name);
          },
        );

  void addScore(String name, int score) {
    _entries.add(ScoreEntry(name, score));
  }

  List<ScoreEntry> getTop(int n) => _entries.take(n).toList();

  ScoreEntry? searchByName(String name) =>
      _entries.searchNearest(ScoreEntry(name, 0));
}

class ScoreEntry implements Comparable<ScoreEntry> {
  final String name;
  final int score;

  ScoreEntry(this.name, this.score);

  @override
  int compareTo(ScoreEntry other) {
    final scoreCmp = -score.compareTo(other.score);
    return scoreCmp != 0 ? scoreCmp : name.compareTo(other.name);
  }
}
```

### 13.4 批量数据处理（iterables 应用）

```dart
import 'package:quiver/iterables.dart';

class DataProcessor {
  /// 分批处理大量数据
  static Future<void> processInBatches<T>(
    List<T> items,
    int batchSize,
    Future<void> Function(List<T> batch) processor,
  ) async {
    for (final batch in partition(items, batchSize)) {
      await processor(batch);
    }
  }

  /// 合并多个有序流
  static Iterable<LogEntry> mergeLogs(
    List<List<LogEntry>> logStreams,
  ) {
    return merge(
      logStreams,
      (a, b) => a.timestamp.compareTo(b.timestamp),
    );
  }

  /// 生成一系列时间点
  static List<DateTime> generateTimeSlots(
    DateTime start,
    DateTime end,
    Duration interval,
  ) {
    final slotCount = end.difference(start) ~/ interval;
    return range(0, slotCount).map((i) => start + interval * i).toList();
  }
}
```

### 13.5 HTTP 响应校验（check 应用）

```dart
import 'package:quiver/check.dart';

class HttpResponseValidator {
  static void validateStatusCode(int statusCode) {
    checkArgument(
      statusCode >= 100 && statusCode < 600,
      message: () => '无效的状态码: $statusCode',
    );
  }

  static Map<String, dynamic> parseResponse(
    Map<String, dynamic>? response,
  ) {
    checkState(response != null, message: '响应为空');
    return response!;
  }
}
```

### 13.6 FakeAsync 测试定时任务

```dart
import 'package:quiver/testing/async.dart';
import 'package:test/test.dart';

class AutoSaveService {
  int saveCount = 0;

  void start() {
    Timer.periodic(Duration(seconds: 30), (_) {
      saveCount++;
    });
  }
}

void main() {
  test('自动保存每 30 秒触发一次', () {
    FakeAsync().run((async) {
      final service = AutoSaveService();
      service.start();

      expect(service.saveCount, 0);

      async.elapse(Duration(seconds: 30));
      expect(service.saveCount, 1);

      async.elapse(Duration(seconds: 60));
      expect(service.saveCount, 3);
    });
  });
}
```

### 13.7 Glob 文件过滤

```dart
import 'package:quiver/pattern.dart';
import 'dart:io';

class FileFinder {
  static List<File> findFiles(Directory dir, String pattern) {
    final glob = Glob(pattern);
    return dir.listSync(recursive: true).whereType<File>().where((f) {
      return f.path.contains(glob);
    }).toList();
  }

  static bool isConfigFile(String path) {
    final configPattern = matchesAny([
      Glob('*.yaml'),
      Glob('*.json'),
      Glob('*.xml'),
    ]);
    return configPattern.matchAsPrefix(path.split('/').last) != null;
  }
}
```

### 13.8 组合集合类型实现复杂业务

```dart
import 'package:quiver/collection.dart';

class PermissionManager {
  // 角色 -> 权限 的多值映射
  final ListMultimap<String, String> _rolePermissions =
      ListMultimap<String, String>();

  // 用户 -> 角色 的映射
  final HashBiMap<String, String> _userRoles = HashBiMap<String, String>();

  void assignRole(String userId, String role) {
    _userRoles[userId] = role;
  }

  List<String> getPermissions(String userId) {
    final role = _userRoles[userId];
    if (role == null) return [];
    return _rolePermissions[role];
  }

  String? findUserByRole(String role) {
    return _userRoles.inverse[role];
  }
}
```

---

## 14. 注意事项与最佳实践

### 14.1 导入原则

- **不要通篇导入整个 quiver**，只导入需要的子库
- quiver 没有统一的 `quiver.dart` 入口，必须按子库导入

### 14.2 版本兼容

- quiver 3.2.2 支持 Dart 2.17+ 和 Dart 3.x
- `Optional` 已在 3.x 标记为废弃，迁移到 Dart 空安全
- `firstNonNull` 标记为废弃，使用 `??` 操作符

### 14.3 性能考量

| 类/函数 | 性能备注 |
|---------|----------|
| `LruMap` | get/set O(1)，自动淘汰有轻微哈希开销 |
| `Multimap` | 基于标准 Map，add/get O(1) |
| `BiMap` | 内部维护两个 Map，写入 O(1) 但有额外内存 |
| `TreeSet` | 插入/查找 O(log n)，比 HashSet 慢但有序 |
| `FakeAsync` | 测试专用，单线程模拟，性能不影响生产 |
| `GeneratingIterable` | 惰性求值，适合无限或深度遍历 |

### 14.4 与 Dart 3 新特性的关系

| quiver 特性 | Dart 3 推荐（如适用） |
|-------------|----------------------|
| `Optional<T>` | `T?` 空安全类型 |
| `hash2/hash3/hash4/hashObjects` | `Object.hash()` / `Object.hashAll()` |
| `Pair`（quiver 无此类型） | Record `(A, B)` |
| `Multimap` | 仍有价值，Dart 3 未内置 |
| `BiMap` | 仍有价值 |
| `TreeSet` | 仍有价值（Dart 标准库只有 HashSet） |
| `FakeAsync` | 仍有价值 |
| `range` | 仍有价值（Dart 3 有 `for (var i in 0.to(5))` 但需要其他包） |
| `Glob` | 需要自定义或另找替代 |

### 14.5 与其他包的协作

```dart
// quiver.collection + dartx 结合使用
import 'package:collection/collection.dart'; // groupBy（也有）
import 'package:quiver/collection.dart';      // Multimap
import 'package:dartx/dartx.dart';            // extension methods

// Dart 标准库 collection 包也有 groupBy，但 Multimap 是 quiver 独有的
```

### 14.6 常见陷阱

```dart
// ⚠️ 不要用 equalsIgnoreCase 做排序
// equalsIgnoreCase 返回 bool，不可用于排序
list.sort((a, b) => compareIgnoreCase(a, b)); // ✅ 使用 compareIgnoreCase

// ⚠️ checkListIndex 返回 index，可用在表达式
int safeAccess(List list, int index) {
  return list[checkListIndex(index, list.length)];
}

// ⚠️ loop 的 from 是 inclusive，to 是 exclusive
loop('hello', 0, 2); // 'he'（不包括 index 2）

// ⚠️ LruMap 不是线程安全的
// Flutter/Dart 单线程模型下没问题，但在 isolate 间共享时需注意

// ⚠️ MapCache.lru() 的 maximumSize 默认值
MapCache.lru(); // 无默认限制（int 最大值）
```

---

> **参考链接**
>
> - [quiver on pub.dev](https://pub.dev/packages/quiver)
> - [quiver API 文档](https://pub.dev/documentation/quiver/latest/)
> - [quiver GitHub](https://github.com/google/quiver-dart)
> - [Guava Preconditions (quiver.check 灵感来源)](https://github.com/google/guava/wiki/PreconditionsExplained)
