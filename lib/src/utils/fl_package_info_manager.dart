import 'package:package_info_plus/package_info_plus.dart';

/// App 包信息模型
class FlAppPackageInfo {
  /// App 显示名称: 例如 "微信" / "fl_core_third"
  final String appName;

  /// 包名 / Bundle Identifier: 例如 "com.example.app"
  final String packageName;

  /// 版本号: 例如 "1.2.3"
  final String version;

  /// Build 号: 例如 "42"
  final String buildNumber;

  /// 构建签名（仅 Android 可用，iOS 返回空字符串）
  final String buildSignature;

  /// 安装来源（仅 Android 可用，iOS 返回空字符串）
  final String installerStore;

  /// 构造 [FlAppPackageInfo] 实例。
  FlAppPackageInfo({
    required this.appName,
    required this.packageName,
    required this.version,
    required this.buildNumber,
    required this.buildSignature,
    required this.installerStore,
  });

  /// 序列化为 JSON Map。
  Map<String, dynamic> toJson() {
    return {
      'appName': appName,
      'packageName': packageName,
      'version': version,
      'buildNumber': buildNumber,
      'buildSignature': buildSignature,
      'installerStore': installerStore,
    };
  }
}

/// App 包信息管理器
///
/// 封装 [PackageInfo]（package_info_plus），提供统一的 App 包信息获取接口。
///
/// 使用方式：
/// ```dart
/// // 预初始化（可选，推荐在 App 启动时调用）
/// await FlPackageInfoManager.initInfo();
///
/// // 获取信息
/// final info = await FlPackageInfoManager.getPackageInfo();
/// print(info.version); // "1.2.3"
/// ```
class FlPackageInfoManager {
  FlPackageInfoManager._();

  static FlAppPackageInfo? _packageInfo;

  static FlAppPackageInfo? get packageInfo => _packageInfo;

  /// 获取缓存的包信息，未缓存时自动拉取。
  static Future<FlAppPackageInfo> getPackageInfo() async {
    _packageInfo ??= await _fetchPackageInfo();
    return _packageInfo!;
  }

  /// 预初始化包信息缓存。使用前无需手动调用，[getPackageInfo] 会自动触发。
  static Future<void> initInfo() async {
    _packageInfo ??= await _fetchPackageInfo();
  }

  /// 从 [package_info_plus] 拉取原生包信息
  static Future<FlAppPackageInfo> _fetchPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    return FlAppPackageInfo(
      appName: info.appName,
      packageName: info.packageName,
      version: info.version,
      buildNumber: info.buildNumber,
      buildSignature: info.buildSignature,
      installerStore: info.installerStore ?? '',
    );
  }
}
