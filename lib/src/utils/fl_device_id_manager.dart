import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:android_id/android_id.dart';
import 'package:meta/meta.dart';
import 'package:uuid/uuid.dart';

import '../storage/fl_fs_utils.dart';

/// 设备唯一标识符管理类
///
/// 确保 [deviceId] 在 App 卸载重装后**不会改变**：
///
/// | 平台   | 方案                                                                  |
/// | ------ | --------------------------------------------------------------------- |
/// | Android | 使用 Android ID（Android 8.0+ 按签名密钥作用域分配，重装不变）        |
/// | iOS     | 首次启动生成 UUID → 写入 **Keychain**；后续读取 Keychain 中的同一 UUID |
///
/// 使用前需确保 [FlFSUtils.instance.init] 已被调用：
/// ```dart
/// await FlFSUtils.instance.init();
/// final deviceId = await FlDeviceIdManager.getDeviceId();
/// ```
@internal
class FlDeviceIdManager {
  static const _kDeviceIdKey = 'persistent_device_id';

  /// 获取持久化的设备唯一标识符。
  ///
  /// - **Android**: 返回 Android ID（签名密钥作用域，卸载重装不变）。
  /// - **iOS**: 返回 Keychain 持久化的 UUID v4（卸载重装不变）。
  ///
  /// 抛出 [UnsupportedError]（Web / 其他平台）。
  static Future<String> getDeviceId() async {
    if (Platform.isAndroid) {
      return (await const AndroidId().getId()) ?? '';
    }
    if (Platform.isIOS) {
      return _getOrCreateIOSDeviceId();
    }
    throw UnsupportedError(
      'FlDeviceIdManager 不支持当前平台: ${Platform.operatingSystem}',
    );
  }

  /// iOS 专用：从 Keychain 读取已有 ID，不存在则生成并持久化
  static Future<String> _getOrCreateIOSDeviceId() async {
    final existing = await FlFSUtils.instance.getString(_kDeviceIdKey);
    if (existing.isNotEmpty) {
      return existing;
    }

    final newId = const Uuid().v4();
    await FlFSUtils.instance.setString(_kDeviceIdKey, newId);
    return newId;
  }
}
