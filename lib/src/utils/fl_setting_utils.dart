import 'package:app_settings/app_settings.dart';

// ignore_for_file: unintended_html_in_doc_comment
/// 系统设置工具类
///
/// 提供跳转到各种系统设置页面的功能，支持 Android 和 iOS 平台。
/// 基于 app_settings 插件实现，可以引导用户到特定的系统设置页面。
///
/// 使用示例：
/// ```dart
/// // 打开WiFi设置
/// await SettingUtils.openWifi();
///
/// // 打开位置服务设置
/// await SettingUtils.openLocation();
///
/// // 打开应用通知设置
/// await SettingUtils.openNotification();
/// ```
///
/// 注意：
/// - 不同平台支持的设置页面可能不同
/// - 某些设置页面可能在特定Android版本中不可用
/// - iOS可能会弹出确认对话框
class FlSettingUtils {
  /// 私有构造函数，防止实例化
  FlSettingUtils._();

  /// 打开WiFi设置页面
  ///
  /// 引导用户到系统的WiFi设置页面，用户可以在此页面：
  /// - 开启/关闭WiFi
  /// - 连接/断开WiFi网络
  /// - 管理已保存的WiFi网络
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 当检测到网络连接问题时
  /// if (!hasNetworkConnection) {
  ///   await SettingUtils.openWifi();
  /// }
  /// ```
  static Future<void> openWifi() {
    return AppSettings.openAppSettings(type: AppSettingsType.wifi);
  }

  /// 打开位置服务设置页面
  ///
  /// 引导用户到系统的位置服务设置页面，用户可以在此页面：
  /// - 开启/关闭位置服务
  /// - 设置位置精度
  /// - 管理应用位置权限
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 当需要位置权限时
  /// if (!hasLocationPermission) {
  ///   await SettingUtils.openLocation();
  /// }
  /// ```
  static Future<void> openLocation() {
    return AppSettings.openAppSettings(type: AppSettingsType.location);
  }

  /// 打开安全设置页面
  ///
  /// 引导用户到系统的安全设置页面，用户可以在此页面：
  /// - 设置屏幕锁定方式
  /// - 管理设备管理员
  /// - 配置安全选项
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 引导用户设置安全锁屏
  /// await SettingUtils.openSecurity();
  /// ```
  static Future<void> openSecurity() {
    return AppSettings.openAppSettings(type: AppSettingsType.security);
  }

  /// 打开锁屏与密码设置页面
  ///
  /// 引导用户到锁屏与密码设置页面，用户可以在此页面：
  /// - 设置锁屏密码
  /// - 配置生物识别
  /// - 设置自动锁屏时间
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 建议用户设置锁屏密码
  /// await SettingUtils.openLockAndPassword();
  /// ```
  static Future<void> openLockAndPassword() {
    return AppSettings.openAppSettings(type: AppSettingsType.lockAndPassword);
  }

  /// 打开系统设置主页面
  ///
  /// 引导用户到系统设置的主页面，用户可以访问所有设置选项。
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 打开通用设置页面
  /// await SettingUtils.openSettings();
  /// ```
  static Future<void> openSettings() {
    return AppSettings.openAppSettings();
  }

  /// 打开蓝牙设置页面
  ///
  /// 引导用户到蓝牙设置页面，用户可以在此页面：
  /// - 开启/关闭蓝牙
  /// - 配对蓝牙设备
  /// - 管理已连接的蓝牙设备
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 当需要蓝牙连接时
  /// if (!isBluetoothEnabled) {
  ///   await SettingUtils.openBluetooth();
  /// }
  /// ```
  static Future<void> openBluetooth() {
    return AppSettings.openAppSettings(type: AppSettingsType.bluetooth);
  }

  /// 打开数据漫游设置页面
  ///
  /// 引导用户到数据漫游设置页面，用户可以在此页面：
  /// - 开启/关闭数据漫游
  /// - 设置漫游数据限制
  /// - 查看漫游费用设置
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 提醒用户关闭数据漫游以避免费用
  /// await SettingUtils.openDataRoaming();
  /// ```
  static Future<void> openDataRoaming() {
    return AppSettings.openAppSettings(type: AppSettingsType.dataRoaming);
  }

  /// 打开日期和时间设置页面
  ///
  /// 引导用户到日期和时间设置页面，用户可以在此页面：
  /// - 设置系统日期和时间
  /// - 选择时区
  /// - 设置自动同步时间
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 当检测到时间不准确时
  /// await SettingUtils.openDate();
  /// ```
  static Future<void> openDate() {
    return AppSettings.openAppSettings(type: AppSettingsType.date);
  }

  /// 打开显示设置页面
  ///
  /// 引导用户到显示设置页面，用户可以在此页面：
  /// - 调整屏幕亮度
  /// - 设置屏幕方向
  /// - 配置字体大小
  /// - 设置壁纸
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 建议用户调整显示设置
  /// await SettingUtils.openDisplay();
  /// ```
  static Future<void> openDisplay() {
    return AppSettings.openAppSettings(type: AppSettingsType.display);
  }

  /// 打开通知设置页面
  ///
  /// 引导用户到通知设置页面，用户可以在此页面：
  /// - 开启/关闭应用通知
  /// - 设置通知样式
  /// - 配置勿扰模式
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 当需要通知权限时
  /// if (!hasNotificationPermission) {
  ///   await SettingUtils.openNotification();
  /// }
  /// ```
  static Future<void> openNotification() {
    return AppSettings.openAppSettings(type: AppSettingsType.notification);
  }

  /// 打开声音设置页面
  ///
  /// 引导用户到声音设置页面，用户可以在此页面：
  /// - 调整系统音量
  /// - 设置铃声和通知音
  /// - 配置震动设置
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 建议用户调整声音设置
  /// await SettingUtils.openSound();
  /// ```
  static Future<void> openSound() {
    return AppSettings.openAppSettings(type: AppSettingsType.sound);
  }

  /// 打开内部存储设置页面
  ///
  /// 引导用户到内部存储设置页面，用户可以在此页面：
  /// - 查看存储空间使用情况
  /// - 清理存储空间
  /// - 管理应用存储权限
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 当存储空间不足时
  /// if (isStorageFull) {
  ///   await SettingUtils.openInternalStorage();
  /// }
  /// ```
  static Future<void> openInternalStorage() {
    return AppSettings.openAppSettings(type: AppSettingsType.internalStorage);
  }

  /// 打开电池优化设置页面
  ///
  /// 引导用户到电池优化设置页面，用户可以在此页面：
  /// - 关闭应用的电池优化（防止被杀后台）
  /// - 查看电池使用情况
  /// - 设置省电模式
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 建议用户关闭应用的电池优化以保持后台运行
  /// await SettingUtils.openBatteryOptimization();
  /// ```
  static Future<void> openBatteryOptimization() {
    return AppSettings.openAppSettings(
      type: AppSettingsType.batteryOptimization,
    );
  }

  /// 打开NFC设置页面
  ///
  /// 引导用户到NFC设置页面，用户可以在此页面：
  /// - 开启/关闭NFC功能
  /// - 设置默认支付应用
  /// - 配置Android Beam
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 当需要NFC功能时
  /// if (needsNFC && !isNFCEnabled) {
  ///   await SettingUtils.openNFC();
  /// }
  /// ```
  static Future<void> openNFC() {
    return AppSettings.openAppSettings(type: AppSettingsType.nfc);
  }

  /// 打开VPN设置页面
  ///
  /// 引导用户到VPN设置页面，用户可以在此页面：
  /// - 添加/删除VPN配置
  /// - 连接/断开VPN
  /// - 管理VPN设置
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 注意：此方法设置了 asAnotherTask: true，会在新任务中打开设置页面
  ///
  /// 示例：
  /// ```dart
  /// // 引导用户设置VPN
  /// await SettingUtils.openVPN();
  /// ```
  static Future<void> openVPN() {
    return AppSettings.openAppSettings(
      type: AppSettingsType.vpn,
      asAnotherTask: true,
    );
  }

  /// 打开设备信息设置页面
  ///
  /// 引导用户到设备信息设置页面，用户可以在此页面：
  /// - 查看设备型号和系统版本
  /// - 查看设备状态信息
  /// - 访问高级设置选项
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 注意：此方法设置了 asAnotherTask: true，会在新任务中打开设置页面
  ///
  /// 示例：
  /// ```dart
  /// // 引导用户查看设备信息
  /// await SettingUtils.openDevice();
  /// ```
  static Future<void> openDevice() {
    return AppSettings.openAppSettings(
      type: AppSettingsType.device,
      asAnotherTask: true,
    );
  }

  /// 打开辅助功能设置页面
  ///
  /// 引导用户到辅助功能设置页面，用户可以在此页面：
  /// - 开启辅助功能服务
  /// - 设置无障碍选项
  /// - 配置语音助手
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 注意：此方法设置了 asAnotherTask: true，会在新任务中打开设置页面
  ///
  /// 示例：
  /// ```dart
  /// // 当应用需要辅助功能权限时
  /// await SettingUtils.openAccessibility();
  /// ```
  static Future<void> openAccessibility() {
    return AppSettings.openAppSettings(
      type: AppSettingsType.accessibility,
      asAnotherTask: true,
    );
  }

  /// 打开开发者选项设置页面
  ///
  /// 引导用户到开发者选项设置页面，用户可以在此页面：
  /// - 开启USB调试
  /// - 设置开发者工具
  /// - 配置性能监控选项
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 注意：
  /// - 此方法设置了 asAnotherTask: true，会在新任务中打开设置页面
  /// - 开发者选项默认是隐藏的，需要在设备信息中多次点击版本号来激活
  ///
  /// 示例：
  /// ```dart
  /// // 引导开发者打开开发者选项
  /// await SettingUtils.openDeveloper();
  /// ```
  static Future<void> openDeveloper() {
    return AppSettings.openAppSettings(
      type: AppSettingsType.developer,
      asAnotherTask: true,
    );
  }

  /// 打开热点设置页面
  ///
  /// 引导用户到移动热点设置页面，用户可以在此页面：
  /// - 开启/关闭移动热点
  /// - 设置热点名称和密码
  /// - 管理已连接的设备
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 注意：此方法设置了 asAnotherTask: true，会在新任务中打开设置页面
  ///
  /// 示例：
  /// ```dart
  /// // 引导用户设置移动热点
  /// await SettingUtils.openHotspot();
  /// ```
  static Future<void> openHotspot() {
    return AppSettings.openAppSettings(
      type: AppSettingsType.hotspot,
      asAnotherTask: true,
    );
  }

  /// 打开APN设置页面
  ///
  /// 引导用户到APN（接入点名称）设置页面，用户可以在此页面：
  /// - 添加/编辑APN配置
  /// - 选择网络接入点
  /// - 配置移动数据设置
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 注意：此方法设置了 asAnotherTask: true，会在新任务中打开设置页面
  ///
  /// 示例：
  /// ```dart
  /// // 当网络连接有问题时，引导用户检查APN设置
  /// await SettingUtils.openAPN();
  /// ```
  static Future<void> openAPN() {
    return AppSettings.openAppSettings(
      type: AppSettingsType.apn,
      asAnotherTask: true,
    );
  }

  /// 打开闹钟设置页面
  ///
  /// 引导用户到闹钟设置页面，用户可以在此页面：
  /// - 添加/删除闹钟
  /// - 设置闹钟铃声
  /// - 配置重复选项
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 注意：此方法设置了 asAnotherTask: true，会在新任务中打开设置页面
  ///
  /// 示例：
  /// ```dart
  /// // 引导用户设置闹钟
  /// await SettingUtils.openAlarm();
  /// ```
  static Future<void> openAlarm() {
    return AppSettings.openAppSettings(
      type: AppSettingsType.alarm,
      asAnotherTask: true,
    );
  }

  /// 打开订阅设置页面
  ///
  /// 引导用户到应用订阅设置页面，用户可以在此页面：
  /// - 查看当前订阅
  /// - 管理订阅服务
  /// - 取消或续费订阅
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 注意：
  /// - 此方法设置了 asAnotherTask: true，会在新任务中打开设置页面
  /// - 主要适用于iOS设备的App Store订阅管理
  ///
  /// 示例：
  /// ```dart
  /// // 引导用户管理应用订阅
  /// await SettingUtils.openSubscriptions();
  /// ```
  static Future<void> openSubscriptions() {
    return AppSettings.openAppSettings(
      type: AppSettingsType.subscriptions,
      asAnotherTask: true,
    );
  }

  /// 打开相机设置页面
  ///
  /// 引导用户到相机设置页面，用户可以在此页面：
  /// - 管理相机权限
  /// - 设置相机相关选项
  /// - 配置相机功能
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 当需要相机权限时
  /// if (!hasCameraPermission) {
  ///   await SettingUtils.openCamera();
  /// }
  /// ```
  static Future<void> openCamera() {
    return AppSettings.openAppSettings(type: AppSettingsType.camera);
  }

  /// 打开应用设置页面
  ///
  /// 引导用户到当前应用的系统设置页面，用户可以在此页面：
  /// - 管理应用权限
  /// - 设置通知选项
  /// - 配置应用相关设置
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 当权限被永久拒绝时，引导用户到应用设置
  /// if (isPermissionPermanentlyDenied) {
  ///   await SettingUtils.openAppSettings();
  /// }
  /// ```
  static Future<void> openAppSettings() {
    return AppSettings.openAppSettings();
  }

  /// 根据 AppSettingsType 打开指定的设置页面
  ///
  /// 这是一个通用的方法，可以根据传入的 AppSettingsType 打开对应的设置页面。
  ///
  /// 参数：
  /// - [type] - 要打开的设置页面类型
  /// - [asAnotherTask] - 是否在新任务中打开（可选，默认为 false）
  ///
  /// 返回：
  /// - Future<void> - 操作完成时Future完成
  ///
  /// 示例：
  /// ```dart
  /// // 打开WiFi设置
  /// await SettingUtils.openSettingsByType(AppSettingsType.wifi);
  ///
  /// // 在新任务中打开VPN设置
  /// await SettingUtils.openSettingsByType(
  ///   AppSettingsType.vpn,
  ///   asAnotherTask: true,
  /// );
  /// ```
  static Future<void> openSettingsByType(
    AppSettingsType type, {
    bool asAnotherTask = false,
  }) {
    return AppSettings.openAppSettings(
      type: type,
      asAnotherTask: asAnotherTask,
    );
  }
}
