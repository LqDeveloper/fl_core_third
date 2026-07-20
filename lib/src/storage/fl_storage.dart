/// 键值存储抽象接口。
///
/// 定义统一的异步键值存储 API，所有存储后端（SharedPreferences、SecureStorage 等）
/// 均实现此接口，便于扩展与切换。
///
/// ```dart
/// class MySqliteStorage implements FlStorage { ... }
/// ```
abstract class FlStorage {
  /// 初始化存储实例。使用前必须调用一次。
  Future<void> init();

  /// 写入字符串 [value] 到 [key]。
  Future<bool> setString(String key, String value);

  /// 读取 [key] 对应的字符串，不存在时返回 [defValue]。
  Future<String> getString(String key, {String defValue = ''});

  /// 写入布尔值 [value] 到 [key]。
  Future<bool> setBool(String key, bool value);

  /// 读取 [key] 对应的布尔值，不存在时返回 [defValue]。
  Future<bool> getBool(String key, {bool defValue = false});

  /// 写入整数 [value] 到 [key]。
  Future<bool> setInt(String key, int value);

  /// 读取 [key] 对应的整数，不存在时返回 [defValue]。
  Future<int> getInt(String key, {int defValue = 0});

  /// 写入浮点数 [value] 到 [key]。
  Future<bool> setDouble(String key, double value);

  /// 读取 [key] 对应的浮点数，不存在时返回 [defValue]。
  Future<double> getDouble(String key, {double defValue = 0.0});

  /// 将 Map [value] 序列化为 JSON 写入 [key]。
  Future<bool> setStringMap(String key, Map<String, dynamic> value);

  /// 读取 [key] 对应的 JSON Map，不存在或解析失败时返回 [defValue]。
  Future<Map<String, dynamic>> getStringMap(
    String key, {
    Map<String, dynamic> defValue = const {},
  });

  /// 判断 [key] 是否存在。
  Future<bool> containsKey(String key);

  /// 删除 [key] 及其对应的值。
  Future<bool> remove(String key);

  /// 清空所有存储数据。
  Future<bool> clear();

  /// 读取所有已存储的键值对。
  Future<Map<String, dynamic>> readAll();

  /// 遍历所有键值对。[callback] 接收 `(key, value)`。
  void forEach(void Function(String key, Object? value) callback);
}
