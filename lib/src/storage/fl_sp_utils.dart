import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'fl_storage.dart';

/// SharedPreferences 键值对存储回调。
typedef FlSPKeyValueCallBack = void Function(String key, Object? value);

/// SharedPreferences 存储实现。
///
/// 实现 [FlStorage] 接口，基于 [SharedPreferences] 提供轻量级键值持久化。
///
/// ```dart
/// await FlSPUtils.instance.init();
/// await FlSPUtils.instance.setString('name', '张三');
/// final name = await FlSPUtils.instance.getString('name'); // "张三"
/// ```
class FlSPUtils implements FlStorage {
  FlSPUtils._();

  static final FlSPUtils instance = FlSPUtils._();

  SharedPreferences? _preferences;

  @override
  Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    // init() 后 _preferences 必定不为 null
    return _preferences!;
  }

  // ────────────────────────────────────────────────────────────
  //  String
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> setString(String key, String value) async {
    try {
      return await _p.setString(key, value);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String> getString(String key, {String defValue = ''}) async {
    try {
      return _p.getString(key) ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  // ────────────────────────────────────────────────────────────
  //  Bool
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> setBool(String key, bool value) async {
    try {
      return await _p.setBool(key, value);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> getBool(String key, {bool defValue = false}) async {
    try {
      return _p.getBool(key) ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  // ────────────────────────────────────────────────────────────
  //  Int
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> setInt(String key, int value) async {
    try {
      return await _p.setInt(key, value);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<int> getInt(String key, {int defValue = 0}) async {
    try {
      return _p.getInt(key) ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  // ────────────────────────────────────────────────────────────
  //  Double
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> setDouble(String key, double value) async {
    try {
      return await _p.setDouble(key, value);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<double> getDouble(String key, {double defValue = 0.0}) async {
    try {
      return _p.getDouble(key) ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  // ────────────────────────────────────────────────────────────
  //  Map（JSON 序列化）
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> setStringMap(
      String key, Map<String, dynamic> value) async {
    return setString(key, jsonEncode(value));
  }

  @override
  Future<Map<String, dynamic>> getStringMap(
    String key, {
    Map<String, dynamic> defValue = const {},
  }) async {
    final raw = await getString(key);
    if (raw.isEmpty) return defValue;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return defValue;
    } catch (_) {
      return defValue;
    }
  }

  // ────────────────────────────────────────────────────────────
  //  字符串列表（FlSPUtils 特有，不在 [FlStorage] 接口中）
  // ────────────────────────────────────────────────────────────

  /// 写入字符串列表 [value] 到 [key]。
  Future<bool> setStringList(String key, List<String> value) async {
    try {
      return await _p.setStringList(key, value);
    } catch (_) {
      return false;
    }
  }

  /// 读取 [key] 对应的字符串列表，不存在时返回 [defValue]。
  Future<List<String>> getStringList(
    String key, {
    List<String> defValue = const [],
  }) async {
    try {
      return _p.getStringList(key) ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  // ────────────────────────────────────────────────────────────
  //  元操作
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> containsKey(String key) async {
    try {
      return _p.containsKey(key);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> remove(String key) async {
    try {
      return await _p.remove(key);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> clear() async {
    try {
      return await _p.clear();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>> readAll() async {
    try {
      final map = <String, dynamic>{};
      for (final key in _p.getKeys()) {
        map[key] = _p.get(key);
      }
      return map;
    } catch (_) {
      return const {};
    }
  }

  @override
  void forEach(void Function(String key, Object? value) callback) {
    try {
      for (final key in _p.getKeys()) {
        callback(key, _p.get(key));
      }
    } catch (_) {
      // 静默失败
    }
  }
}
