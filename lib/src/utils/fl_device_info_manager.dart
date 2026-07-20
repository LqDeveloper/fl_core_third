import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

import 'fl_device_id_manager.dart';

/// 常见品牌名称中，用于推断平板的关键词
const _kTabletKeywords = ['tablet', 'tab', 'pad', 'xiaoxin', 'mipad'];

/// 常见品牌名称中，用于推断桌面设备的关键词
const _kDesktopKeywords = ['desktop', 'pc'];

/// 常见品牌名称中，用于推断电视的关键词
const _kTvKeywords = ['tv', 'androidtv'];

/// 常见品牌名称中，用于推断可穿戴的关键词
const _kWearableKeywords = ['watch', 'wear'];

/// 设备类型枚举：phone / tablet / desktop / tv / wearable / unknown
enum FlDeviceType { phone, tablet, desktop, tv, wearable, unknown }

class FlDeviceInfo {
  /// 系统类型: "Android" 或 "iOS"
  final String osType;

  /// 系统版本号: 例如 "14" (Android) 或 "17.4.1" (iOS)
  final String osVersion;

  /// 设备用户自定义名称: 例如 "张三的 iPhone" (Android 为 device 代号，iOS 为用户设置的名称)
  final String deviceName;

  /// 设备出厂型号: 例如 "Pixel 8" 或 "iPhone 15 Pro"
  final String deviceModel;

  /// 品牌: 例如 "google" / "samsung" / "xiaomi" (Android) 或 "Apple" (iOS)
  final String brand;

  /// 硬件底层代号: 例如 "shiba" (Android) 或 "iPhone16,1" (iOS)
  final String hardwareId;

  /// 设备类型: 参见 [DeviceType] 枚举
  /// - Android: 基于 [android.device]、[android.model]、[android.product] 等字段中的关键词推断
  /// - iOS: 基于 [ios.model] 是否为 "iPad" 判断
  final FlDeviceType deviceType;

  /// 是否为真机: true 为真实设备，false 为模拟器
  final bool isPhysicalDevice;

  /// 系统语言: 例如 "zh_CN" / "en_US" / "ja_JP"
  final String systemLanguage;

  /// 系统时区: 例如 "Asia/Shanghai" / "America/New_York"
  final String timezone;

  /// 用于设备唯一性追踪的特征指纹（非绝对唯一，但可用于风控）
  final String fingerPrintId;

  /// 设备唯一标识符：Android 为 Android ID，iOS 为 生成的UUID
  final String deviceId;

  bool get isIOS => Platform.isIOS;

  bool get isAndroid => Platform.isAndroid;

  FlDeviceInfo({
    required this.osType,
    required this.osVersion,
    required this.deviceName,
    required this.deviceModel,
    required this.brand,
    required this.hardwareId,
    required this.deviceType,
    required this.isPhysicalDevice,
    required this.systemLanguage,
    required this.timezone,
    required this.fingerPrintId,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() {
    return {
      'osType': osType,
      'osVersion': osVersion,
      'deviceName': deviceName,
      'deviceModel': deviceModel,
      'brand': brand,
      'hardwareId': hardwareId,
      'deviceType': deviceType.name,
      'isPhysicalDevice': isPhysicalDevice,
      'systemLanguage': systemLanguage,
      'timezone': timezone,
      'fingerPrintId': fingerPrintId,
      'deviceId': deviceId,
    };
  }
}

class FlDeviceInfoManager {
  FlDeviceInfoManager._();

  static final DeviceInfoPlugin _deviceInfoPlugin = DeviceInfoPlugin();
  static FlDeviceInfo? _deviceInfo;

  static FlDeviceInfo? get deviceInfo => _deviceInfo;

  static Future<FlDeviceInfo> getDeviceInfo() async {
    _deviceInfo ??= await _getUniversalInfo();
    return _deviceInfo!;
  }

  /// 初始化设备信息（仅赋值缓存，不返回值）。
  static Future<void> initInfo() async {
    await getDeviceInfo();
  }

  /// 核心方法：获取双端交集并对齐后的通用设备信息
  static Future<FlDeviceInfo> _getUniversalInfo() async {
    if (Platform.isAndroid) {
      final android = await _deviceInfoPlugin.androidInfo;
      return FlDeviceInfo(
        osType: 'Android',
        osVersion: android.version.release,
        deviceName: android.device,
        deviceModel: android.model,
        brand: android.brand,
        hardwareId: android.hardware,
        deviceType: _inferAndroidDeviceType(
          android.model,
          android.device,
          android.product,
        ),
        isPhysicalDevice: android.isPhysicalDevice,
        systemLanguage: Platform.localeName,
        timezone: DateTime.now().timeZoneName,
        fingerPrintId: android.fingerprint,
        deviceId: await FlDeviceIdManager.getDeviceId(),
      );
    } else if (Platform.isIOS) {
      final ios = await _deviceInfoPlugin.iosInfo;
      return FlDeviceInfo(
        osType: 'iOS',
        osVersion: ios.systemVersion,
        deviceName: ios.name,
        deviceModel: _mapIosMachineToModel(ios.utsname.machine),
        brand: 'Apple',
        hardwareId: ios.utsname.machine,
        deviceType: _inferIosDeviceType(ios.model, ios.utsname.machine),
        isPhysicalDevice: ios.isPhysicalDevice,
        systemLanguage: Platform.localeName,
        timezone: DateTime.now().timeZoneName,
        fingerPrintId: ios.identifierForVendor ?? '',
        deviceId: await FlDeviceIdManager.getDeviceId(),
      );
    } else {
      throw UnsupportedError("不支持的操作系统: ${Platform.operatingSystem}");
    }
  }

  /// 辅助方法：将 iOS 底层的 machine 硬件代号（如 iPhone16,1）转换为市场通用名称
  static String _mapIosMachineToModel(String machine) {
    // ---------- iPhone ----------
    const iosModels = <String, String>{
      // iPhone 5s / SE (1st)
      'iPhone6,1': 'iPhone 5s',
      'iPhone6,2': 'iPhone 5s',
      'iPhone8,4': 'iPhone SE (1st generation)',

      // iPhone 6 / 6 Plus
      'iPhone7,1': 'iPhone 6 Plus',
      'iPhone7,2': 'iPhone 6',

      // iPhone 6s / 6s Plus
      'iPhone8,1': 'iPhone 6s',
      'iPhone8,2': 'iPhone 6s Plus',

      // iPhone 7 / 7 Plus
      'iPhone9,1': 'iPhone 7',
      'iPhone9,2': 'iPhone 7 Plus',
      'iPhone9,3': 'iPhone 7',
      'iPhone9,4': 'iPhone 7 Plus',

      // iPhone 8 / 8 Plus / X
      'iPhone10,1': 'iPhone 8',
      'iPhone10,2': 'iPhone 8 Plus',
      'iPhone10,3': 'iPhone X',
      'iPhone10,4': 'iPhone 8',
      'iPhone10,5': 'iPhone 8 Plus',
      'iPhone10,6': 'iPhone X',

      // iPhone XS / XS Max / XR
      'iPhone11,2': 'iPhone XS',
      'iPhone11,4': 'iPhone XS Max',
      'iPhone11,6': 'iPhone XS Max',
      'iPhone11,8': 'iPhone XR',

      // iPhone 11 系列
      'iPhone12,1': 'iPhone 11',
      'iPhone12,3': 'iPhone 11 Pro',
      'iPhone12,5': 'iPhone 11 Pro Max',

      // iPhone SE (2nd)
      'iPhone12,8': 'iPhone SE (2nd generation)',

      // iPhone 12 系列
      'iPhone13,1': 'iPhone 12 mini',
      'iPhone13,2': 'iPhone 12',
      'iPhone13,3': 'iPhone 12 Pro',
      'iPhone13,4': 'iPhone 12 Pro Max',

      // iPhone 13 系列
      'iPhone14,2': 'iPhone 13 Pro',
      'iPhone14,3': 'iPhone 13 Pro Max',
      'iPhone14,4': 'iPhone 13 mini',
      'iPhone14,5': 'iPhone 13',

      // iPhone SE (3rd)
      'iPhone14,6': 'iPhone SE (3rd generation)',

      // iPhone 14 系列
      'iPhone14,7': 'iPhone 14',
      'iPhone14,8': 'iPhone 14 Plus',
      'iPhone15,2': 'iPhone 14 Pro',
      'iPhone15,3': 'iPhone 14 Pro Max',

      // iPhone 15 系列
      'iPhone15,4': 'iPhone 15',
      'iPhone15,5': 'iPhone 15 Plus',
      'iPhone16,1': 'iPhone 15 Pro',
      'iPhone16,2': 'iPhone 15 Pro Max',

      // iPhone 16 系列
      'iPhone17,1': 'iPhone 16 Pro',
      'iPhone17,2': 'iPhone 16 Pro Max',
      'iPhone17,3': 'iPhone 16',
      'iPhone17,4': 'iPhone 16 Plus',

      // iPhone 17 系列
      'iPhone18,1': 'iPhone 17 Pro',
      'iPhone18,2': 'iPhone 17 Pro Max',
      'iPhone18,3': 'iPhone 17',
      'iPhone18,4': 'iPhone Air',
      'iPhone18,5': 'iPhone 17e',

      // ---------- iPad ----------
      // iPad (5th - 10th)
      'iPad6,11': 'iPad (5th generation)',
      'iPad6,12': 'iPad (5th generation)',
      'iPad7,5': 'iPad (6th generation)',
      'iPad7,6': 'iPad (6th generation)',
      'iPad7,11': 'iPad (7th generation)',
      'iPad7,12': 'iPad (7th generation)',
      'iPad11,6': 'iPad (8th generation)',
      'iPad11,7': 'iPad (8th generation)',
      'iPad12,1': 'iPad (9th generation)',
      'iPad12,2': 'iPad (9th generation)',
      'iPad13,18': 'iPad (10th generation)',
      'iPad13,19': 'iPad (10th generation)',

      // iPad mini
      'iPad4,4': 'iPad mini 2',
      'iPad4,5': 'iPad mini 2',
      'iPad4,6': 'iPad mini 2',
      'iPad4,7': 'iPad mini 3',
      'iPad4,8': 'iPad mini 3',
      'iPad4,9': 'iPad mini 3',
      'iPad5,1': 'iPad mini 4',
      'iPad5,2': 'iPad mini 4',
      'iPad11,1': 'iPad mini (5th generation)',
      'iPad11,2': 'iPad mini (5th generation)',
      'iPad14,1': 'iPad mini (6th generation)',
      'iPad14,2': 'iPad mini (6th generation)',

      // iPad Air
      'iPad4,1': 'iPad Air',
      'iPad4,2': 'iPad Air',
      'iPad4,3': 'iPad Air',
      'iPad5,3': 'iPad Air 2',
      'iPad5,4': 'iPad Air 2',
      'iPad11,3': 'iPad Air (3rd generation)',
      'iPad11,4': 'iPad Air (3rd generation)',
      'iPad13,1': 'iPad Air (4th generation)',
      'iPad13,2': 'iPad Air (4th generation)',
      'iPad13,16': 'iPad Air (5th generation)',
      'iPad13,17': 'iPad Air (5th generation)',
      'iPad14,8': 'iPad Air 11-inch (M2)',
      'iPad14,9': 'iPad Air 11-inch (M2)',
      'iPad14,10': 'iPad Air 13-inch (M2)',
      'iPad14,11': 'iPad Air 13-inch (M2)',

      // iPad Pro
      'iPad6,3': 'iPad Pro 9.7-inch',
      'iPad6,4': 'iPad Pro 9.7-inch',
      'iPad6,7': 'iPad Pro 12.9-inch (1st generation)',
      'iPad6,8': 'iPad Pro 12.9-inch (1st generation)',
      'iPad7,1': 'iPad Pro 12.9-inch (2nd generation)',
      'iPad7,2': 'iPad Pro 12.9-inch (2nd generation)',
      'iPad7,3': 'iPad Pro 10.5-inch',
      'iPad7,4': 'iPad Pro 10.5-inch',
      'iPad8,1': 'iPad Pro 11-inch (1st generation)',
      'iPad8,2': 'iPad Pro 11-inch (1st generation)',
      'iPad8,3': 'iPad Pro 11-inch (1st generation)',
      'iPad8,4': 'iPad Pro 11-inch (1st generation)',
      'iPad8,5': 'iPad Pro 12.9-inch (3rd generation)',
      'iPad8,6': 'iPad Pro 12.9-inch (3rd generation)',
      'iPad8,7': 'iPad Pro 12.9-inch (3rd generation)',
      'iPad8,8': 'iPad Pro 12.9-inch (3rd generation)',
      'iPad8,9': 'iPad Pro 11-inch (2nd generation)',
      'iPad8,10': 'iPad Pro 11-inch (2nd generation)',
      'iPad8,11': 'iPad Pro 12.9-inch (4th generation)',
      'iPad8,12': 'iPad Pro 12.9-inch (4th generation)',
      'iPad13,4': 'iPad Pro 11-inch (3rd generation)',
      'iPad13,5': 'iPad Pro 11-inch (3rd generation)',
      'iPad13,6': 'iPad Pro 11-inch (3rd generation)',
      'iPad13,7': 'iPad Pro 11-inch (3rd generation)',
      'iPad13,8': 'iPad Pro 12.9-inch (5th generation)',
      'iPad13,9': 'iPad Pro 12.9-inch (5th generation)',
      'iPad13,10': 'iPad Pro 12.9-inch (5th generation)',
      'iPad13,11': 'iPad Pro 12.9-inch (5th generation)',
      'iPad14,3': 'iPad Pro 11-inch (4th generation)',
      'iPad14,4': 'iPad Pro 11-inch (4th generation)',
      'iPad14,5': 'iPad Pro 12.9-inch (6th generation)',
      'iPad14,6': 'iPad Pro 12.9-inch (6th generation)',

      // ---------- iPod Touch ----------
      'iPod7,1': 'iPod touch (6th generation)',
      'iPod9,1': 'iPod touch (7th generation)',
    };

    if (iosModels.containsKey(machine)) {
      return iosModels[machine]!;
    }

    if (machine.startsWith('iPhone')) return 'iPhone ($machine)';
    if (machine.startsWith('iPad')) return 'iPad ($machine)';
    if (machine.startsWith('iPod')) return 'iPod touch ($machine)';
    // 模拟器通常返回 "i386" / "x86_64" / "arm64"
    return machine;
  }

  /// 通过 Android 设备的 model / device / product 字段中的关键词推断设备类型
  static FlDeviceType _inferAndroidDeviceType(
    String model,
    String device,
    String product,
  ) {
    final combined = '$model $device $product'.toLowerCase();

    if (_kTvKeywords.any((kw) => combined.contains(kw))) {
      return FlDeviceType.tv;
    }
    if (_kDesktopKeywords.any((kw) => combined.contains(kw))) {
      return FlDeviceType.desktop;
    }
    if (_kWearableKeywords.any((kw) => combined.contains(kw))) {
      return FlDeviceType.wearable;
    }
    if (_kTabletKeywords.any((kw) => combined.contains(kw))) {
      return FlDeviceType.tablet;
    }

    return FlDeviceType.phone;
  }

  /// 通过 iOS [model] 和 [machine] 代号推断设备类型
  static FlDeviceType _inferIosDeviceType(String model, String machine) {
    if (model.startsWith('iPad') || machine.startsWith('iPad')) {
      return FlDeviceType.tablet;
    }
    return FlDeviceType.phone;
  }
}
