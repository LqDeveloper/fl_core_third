import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 安全存储工具类 —— 对标 [SPUtils] 的 API 风格
///
/// 封装 [FlutterSecureStorage]（iOS: Keychain / Android: EncryptedSharedPreferences），
/// 提供类型化的读写方法。
///
/// 使用前必须先调用 [initFS]：
/// ```dart
/// await FSUtils.initFS();
/// ```
class FlFSUtils {
  FlFSUtils._();

  static late final FlutterSecureStorage _secureStorage;

  /// 初始化安全存储实例。使用前必须调用一次。
  static Future<void> initFS() async {
    _secureStorage = const FlutterSecureStorage();
  }

  // ────────────────────────────────────────────────────────────
  //  String
  // ────────────────────────────────────────────────────────────

  /// 写入字符串 [value] 到 [key]。
  /// 返回 `true` 表示写入成功，`false` 表示 key 为空。
  static Future<bool> putString(String? key, String? value) async {
    if (key == null || key.isEmpty) return false;
    try {
      await _secureStorage.write(key: key, value: value ?? '');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 读取 [key] 对应的字符串，不存在时返回 [defValue]。
  static Future<String> getString(String? key, {String defValue = ''}) async {
    if (key == null || key.isEmpty) return defValue;
    try {
      final result = await _secureStorage.read(key: key);
      return result ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  // ────────────────────────────────────────────────────────────
  //  Bool（序列化为 "true" / "false"）
  // ────────────────────────────────────────────────────────────

  /// 写入布尔值 [value] 到 [key]。
  // ignore: avoid_positional_boolean_parameters
  static Future<bool> putBool(String? key, bool? value) async {
    if (key == null || key.isEmpty || value == null) return false;
    return putString(key, value.toString());
  }

  /// 读取 [key] 对应的布尔值，不存在时返回 [defValue]。
  static Future<bool> getBool(String? key, {bool defValue = false}) async {
    if (key == null || key.isEmpty) return defValue;
    final raw = await getString(key);
    if (raw.isEmpty) return defValue;
    return raw == 'true';
  }

  // ────────────────────────────────────────────────────────────
  //  Int（序列化为十进制字符串）
  // ────────────────────────────────────────────────────────────

  /// 写入整数 [value] 到 [key]。
  static Future<bool> putInt(String? key, int? value) async {
    if (key == null || key.isEmpty || value == null) return false;
    return putString(key, value.toString());
  }

  /// 读取 [key] 对应的整数，不存在或解析失败时返回 [defValue]。
  static Future<int> getInt(String? key, {int defValue = 0}) async {
    if (key == null || key.isEmpty) return defValue;
    final raw = await getString(key);
    if (raw.isEmpty) return defValue;
    return int.tryParse(raw) ?? defValue;
  }

  // ────────────────────────────────────────────────────────────
  //  Double（序列化为十进制字符串）
  // ────────────────────────────────────────────────────────────

  /// 写入浮点数 [value] 到 [key]。
  static Future<bool> putDouble(String? key, double? value) async {
    if (key == null || key.isEmpty || value == null) return false;
    return putString(key, value.toString());
  }

  /// 读取 [key] 对应的浮点数，不存在或解析失败时返回 [defValue]。
  static Future<double> getDouble(String? key, {double defValue = 0.0}) async {
    if (key == null || key.isEmpty) return defValue;
    final raw = await getString(key);
    if (raw.isEmpty) return defValue;
    return double.tryParse(raw) ?? defValue;
  }

  // ────────────────────────────────────────────────────────────
  //  Map（JSON 序列化）
  // ────────────────────────────────────────────────────────────

  /// 将 Map [value] 序列化为 JSON 字符串写入 [key]。
  static Future<bool> putStringMap(String? key, Map? value) async {
    if (key == null || key.isEmpty) return false;
    if (value == null) return putString(key, '');
    return putString(key, jsonEncode(value));
  }

  /// 读取 [key] 对应的 JSON Map，不存在或解析失败时返回 [defValue]。
  static Future<Map<String, dynamic>> getStringMap(
    String? key, {
    Map<String, dynamic> defValue = const {},
  }) async {
    if (key == null || key.isEmpty) return defValue;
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
  //  元操作
  // ────────────────────────────────────────────────────────────

  /// 判断 [key] 是否存在。
  static Future<bool> containsKey(String? key) async {
    if (key == null || key.isEmpty) return false;
    try {
      return await _secureStorage.containsKey(key: key);
    } catch (_) {
      return false;
    }
  }

  /// 删除 [key] 及其对应的值。
  static Future<bool> remove(String? key) async {
    if (key == null || key.isEmpty) return false;
    try {
      await _secureStorage.delete(key: key);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 清空所有存储数据。
  static Future<bool> deleteAll() async {
    try {
      await _secureStorage.deleteAll();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 读取所有已存储的键值对。
  static Future<Map<String, String>> readAll() async {
    try {
      return await _secureStorage.readAll();
    } catch (_) {
      return const {};
    }
  }
}
