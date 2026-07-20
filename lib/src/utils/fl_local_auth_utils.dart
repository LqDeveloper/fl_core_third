import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

/// 生物识别认证工具类
///
/// 封装 [local_auth] 包，提供统一的生物识别认证接口（指纹 / 面部 / 虹膜），
/// 覆盖 Android 和 iOS 双端。
///
/// ## Android 配置
///
/// `android/app/src/main/AndroidManifest.xml`：
/// ```xml
/// <uses-permission android:name="android.permission.USE_BIOMETRIC" />
/// ```
///
/// ## iOS 配置
///
/// `ios/Runner/Info.plist`：
/// ```xml
/// <key>NSFaceIDUsageDescription</key>
/// <string>此应用使用面部识别进行安全认证</string>
/// ```
///
/// 使用方式：
/// ```dart
/// final result = await FlLocalAuthUtils.authenticate(
///   localizedReason: '请验证您的身份',
/// );
/// if (result.isSuccess) { /* 认证成功 */ }
/// ```
class FlLocalAuthUtils {
  FlLocalAuthUtils._();

  static final LocalAuthentication _localAuth = LocalAuthentication();

  /// 设备是否支持生物识别。
  static Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.isDeviceSupported();
    } catch (e) {
      debugPrint('isDeviceSupported error: $e');
      return false;
    }
  }

  /// 是否有可用的生物识别方法（已录入指纹/面部等）。
  static Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      debugPrint('canCheckBiometrics error: $e');
      return false;
    }
  }

  /// 获取设备上已录入的生物识别类型列表。
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      debugPrint('getAvailableBiometrics error: $e');
      return [];
    }
  }

  /// 获取设备上已录入的生物识别类型（中文描述）。
  static Future<List<String>> getAvailableBiometricsText() async {
    try {
      final types = await _localAuth.getAvailableBiometrics();
      return types.map(_biometricTypeToChinese).toList();
    } catch (e) {
      debugPrint('getAvailableBiometricsText error: $e');
      return [];
    }
  }

  /// 将 [BiometricType] 映射为中文描述。
  static String _biometricTypeToChinese(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return '面部识别';
      case BiometricType.fingerprint:
        return '指纹识别';
      case BiometricType.iris:
        return '虹膜识别';
      case BiometricType.weak:
        return '弱生物识别';
      case BiometricType.strong:
        return '强生物识别';
    }
  }

  /// 执行生物识别认证。
  ///
  /// 参数兼容 [local_auth] 3.x API。返回 [FlAuthResult] 封装认证结果。
  ///
  /// ```dart
  /// final result = await FlLocalAuthUtils.authenticate(
  ///   localizedReason: '请验证身份以访问敏感信息',
  ///   biometricOnly: true,
  /// );
  /// ```
  /// 默认认证提示文案，与 [local_auth] 3.x 内置默认值一致。
  static const _kDefaultAuthMessages = <AuthMessages>[
    IOSAuthMessages(),
    AndroidAuthMessages(),
  ];

  static Future<FlAuthResult> authenticate({
    required String localizedReason,
    Iterable<AuthMessages> authMessages = _kDefaultAuthMessages,
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) async {
    try {
      if (!await isDeviceSupported()) {
        return FlAuthResult.failure(
          message: '设备不支持生物识别',
          errorType: FlAuthErrorType.notSupported,
        );
      }

      if (!await canCheckBiometrics()) {
        return FlAuthResult.failure(
          message: '生物识别不可用，请确认已设置生物识别',
          errorType: FlAuthErrorType.notAvailable,
        );
      }

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: localizedReason,
        authMessages: authMessages,
        biometricOnly: biometricOnly,
        sensitiveTransaction: sensitiveTransaction,
        persistAcrossBackgrounding: persistAcrossBackgrounding,
      );

      if (didAuthenticate) {
        return FlAuthResult.success();
      }
      return FlAuthResult.failure(
        message: '认证被用户取消',
        errorType: FlAuthErrorType.userCancel,
      );
    } on PlatformException catch (e) {
      return _handlePlatformException(e);
    } catch (e) {
      return FlAuthResult.failure(
        message: '认证过程中发生未知错误: $e',
        errorType: FlAuthErrorType.unknown,
      );
    }
  }

  /// 快速认证：仅返回成功/失败。
  ///
  /// ```dart
  /// final ok = await FlLocalAuthUtils.quickAuth('请验证身份');
  /// ```
  static Future<bool> quickAuth([String reason = '请验证您的身份']) async {
    final result = await authenticate(localizedReason: reason);
    return result.isSuccess;
  }

  /// 获取设备生物识别能力摘要。
  static Future<FlBiometricCapability> getCapability() async {
    final isSupported = await isDeviceSupported();
    final canCheck = await canCheckBiometrics();
    final availableTypes = await getAvailableBiometrics();
    return FlBiometricCapability(
      isSupported: isSupported,
      canCheck: canCheck,
      availableTypes: availableTypes,
    );
  }

  /// 综合判断是否可以进行生物识别认证。
  static Future<bool> canAuthenticate() async {
    try {
      final isSupported = await isDeviceSupported();
      final canCheck = await canCheckBiometrics();
      final availableTypes = await getAvailableBiometrics();
      return isSupported && canCheck && availableTypes.isNotEmpty;
    } catch (e) {
      debugPrint('canAuthenticate error: $e');
      return false;
    }
  }

  /// 取消正在进行的认证流程。
  static Future<bool> stopAuthentication() async {
    try {
      return await _localAuth.stopAuthentication();
    } catch (e) {
      debugPrint('stopAuthentication error: $e');
      return false;
    }
  }

  /// 处理 [PlatformException] 并映射为中文错误信息。
  static FlAuthResult _handlePlatformException(PlatformException e) {
    switch (e.code) {
      case 'NotAvailable':
        return FlAuthResult.failure(
          message: '生物识别不可用',
          errorType: FlAuthErrorType.notAvailable,
        );
      case 'NotEnrolled':
        return FlAuthResult.failure(
          message: '未设置生物识别，请先在系统设置中添加指纹或面部识别',
          errorType: FlAuthErrorType.notEnrolled,
        );
      case 'LockedOut':
        return FlAuthResult.failure(
          message: '生物识别已被锁定，请稍后重试或使用其他方式解锁',
          errorType: FlAuthErrorType.lockedOut,
        );
      case 'PermanentlyLockedOut':
        return FlAuthResult.failure(
          message: '生物识别已被永久锁定，请使用密码解锁设备',
          errorType: FlAuthErrorType.permanentlyLockedOut,
        );
      case 'BiometricOnlyNotSupported':
        return FlAuthResult.failure(
          message: '不支持仅生物识别模式',
          errorType: FlAuthErrorType.biometricOnlyNotSupported,
        );
      case 'UserCancel':
        return FlAuthResult.failure(
          message: '用户取消认证',
          errorType: FlAuthErrorType.userCancel,
        );
      case 'UserFallback':
        return FlAuthResult.failure(
          message: '用户选择使用备用认证方式',
          errorType: FlAuthErrorType.userFallback,
        );
      case 'SystemCancel':
        return FlAuthResult.failure(
          message: '系统取消认证',
          errorType: FlAuthErrorType.systemCancel,
        );
      case 'InvalidContext':
        return FlAuthResult.failure(
          message: '认证上下文无效',
          errorType: FlAuthErrorType.invalidContext,
        );
      default:
        return FlAuthResult.failure(
          message: '认证失败: ${e.message ?? e.code}',
          errorType: FlAuthErrorType.unknown,
        );
    }
  }
}

/// 认证结果。
class FlAuthResult {
  /// 是否认证成功。
  final bool isSuccess;

  /// 错误消息（认证失败时提供）。
  final String? message;

  /// 错误类型（认证失败时提供）。
  final FlAuthErrorType? errorType;

  const FlAuthResult._({required this.isSuccess, this.message, this.errorType});

  /// 构造认证成功结果。
  factory FlAuthResult.success() => const FlAuthResult._(isSuccess: true);

  /// 构造认证失败结果，需提供 [message] 和 [errorType]。
  factory FlAuthResult.failure({
    required String message,
    required FlAuthErrorType errorType,
  }) {
    return FlAuthResult._(
      isSuccess: false,
      message: message,
      errorType: errorType,
    );
  }

  bool get isFailure => !isSuccess;

  @override
  String toString() => isSuccess
      ? 'FlAuthResult(success: true)'
      : 'FlAuthResult(success: false, message: $message, errorType: $errorType)';
}

/// 认证错误类型。
enum FlAuthErrorType {
  notSupported,
  notAvailable,
  notEnrolled,
  lockedOut,
  permanentlyLockedOut,
  biometricOnlyNotSupported,
  userCancel,
  userFallback,
  systemCancel,
  invalidContext,
  unknown,
}

/// 生物识别能力摘要。
class FlBiometricCapability {
  /// 设备是否支持生物识别。
  final bool isSupported;

  /// 是否可以检查生物识别。
  final bool canCheck;

  /// 已录入的生物识别类型。
  final List<BiometricType> availableTypes;

  const FlBiometricCapability({
    required this.isSupported,
    required this.canCheck,
    required this.availableTypes,
  });

  bool get supportsFingerprint =>
      availableTypes.contains(BiometricType.fingerprint);

  bool get supportsFace => availableTypes.contains(BiometricType.face);

  bool get supportsIris => availableTypes.contains(BiometricType.iris);

  /// 是否有任何可用的生物识别方式。
  bool get hasAnyBiometric =>
      isSupported && canCheck && availableTypes.isNotEmpty;

  /// 已录入类型的可读描述。
  String get typesDescription {
    if (availableTypes.isEmpty) return '无可用的生物识别类型';
    return availableTypes
        .map((t) {
          switch (t) {
            case BiometricType.face:
              return '面部识别';
            case BiometricType.fingerprint:
              return '指纹识别';
            case BiometricType.iris:
              return '虹膜识别';
            case BiometricType.weak:
              return '弱生物识别';
            case BiometricType.strong:
              return '强生物识别';
          }
        })
        .join('、');
  }

  @override
  String toString() {
    return 'FlBiometricCapability('
        'isSupported: $isSupported, '
        'canCheck: $canCheck, '
        'availableTypes: $typesDescription'
        ')';
  }
}
