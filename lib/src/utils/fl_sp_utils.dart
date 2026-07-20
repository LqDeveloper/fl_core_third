import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences 键值对存储回调。
typedef FlSPKeyValueCallBack = void Function(String key, Object? value);

/// SharedPreferences 工具类。
///
/// 封装 [SharedPreferences]，提供类型化的键值读写方法。
/// 使用前需先调用 [initSP] 初始化。
///
/// ```dart
/// await FlSPUtils.initSP();
/// await FlSPUtils.putString('name', '张三');
/// final name = FlSPUtils.getString('name'); // "张三"
/// ```
class FlSPUtils {
  FlSPUtils._();

  static late SharedPreferences _preferences;

  /// 初始化 SharedPreferences 实例。使用前必须调用一次。
  static Future<void> initSP() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static Future<bool> _putString(String? key, String? value) async {
    if (key == null || key.isEmpty) return false;
    try {
      if (value == null || value.isEmpty) {
        return await _preferences.setString(key, '');
      }
      return await _preferences.setString(key, value);
    } catch (_) {
      return false;
    }
  }

  static String _getString(String? key, {String defValue = ''}) {
    if (key == null || key.isEmpty) return defValue;
    try {
      return _preferences.getString(key) ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  /// 判断 [key] 是否存在。
  static bool hasKey(String? key) {
    if (key == null || key.isEmpty) return false;
    try {
      return _preferences.getKeys().contains(key);
    } catch (_) {
      return false;
    }
  }

  /// 写入字符串 [value] 到 [key]。
  static Future<bool> putString(String? key, String? value) {
    return _putString(key, value);
  }

  /// 读取 [key] 对应的字符串，不存在时返回 [defValue]。
  static String getString(String? key, {String defValue = ""}) {
    return _getString(key, defValue: defValue);
  }

  /// 写入布尔值 [value] 到 [key]。
  // ignore: avoid_positional_boolean_parameters
  static Future<bool> putBool(String? key, bool? value) async {
    if (key == null || key.isEmpty || value == null) return false;
    try {
      return await _preferences.setBool(key, value);
    } catch (_) {
      return false;
    }
  }

  /// 读取 [key] 对应的布尔值，不存在时返回 [defValue]。
  static bool getBool(String? key, {bool defValue = false}) {
    if (key == null || key.isEmpty) return defValue;
    try {
      return _preferences.getBool(key) ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  /// 写入整数 [value] 到 [key]。
  static Future<bool> putInt(String? key, int? value) async {
    if (key == null || key.isEmpty || value == null) return false;
    try {
      return await _preferences.setInt(key, value);
    } catch (_) {
      return false;
    }
  }

  /// 读取 [key] 对应的整数，不存在时返回 [defValue]。
  static int getInt(String? key, {int defValue = 0}) {
    if (key == null || key.isEmpty) return defValue;
    try {
      return _preferences.getInt(key) ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  /// 写入浮点数 [value] 到 [key]。
  static Future<bool> putDouble(String? key, double? value) async {
    if (key == null || key.isEmpty || value == null) return false;
    try {
      return await _preferences.setDouble(key, value);
    } catch (_) {
      return false;
    }
  }

  /// 读取 [key] 对应的浮点数，不存在时返回 [defValue]。
  static double getDouble(String? key, {double defValue = 0.0}) {
    if (key == null || key.isEmpty) return defValue;
    try {
      return _preferences.getDouble(key) ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  /// 写入字符串列表 [value] 到 [key]。
  static Future<bool> putStringList(String? key, List<String>? value) async {
    if (key == null || key.isEmpty) return false;
    try {
      if (value == null || value.isEmpty) {
        return await _preferences.setStringList(key, []);
      }
      return await _preferences.setStringList(key, value);
    } catch (_) {
      return false;
    }
  }

  /// 读取 [key] 对应的字符串列表，不存在时返回 [defValue]。
  static List<String> getStringList(
    String? key, {
    List<String> defValue = const [],
  }) {
    if (key == null || key.isEmpty) return defValue;
    try {
      final result = _preferences.getStringList(key);
      if (result == null) return defValue;
      return result;
    } catch (_) {
      return defValue;
    }
  }

  /// 将 Map [value] 序列化为 JSON 写入 [key]。
  static Future<bool> putStringMap(String? key, Map? value) async {
    if (key == null || key.isEmpty) return false;
    if (value == null) return _putString(key, '');
    return _putString(key, jsonEncode(value));
  }

  /// 读取 [key] 对应的 JSON Map，不存在或解析失败时返回 [defValue]。
  static Map getStringMap(String? key, {Map defValue = const {}}) {
    if (key == null || key.isEmpty) return defValue;
    final jsonString = _getString(key);
    if (jsonString.isEmpty) return defValue;
    try {
      return json.decode(jsonString);
    } catch (_) {
      return defValue;
    }
  }

  /// 删除 [key] 及其对应的值。
  static Future<bool> remove(String? key) async {
    if (key == null || key.isEmpty) return false;
    try {
      return await _preferences.remove(key);
    } catch (_) {
      return false;
    }
  }

  /// 清空所有存储数据。
  static Future<bool> clear() async {
    try {
      return await _preferences.clear();
    } catch (_) {
      return false;
    }
  }

  /// 遍历所有键值对。[callback] 接收 `(key, value)`。
  static void forEach(FlSPKeyValueCallBack callBack) {
    try {
      final keys = _preferences.getKeys();
      for (final key in keys) {
        final value = _preferences.get(key);
        callBack(key, value);
      }
    } catch (_) {
      // 静默失败
    }
  }

  /// 所有键值对的 Map 副本。
  static Map<String, dynamic> get allKayValueMap {
    try {
      final map = <String, dynamic>{};
      final keys = _preferences.getKeys();
      for (final key in keys) {
        map[key] = _preferences.get(key);
      }
      return map;
    } catch (_) {
      return const {};
    }
  }
}
