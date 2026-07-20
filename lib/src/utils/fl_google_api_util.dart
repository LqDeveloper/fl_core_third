import 'package:google_api_availability/google_api_availability.dart';

/// 结果封装，包含 Google 服务的可用性状态和人类可读的描述。
class FlGoogleApiStatus {
  /// Google Play Services 的原始状态
  final GooglePlayServicesAvailability availability;

  /// 是否为 Android 平台（iOS 始终返回 notAvailableOnPlatform）
  final bool isAndroid;

  /// 构造方法
  const FlGoogleApiStatus({
    required this.availability,
    required this.isAndroid,
  });

  /// Google 服务是否已安装且处于启用状态。
  ///
  /// 返回 `true` 当：
  /// - [GooglePlayServicesAvailability.success] —— 已安装且正常
  /// - [GooglePlayServicesAvailability.serviceUpdating] —— 正在更新，更新完成后可用
  /// - [GooglePlayServicesAvailability.serviceVersionUpdateRequired] —— 版本过旧但已安装
  ///
  /// 返回 `false` 当：
  /// - [GooglePlayServicesAvailability.serviceMissing] —— 未安装
  /// - [GooglePlayServicesAvailability.serviceDisabled] —— 已禁用
  /// - [GooglePlayServicesAvailability.serviceInvalid] —— 版本不合法
  /// - [GooglePlayServicesAvailability.notAvailableOnPlatform] —— 非 Android 平台
  /// - [GooglePlayServicesAvailability.unknown] —— 状态未知
  bool get isEnabled {
    switch (availability) {
      case GooglePlayServicesAvailability.success:
      case GooglePlayServicesAvailability.serviceUpdating:
      case GooglePlayServicesAvailability.serviceVersionUpdateRequired:
        return true;
      case GooglePlayServicesAvailability.serviceMissing:
      case GooglePlayServicesAvailability.serviceDisabled:
      case GooglePlayServicesAvailability.serviceInvalid:
      case GooglePlayServicesAvailability.notAvailableOnPlatform:
      case GooglePlayServicesAvailability.unknown:
        return false;
    }
    return false;
  }

  /// Google 服务是否立即可用（处于 [success] 状态）。
  ///
  /// 与 [isEnabled] 的区别：
  /// - [isEnabled] 容忍更新中、版本过旧等场景；
  /// - [isUsable] 只认 [success] —— 调用方可以立即依赖 Google API。
  bool get isUsable => availability == GooglePlayServicesAvailability.success;

  /// 用户能否通过操作解决当前问题。
  ///
  /// 例如：版本过旧时提示用户更新、已禁用时提示用户启用等。
  /// 底层委托给 [GoogleApiAvailability.isUserResolvable]。
  bool get isUserResolvable =>
      availability != GooglePlayServicesAvailability.success &&
      availability != GooglePlayServicesAvailability.notAvailableOnPlatform &&
      availability != GooglePlayServicesAvailability.unknown;

  /// 人类可读的中文描述。
  String get description {
    if (!isAndroid) {
      return 'Google Play Services 仅支持 Android 平台';
    }
    switch (availability) {
      case GooglePlayServicesAvailability.success:
        return 'Google Play Services 已安装且可用';
      case GooglePlayServicesAvailability.serviceMissing:
        return '设备上未安装 Google Play Services';
      case GooglePlayServicesAvailability.serviceUpdating:
        return 'Google Play Services 正在更新中';
      case GooglePlayServicesAvailability.serviceVersionUpdateRequired:
        return 'Google Play Services 版本过旧，需要更新';
      case GooglePlayServicesAvailability.serviceDisabled:
        return 'Google Play Services 已被禁用';
      case GooglePlayServicesAvailability.serviceInvalid:
        return 'Google Play Services 版本不合法';
      case GooglePlayServicesAvailability.notAvailableOnPlatform:
        return 'Google Play Services 不适用于此平台';
      case GooglePlayServicesAvailability.unknown:
        return '无法确定 Google Play Services 状态';
    }
    return '未知状态';
  }

  @override
  String toString() =>
      'GoogleApiStatus(availability: $availability, isAndroid: $isAndroid, '
      'enabled: $isEnabled, usable: $isUsable)';
}

/// Google 服务可用性工具类。
///
/// 封装 [google_api_availability] 插件的常用检查逻辑，提供：
/// - 检测 Google Play Services 是否已安装并启用
/// - 检测 Google Play Services 是否立即可用
/// - 获取详细状态与中文描述
/// - 尝试修复（弹出系统对话框 / 通知引导用户操作）
///
/// 使用示例：
/// ```dart
/// final status = await GoogleApiUtil.checkAvailability();
/// if (!status.isUsable) {
///   print(status.description);
///   // 尝试引导用户修复
///   await GoogleApiUtil.tryResolve(status);
/// }
/// ```
class FlGoogleApiUtil {
  FlGoogleApiUtil._();

  /// 检查 Google Play Services 的可用性。
  ///
  /// [showDialogIfNecessary] —— 当状态不为 [success] 时是否立即弹出系统修复对话框。
  /// 默认为 `false`，调用方可以先获取状态再决定如何处理。
  ///
  /// 返回 [GoogleApiStatus] 包含详细的可用性信息和平台标识。
  static Future<FlGoogleApiStatus> checkAvailability({
    bool showDialogIfNecessary = false,
  }) async {
    try {
      final availability = await GoogleApiAvailability.instance
          .checkGooglePlayServicesAvailability(showDialogIfNecessary);
      return FlGoogleApiStatus(availability: availability, isAndroid: true);
    } on UnsupportedError {
      // 非 Android 平台（iOS / macOS / Web 等）
      return const FlGoogleApiStatus(
        availability: GooglePlayServicesAvailability.notAvailableOnPlatform,
        isAndroid: false,
      );
    }
  }

  /// 快速判断 Google Play Services 是否已启用（是 [isEnabled] 的便利方法）。
  ///
  /// 返回 `true` 表示服务已安装且处于可工作状态（含更新中、版本过旧等容忍场景）。
  static Future<bool> isEnabled() async {
    final status = await checkAvailability();
    return status.isEnabled;
  }

  /// 快速判断 Google Play Services 是否立即可用（是 [isUsable] 的便利方法）。
  ///
  /// 返回 `true` 表示服务处于 [success] 状态，可立即调用 Google API。
  static Future<bool> isUsable() async {
    final status = await checkAvailability();
    return status.isUsable;
  }

  /// 获取人类可读的中文状态描述。
  static Future<String> getStatusDescription() async {
    final status = await checkAvailability();
    return status.description;
  }

  /// 尝试修复 Google Play Services 的问题，引导用户操作。
  ///
  /// 根据状态不同采取不同策略：
  /// - [serviceMissing] / [serviceDisabled] —— 弹出系统修复对话框
  /// - [serviceVersionUpdateRequired] —— 弹出系统更新对话框
  /// - [serviceUpdating] —— 显示通知（不弹对话框，适合后台任务）
  /// - 其他状态 —— 返回 `false`，不做任何操作
  ///
  /// 返回 `true` 表示已尝试修复引导（不保证用户一定操作）。
  static Future<bool> tryResolve(FlGoogleApiStatus status) async {
    if (!status.isAndroid || status.isUsable) {
      return false;
    }
    try {
      switch (status.availability) {
        case GooglePlayServicesAvailability.serviceMissing:
        case GooglePlayServicesAvailability.serviceDisabled:
        case GooglePlayServicesAvailability.serviceVersionUpdateRequired:
          // 弹系统对话框引导用户操作
          return await GoogleApiAvailability.instance.showErrorDialogFragment();
        case GooglePlayServicesAvailability.serviceUpdating:
          // 后台通知提示（不弹对话框）
          await GoogleApiAvailability.instance.showErrorNotification();
          return true;
        case GooglePlayServicesAvailability.serviceInvalid:
        case GooglePlayServicesAvailability.success:
        case GooglePlayServicesAvailability.notAvailableOnPlatform:
        case GooglePlayServicesAvailability.unknown:
          return false;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// 尝试使 Google Play Services 可用（阻塞直到用户完成操作或关闭对话框）。
  ///
  /// 此方法会弹出系统对话框引导用户修复问题，并等待用户操作完成。
  /// 如果成功（不抛异常），则 Play Services 已可用。
  /// 适用于启动时的阻塞式引导流程。
  static Future<bool> makeAvailable() async {
    try {
      await GoogleApiAvailability.instance.makeGooglePlayServicesAvailable();
      return true;
    } on UnsupportedError {
      return false;
    } catch (_) {
      return false;
    }
  }
}
