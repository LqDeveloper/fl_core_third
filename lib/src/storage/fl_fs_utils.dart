import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'fl_storage.dart';

/// 安全存储实现（iOS: Keychain / Android: EncryptedSharedPreferences）。
///
/// 实现 [FlStorage] 接口，所有值通过 [FlutterSecureStorage] 持久化。
///
/// ```dart
/// await FlFSUtils.instance.init();
/// await FlFSUtils.instance.setString('token', 'abc');
/// ```
class FlFSUtils implements FlStorage {
  FlFSUtils._();

  static final FlFSUtils instance = FlFSUtils._();

  late final FlutterSecureStorage _secureStorage;

  @override
  Future<void> init() async {
    _secureStorage = const FlutterSecureStorage();
  }

  // ────────────────────────────────────────────────────────────
  //  String
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> setString(String key, String value) async {
    try {
      await _secureStorage.write(key: key, value: value);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String> getString(String key, {String defValue = ''}) async {
    try {
      return (await _secureStorage.read(key: key)) ?? defValue;
    } catch (_) {
      return defValue;
    }
  }

  // ────────────────────────────────────────────────────────────
  //  Bool
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> setBool(String key, bool value) async {
    return setString(key, value.toString());
  }

  @override
  Future<bool> getBool(String key, {bool defValue = false}) async {
    final raw = await getString(key);
    if (raw.isEmpty) return defValue;
    return raw == 'true';
  }

  // ────────────────────────────────────────────────────────────
  //  Int
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> setInt(String key, int value) async {
    return setString(key, value.toString());
  }

  @override
  Future<int> getInt(String key, {int defValue = 0}) async {
    final raw = await getString(key);
    return int.tryParse(raw) ?? defValue;
  }

  // ────────────────────────────────────────────────────────────
  //  Double
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> setDouble(String key, double value) async {
    return setString(key, value.toString());
  }

  @override
  Future<double> getDouble(String key, {double defValue = 0.0}) async {
    final raw = await getString(key);
    return double.tryParse(raw) ?? defValue;
  }

  // ────────────────────────────────────────────────────────────
  //  Map（JSON 序列化）
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> setStringMap(String key, Map<String, dynamic> value) async {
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
  //  元操作
  // ────────────────────────────────────────────────────────────

  @override
  Future<bool> containsKey(String key) async {
    try {
      return await _secureStorage.containsKey(key: key);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> remove(String key) async {
    try {
      await _secureStorage.delete(key: key);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> clear() async {
    try {
      await _secureStorage.deleteAll();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>> readAll() async {
    try {
      return await _secureStorage.readAll();
    } catch (_) {
      return const {};
    }
  }

  @override
  void forEach(void Function(String key, Object? value) callback) {
    // FlutterSecureStorage 不支持同步遍历；通过 readAll 后异步回调。
    readAll().then((map) {
      for (final entry in map.entries) {
        callback(entry.key, entry.value);
      }
    });
  }
}
