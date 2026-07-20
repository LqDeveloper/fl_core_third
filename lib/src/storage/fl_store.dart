import 'fl_sp_utils.dart';
import 'fl_storage.dart';

/// 全局统一键值存储。
///
/// 基于 [FlStorage] 接口的代理类，可配置底层存储后端与当前标签（tag）。
/// 默认使用 [FlSPUtils]（SharedPreferences），可通过 [config] 切换为
/// [FlFSUtils]（SecureStorage）或任意自定义 [FlStorage] 实现。
///
/// ### 快速使用（默认 SP 后端）
/// ```dart
/// await FlStore.instance.init();
/// await FlStore.instance.setString('key', 'value');
/// ```
///
/// ### 配置为安全存储
/// ```dart
/// FlStore.config(backend: FlFSUtils.instance);
/// await FlStore.instance.init();
/// ```
///
/// ### 按用户标签隔离（登录后设置 tag，所有 key 自动添加 `${tag}_` 前缀）
/// ```dart
/// FlStore.instance.tag = 'user_42';
/// await FlStore.instance.setString('name', '张三');
/// // 实际存储 key: user_42_name
///
/// // 查/删该用户全部数据
/// final keys = await FlStore.instance.getKeysForTag('user_42');
/// await FlStore.instance.clearByTag('user_42');
/// ```
class FlStore implements FlStorage {
  FlStore._(this._backend);

  static FlStore? _instance;
  final FlStorage _backend;

  /// 当前标签。设置后读写操作自动为 key 添加 `${tag}_` 前缀。
  ///
  /// 常用于按用户隔离数据：登录后设为 `user_{id}`，退出时 `clearByTag` 后置 null。
  String? tag;

  /// 全局单例，默认以 [FlSPUtils]（SharedPreferences）为后端。
  static FlStore get instance {
    _instance ??= FlStore._(FlSPUtils.instance);
    return _instance!;
  }

  /// 配置全局存储后端。
  ///
  /// 可在首次使用 [instance] 前调用以指定后端，或在运行中切换后端。
  /// 切换后新实例将使用新后端，旧实例不受影响。
  static void config({required FlStorage backend}) {
    _instance = FlStore._(backend);
  }

  /// 重置为默认后端（[FlSPUtils]）。
  static void reset() {
    _instance = null;
  }

  /// 当 [tag] 不为 null 且不为空时，为 [key] 添加 `${tag}_` 前缀。
  String _maybePrefix(String key) {
    final t = tag;
    if (t == null || t.isEmpty) return key;
    return '${t}_$key';
  }

  // ──────────────────────────────────────────────
  //  标签范围操作
  // ──────────────────────────────────────────────

  /// 获取指定 [tag] 下的所有原始 key（不含标签前缀）。
  Future<List<String>> getKeysForTag(String tag) async {
    final all = await _backend.readAll();
    final prefix = '${tag}_';
    return all.keys
        .where((k) => k.startsWith(prefix))
        .map((k) => k.substring(prefix.length))
        .toList();
  }

  /// 删除指定 [tag] 下的所有数据。
  Future<void> clearByTag(String tag) async {
    final keys = await getKeysForTag(tag);
    final prefix = '${tag}_';
    for (final key in keys) {
      await _backend.remove('$prefix$key');
    }
  }

  // ──────────────────────────────────────────────
  //  委托方法（自动添加 tag 前缀）
  // ──────────────────────────────────────────────

  @override
  Future<void> init() => _backend.init();

  @override
  Future<bool> setString(String key, String value) =>
      _backend.setString(_maybePrefix(key), value);

  @override
  Future<String> getString(String key, {String defValue = ''}) =>
      _backend.getString(_maybePrefix(key), defValue: defValue);

  @override
  Future<bool> setBool(String key, bool value) =>
      _backend.setBool(_maybePrefix(key), value);

  @override
  Future<bool> getBool(String key, {bool defValue = false}) =>
      _backend.getBool(_maybePrefix(key), defValue: defValue);

  @override
  Future<bool> setInt(String key, int value) =>
      _backend.setInt(_maybePrefix(key), value);

  @override
  Future<int> getInt(String key, {int defValue = 0}) =>
      _backend.getInt(_maybePrefix(key), defValue: defValue);

  @override
  Future<bool> setDouble(String key, double value) =>
      _backend.setDouble(_maybePrefix(key), value);

  @override
  Future<double> getDouble(String key, {double defValue = 0.0}) =>
      _backend.getDouble(_maybePrefix(key), defValue: defValue);

  @override
  Future<bool> setStringMap(String key, Map<String, dynamic> value) =>
      _backend.setStringMap(_maybePrefix(key), value);

  @override
  Future<Map<String, dynamic>> getStringMap(
    String key, {
    Map<String, dynamic> defValue = const {},
  }) =>
      _backend.getStringMap(_maybePrefix(key), defValue: defValue);

  @override
  Future<bool> containsKey(String key) =>
      _backend.containsKey(_maybePrefix(key));

  @override
  Future<bool> remove(String key) => _backend.remove(_maybePrefix(key));

  /// 清空全部数据（不受 tag 影响，慎用）。
  @override
  Future<bool> clear() => _backend.clear();

  /// 读取全部键值对（key 为实际存储值，含 tag 前缀）。
  @override
  Future<Map<String, dynamic>> readAll() => _backend.readAll();

  /// 遍历全部键值对（key 为实际存储值，含 tag 前缀）。
  @override
  void forEach(void Function(String key, Object? value) callback) =>
      _backend.forEach(callback);
}
