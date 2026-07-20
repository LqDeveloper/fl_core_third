import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

/// 相机和相册工具类
///
/// 用于处理相机和相册权限的检查和请求，以及从相册和相机获取图片/视频资源
///
/// ## ⚠️ 原生平台权限配置要求
///
/// 本工具类依赖 [permission_handler] 和 [image_picker] 两个包，
/// 宿主 App 必须在原生项目中配置以下权限声明：
///
/// ---
/// ### iOS — `ios/Runner/Info.plist`
///
/// 在 `<dict>` 中添加以下键值对：
///
/// ```xml
/// <!-- 相机权限（拍照/录像）— image_picker 调用 UIImagePickerController 必需 -->
/// <key>NSCameraUsageDescription</key>
/// <string>需要使用相机拍照或录制视频</string>
///
/// <!-- 相册读取权限（从相册选取图片/视频）— image_picker 调用 UIImagePickerController 必需 -->
/// <key>NSPhotoLibraryUsageDescription</key>
/// <string>需要访问相册以选择图片或视频</string>
///
/// <!-- 相册写入权限（仅保存，不读取）— 若 App 需保存图片到相册则需此键 -->
/// <!-- 注意：iOS 14+ 用户可授予"仅添加"权限，此时 Permission.photos 返回 denied，
///      但 Permission.photosAddOnly 返回 granted。如果 App 只需保存而不需读取，
///      可结合判断 Permission.photosAddOnly -->
/// <key>NSPhotoLibraryAddUsageDescription</key>
/// <string>需要保存图片到相册</string>
///
/// <!-- ⚠️ 麦克风权限（录制视频时可选）— pickVideo 使用相机录制时若需音频则需此键 -->
/// <key>NSMicrophoneUsageDescription</key>
/// <string>需要麦克风权限以录制带声音的视频</string>
/// ```
///
/// ---
/// ### Android — `android/app/src/main/AndroidManifest.xml`
///
/// 在 `<manifest>` 中添加以下权限声明：
///
/// ```xml
/// <!-- 相机权限 — image_picker 使用 MediaStore.ACTION_IMAGE_CAPTURE 必需 -->
/// <uses-permission android:name="android.permission.CAMERA" />
///
/// <!-- Android 12 及以下：读取外部存储（相册选取图片/视频）
///      image_picker 使用 ACTION_GET_CONTENT / ACTION_PICK 时通常不要求此权限，
///      但如果 App 从 file:// URI 读取文件字节，则需要。按需添加。 -->
/// <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
///     android:maxSdkVersion="32" />
///
/// <!-- Android 13 (API 33) 及以上：细粒度媒体权限
///      — READ_MEDIA_IMAGES：读取图片
///      — READ_MEDIA_VIDEO：读取视频
///      permission_handler 的 Permission.photos 在 API 33+ 映射到此权限 -->
/// <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
/// <uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />
///
/// <!-- ⚠️ Android 不会显示 READ_MEDIA_IMAGES / READ_EXTERNAL_STORAGE 权限弹窗！
///      因为 image_picker 使用的是系统 Intent（ACTION_IMAGE_CAPTURE 等），
///      由系统进程处理文件访问，所以权限弹窗只会在调用 Permission.camera.request()
///      时出现（相机权限），请确保 CAMERA 权限已声明。 -->
/// ```
///
/// ---
/// ### ⚠️ 重要说明
///
/// 1. **`image_picker` 在 Android 上通常不需要存储权限**
///    因为它通过 `ActivityResultContract` 调用系统选择器/相机 Intent，
///    由系统进程直接处理文件访问。但从 Android 13 起若要使用
///    `Permission.photos`（即 `READ_MEDIA_IMAGES`），仍需声明。
///
/// 2. **`permission_handler` 在 Android 上的权限映射**
///    - `Permission.camera` → `android.permission.CAMERA`
///    - `Permission.photos`（API 33+）→ `READ_MEDIA_IMAGES` + `READ_MEDIA_VIDEO`
///    - `Permission.storage`（API 32-）→ `READ_EXTERNAL_STORAGE` + `WRITE_EXTERNAL_STORAGE`
///
/// 3. **此 package 为 Flutter 库，不自带原生配置**
///    以上配置需在 **宿主 App**（使用此 package 的 Flutter 项目）的原生目录中完成。
///
class FlCameraPhotoUtils {
  /// 私有构造函数，防止实例化
  FlCameraPhotoUtils._();

  /// 图片选择器实例
  static final ImagePicker _picker = ImagePicker();

  /// 检查相机权限状态
  ///
  /// 返回权限状态：
  /// - [PermissionStatus.granted]: 已授权
  /// - [PermissionStatus.denied]: 被拒绝
  /// - [PermissionStatus.permanentlyDenied]: 永久拒绝
  /// - [PermissionStatus.restricted]: 受限制
  /// - [PermissionStatus.limited]: 有限权限
  /// - [PermissionStatus.provisional]: 临时权限
  static Future<PermissionStatus> checkCameraPermission() async {
    return await Permission.camera.status;
  }

  /// 检查相册权限状态
  ///
  /// 返回权限状态：
  /// - [PermissionStatus.granted]: 已授权
  /// - [PermissionStatus.denied]: 被拒绝
  /// - [PermissionStatus.permanentlyDenied]: 永久拒绝
  /// - [PermissionStatus.restricted]: 受限制
  /// - [PermissionStatus.limited]: 有限权限
  /// - [PermissionStatus.provisional]: 临时权限
  static Future<PermissionStatus> checkPhotosPermission() async {
    return await Permission.photos.status;
  }

  /// 请求相机权限
  ///
  /// 返回权限状态：
  /// - [PermissionStatus.granted]: 已授权
  /// - [PermissionStatus.denied]: 被拒绝
  /// - [PermissionStatus.permanentlyDenied]: 永久拒绝
  /// - [PermissionStatus.restricted]: 受限制
  /// - [PermissionStatus.limited]: 有限权限
  /// - [PermissionStatus.provisional]: 临时权限
  static Future<PermissionStatus> requestCameraPermission() async {
    return await Permission.camera.request();
  }

  /// 请求相册权限
  ///
  /// 返回权限状态：
  /// - [PermissionStatus.granted]: 已授权
  /// - [PermissionStatus.denied]: 被拒绝
  /// - [PermissionStatus.permanentlyDenied]: 永久拒绝
  /// - [PermissionStatus.restricted]: 受限制
  /// - [PermissionStatus.limited]: 有限权限
  /// - [PermissionStatus.provisional]: 临时权限
  static Future<PermissionStatus> requestPhotosPermission() async {
    return await Permission.photos.request();
  }

  /// 检查 iOS 相册"仅添加"权限状态（iOS 14+）
  ///
  /// 用户在 iOS 14+ 可以选择授予"仅添加"权限（不读取已有照片，只保存新照片）。
  /// 此权限与 [checkPhotosPermission] 不同，后者需要读写权限。
  /// 在 Android 上此方法始终返回 [PermissionStatus.denied]。
  static Future<PermissionStatus> checkPhotosAddOnlyPermission() async {
    return await Permission.photosAddOnly.status;
  }

  /// 请求 iOS 相册"仅添加"权限（iOS 14+）
  ///
  /// 参见 [checkPhotosAddOnlyPermission]。
  /// 在 Android 上此方法始终返回 [PermissionStatus.denied]。
  static Future<PermissionStatus> requestPhotosAddOnlyPermission() async {
    return await Permission.photosAddOnly.request();
  }

  /// 检查并请求相机权限
  ///
  /// 如果权限未授权，会自动请求权限
  /// 返回 true 表示最终获得授权，false 表示未获得授权
  static Future<bool> checkAndRequestCameraPermission() async {
    final status = await checkCameraPermission();

    if (status.isGranted) {
      return true;
    }

    if (status.isPermanentlyDenied) {
      return false;
    }

    final requestStatus = await requestCameraPermission();
    return requestStatus.isGranted;
  }

  /// 检查并请求相册权限
  ///
  /// 如果权限未授权，会自动请求权限
  /// 返回 true 表示最终获得授权，false 表示未获得授权
  static Future<bool> checkAndRequestPhotosPermission() async {
    final status = await checkPhotosPermission();

    if (status.isGranted) {
      return true;
    }

    if (status.isPermanentlyDenied) {
      return false;
    }

    final requestStatus = await requestPhotosPermission();
    return requestStatus.isGranted;
  }

  /// 获取权限状态描述
  ///
  /// 将权限状态转换为中文描述
  static String getPermissionStatusDescription(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return '已授权';
      case PermissionStatus.denied:
        return '被拒绝';
      case PermissionStatus.permanentlyDenied:
        return '永久拒绝';
      case PermissionStatus.restricted:
        return '受限制';
      case PermissionStatus.limited:
        return '有限权限';
      case PermissionStatus.provisional:
        return '临时权限';
    }
  }

  /// 打开系统设置页面
  ///
  /// 当权限被永久拒绝（[PermissionStatus.permanentlyDenied]）时，
  /// 调用此方法引导用户手动前往系统设置开启权限。
  ///
  /// 示例：
  /// ```dart
  /// final hasPermission = await CameraPhotoUtils.checkAndRequestCameraPermission();
  /// if (!hasPermission) {
  ///   await CameraPhotoUtils.openAppSettings();
  /// }
  /// ```
  static Future<void> openAppSettings() async {
    await AppSettings.openAppSettings();
  }

  /// 检查当前平台是否支持相机功能
  ///
  /// 用于在调用 [pickImageFromCamera] 或 [pickVideoFromCamera] 前做平台检测。
  /// - Android / iOS 真机：通常支持
  /// - iOS 模拟器：没有物理摄像头，image_picker 调用会失败
  /// - Web / 桌面：image_picker 的 camera source 不原生支持
  ///
  /// 返回 true 表示平台可能支持相机。
  static bool isCameraAvailable() {
    try {
      // image_picker 的相机功能仅支持 Android 和 iOS
      return Platform.isAndroid || Platform.isIOS;
    } catch (_) {
      return false;
    }
  }

  /// 从相机获取图片
  ///
  /// 参数：
  /// - [imageQuality] - 图片质量，范围 0-100，默认 80
  /// - [maxWidth] - 最大宽度，可选
  /// - [maxHeight] - 最大高度，可选
  /// - [preferredCameraDevice] - 首选相机设备，默认前置相机
  ///
  /// 返回：
  /// - [XFile?] - 选择的图片文件，如果用户取消则返回 null
  ///
  /// 示例：
  /// ```dart
  /// final image = await CameraPhotoUtils.pickImageFromCamera();
  /// if (image != null) {
  ///   // 处理图片
  ///   print('图片路径: ${image.path}');
  /// }
  /// ```
  static Future<XFile?> pickImageFromCamera({
    int imageQuality = 80,
    double? maxWidth,
    double? maxHeight,
    CameraDevice preferredCameraDevice = CameraDevice.front,
  }) async {
    // 检查平台是否支持相机
    if (!isCameraAvailable()) {
      throw FlCameraPhotoException.cameraPermissionDenied();
    }

    // 检查相机权限
    final hasPermission = await checkAndRequestCameraPermission();
    if (!hasPermission) {
      throw FlCameraPhotoException.cameraPermissionDenied();
    }

    try {
      return await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: imageQuality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        preferredCameraDevice: preferredCameraDevice,
      );
    } catch (e) {
      if (e is FlCameraPhotoException) {
        rethrow;
      }
      throw FlCameraPhotoException.cameraImagePickFailed(
        e is Exception ? e : Exception('pickImageFromCamera: $e'),
      );
    }
  }

  /// 从相册获取图片
  ///
  /// 参数：
  /// - [imageQuality] - 图片质量，范围 0-100，默认 80
  /// - [maxWidth] - 最大宽度，可选
  /// - [maxHeight] - 最大高度，可选
  ///
  /// 返回：
  /// - [XFile?] - 选择的图片文件，如果用户取消则返回 null
  ///
  /// 示例：
  /// ```dart
  /// final image = await CameraPhotoUtils.pickImageFromGallery();
  /// if (image != null) {
  ///   // 处理图片
  ///   print('图片路径: ${image.path}');
  /// }
  /// ```
  static Future<XFile?> pickImageFromGallery({
    int imageQuality = 80,
    double? maxWidth,
    double? maxHeight,
  }) async {
    // 检查相册权限
    final hasPermission = await checkAndRequestPhotosPermission();
    if (!hasPermission) {
      throw FlCameraPhotoException.photosPermissionDenied();
    }

    try {
      return await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: imageQuality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );
    } catch (e) {
      throw FlCameraPhotoException.galleryImagePickFailed(
        e is Exception ? e : Exception('pickImageFromGallery: $e'),
      );
    }
  }

  /// 从相机获取视频
  ///
  /// 参数：
  /// - [maxDuration] - 最大录制时长（秒），默认 60 秒
  /// - [preferredCameraDevice] - 首选相机设备，默认后置相机
  ///
  /// 返回：
  /// - [XFile?] - 录制的视频文件，如果用户取消则返回 null
  ///
  /// 示例：
  /// ```dart
  /// final video = await CameraPhotoUtils.pickVideoFromCamera();
  /// if (video != null) {
  ///   // 处理视频
  ///   print('视频路径: ${video.path}');
  /// }
  /// ```
  static Future<XFile?> pickVideoFromCamera({
    Duration maxDuration = const Duration(seconds: 60),
    CameraDevice preferredCameraDevice = CameraDevice.rear,
  }) async {
    // 检查平台是否支持相机
    if (!isCameraAvailable()) {
      throw FlCameraPhotoException.cameraPermissionDenied();
    }

    // 检查相机权限
    final hasPermission = await checkAndRequestCameraPermission();
    if (!hasPermission) {
      throw FlCameraPhotoException.cameraPermissionDenied();
    }

    try {
      return await _picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: maxDuration,
        preferredCameraDevice: preferredCameraDevice,
      );
    } catch (e) {
      throw FlCameraPhotoException.cameraVideoPickFailed(
        e is Exception ? e : Exception('pickVideoFromCamera: $e'),
      );
    }
  }

  /// 从相册获取视频
  ///
  /// 参数：
  /// - [maxDuration] - 最大视频时长（秒），默认 60 秒
  ///
  /// 返回：
  /// - [XFile?] - 选择的视频文件，如果用户取消则返回 null
  ///
  /// 示例：
  /// ```dart
  /// final video = await CameraPhotoUtils.pickVideoFromGallery();
  /// if (video != null) {
  ///   // 处理视频
  ///   print('视频路径: ${video.path}');
  /// }
  /// ```
  static Future<XFile?> pickVideoFromGallery({
    Duration maxDuration = const Duration(seconds: 60),
  }) async {
    // 检查相册权限
    final hasPermission = await checkAndRequestPhotosPermission();
    if (!hasPermission) {
      throw FlCameraPhotoException.photosPermissionDenied();
    }

    try {
      return await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: maxDuration,
      );
    } catch (e) {
      throw FlCameraPhotoException.galleryVideoPickFailed(
        e is Exception ? e : Exception('pickVideoFromGallery: $e'),
      );
    }
  }

  /// 从相册获取多张图片
  ///
  /// 参数：
  /// - [imageQuality] - 图片质量，范围 0-100，默认 80
  /// - [maxWidth] - 最大宽度，可选
  /// - [maxHeight] - 最大高度，可选
  ///
  /// 返回：
  /// - [List<XFile>] - 选择的图片文件列表
  ///
  /// 示例：
  /// ```dart
  /// final images = await CameraPhotoUtils.pickMultipleImages();
  /// for (final image in images) {
  ///   print('图片路径: ${image.path}');
  /// }
  /// ```
  static Future<List<XFile>> pickMultipleImages({
    int imageQuality = 80,
    double? maxWidth,
    double? maxHeight,
    int? limit,
  }) async {
    // 检查相册权限
    final hasPermission = await checkAndRequestPhotosPermission();
    if (!hasPermission) {
      throw FlCameraPhotoException.photosPermissionDenied();
    }

    try {
      return await _picker.pickMultiImage(
        imageQuality: imageQuality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        limit: limit,
      );
    } catch (e) {
      throw FlCameraPhotoException.multipleImagesPickFailed(
        e is Exception ? e : Exception('pickMultipleImages: $e'),
      );
    }
  }

  /// 将 XFile 转换为 File
  ///
  /// 参数：
  /// - [xFile] - XFile 对象
  ///
  /// 返回：
  /// - [File] - File 对象
  ///
  /// 示例：
  /// ```dart
  /// final xFile = await CameraPhotoUtils.pickImageFromCamera();
  /// if (xFile != null) {
  ///   final file = CameraPhotoUtils.xFileToFile(xFile);
  ///   // 使用 File 对象
  /// }
  /// ```
  static File xFileToFile(XFile xFile) {
    return File(xFile.path);
  }

  /// 获取文件大小（字节）
  ///
  /// 参数：
  /// - [xFile] - XFile 对象
  ///
  /// 返回：
  /// - [Future<int>] - 文件大小（字节）
  ///
  /// 示例：
  /// ```dart
  /// final xFile = await CameraPhotoUtils.pickImageFromCamera();
  /// if (xFile != null) {
  ///   final size = await CameraPhotoUtils.getFileSize(xFile);
  ///   print('文件大小: ${size} 字节');
  /// }
  /// ```
  static Future<int> getFileSize(XFile xFile) async {
    try {
      final file = File(xFile.path);
      return await file.length();
    } catch (e) {
      throw FlCameraPhotoException.fileOperationFailed(
        '获取文件大小',
        e is Exception ? e : Exception('getFileSize: $e'),
      );
    }
  }

  /// 字节单位常量
  static const int _bytesInKB = 1024;
  static const int _bytesInMB = 1024 * 1024;
  static const int _bytesInGB = 1024 * 1024 * 1024;
  static const int _bytesInTB = 1024 * 1024 * 1024 * 1024;

  /// 格式化字节数为可读字符串
  ///
  /// 参数：
  /// - [bytes] - 文件大小（字节数）
  ///
  /// 返回：
  /// - [String] - 可读格式，会根据大小自动选择 B / KB / MB / GB / TB
  ///
  /// 示例：
  /// ```dart
  /// print(CameraPhotoUtils.formatFileSize(1024));       // 1.0 KB
  /// print(CameraPhotoUtils.formatFileSize(1536));       // 1.5 KB
  /// print(CameraPhotoUtils.formatFileSize(1048576));    // 1.0 MB
  /// print(CameraPhotoUtils.formatFileSize(0));          // 0 B
  /// ```
  static String formatFileSize(int bytes) {
    if (bytes < 0) return '0 B';

    final double value;
    final String unit;

    if (bytes < _bytesInKB) {
      return '$bytes B';
    } else if (bytes < _bytesInMB) {
      value = bytes / _bytesInKB;
      unit = 'KB';
    } else if (bytes < _bytesInGB) {
      value = bytes / _bytesInMB;
      unit = 'MB';
    } else if (bytes < _bytesInTB) {
      value = bytes / _bytesInGB;
      unit = 'GB';
    } else {
      value = bytes / _bytesInTB;
      unit = 'TB';
    }

    // 去除冗余小数：1.0 → 1, 1.50 → 1.5
    final formatted = value.toStringAsFixed(1);
    final trimmed = formatted.endsWith('.0')
        ? formatted.substring(0, formatted.length - 2)
        : formatted;

    return '$trimmed $unit';
  }

  /// 获取文件大小的可读格式
  ///
  /// 参数：
  /// - [xFile] - XFile 对象
  ///
  /// 返回：
  /// - [Future<String>] - 文件大小的可读格式（如：1.5 MB）
  ///
  /// 示例：
  /// ```dart
  /// final xFile = await CameraPhotoUtils.pickImageFromCamera();
  /// if (xFile != null) {
  ///   final size = await CameraPhotoUtils.getReadableFileSize(xFile);
  ///   print('文件大小: $size');
  /// }
  /// ```
  static Future<String> getReadableFileSize(XFile xFile) async {
    try {
      final bytes = await getFileSize(xFile);
      return formatFileSize(bytes);
    } catch (e) {
      throw FlCameraPhotoException.fileOperationFailed(
        '格式化文件大小',
        e is Exception ? e : Exception('getReadableFileSize: $e'),
      );
    }
  }
}

/// 相机和相册操作异常类
///
/// 定义了相机和相册操作过程中可能出现的各种异常情况
class FlCameraPhotoException implements Exception {
  /// 异常类型
  final FlCameraPhotoExceptionType type;

  /// 异常消息
  final String message;

  /// 原始异常（如果有的话）
  final Exception? originalException;

  /// 构造函数
  const FlCameraPhotoException({
    required this.type,
    required this.message,
    this.originalException,
  });

  /// 相机权限未获得异常
  factory FlCameraPhotoException.cameraPermissionDenied([
    Exception? originalException,
  ]) {
    return FlCameraPhotoException(
      type: FlCameraPhotoExceptionType.cameraPermissionDenied,
      message: '相机权限未获得，请在设置中开启相机权限',
      originalException: originalException,
    );
  }

  /// 相册权限未获得异常
  factory FlCameraPhotoException.photosPermissionDenied([
    Exception? originalException,
  ]) {
    return FlCameraPhotoException(
      type: FlCameraPhotoExceptionType.photosPermissionDenied,
      message: '相册权限未获得，请在设置中开启相册权限',
      originalException: originalException,
    );
  }

  /// 从相机获取图片失败异常
  factory FlCameraPhotoException.cameraImagePickFailed(
    Exception originalException,
  ) {
    return FlCameraPhotoException(
      type: FlCameraPhotoExceptionType.cameraImagePickFailed,
      message: '从相机获取图片失败',
      originalException: originalException,
    );
  }

  /// 从相册获取图片失败异常
  factory FlCameraPhotoException.galleryImagePickFailed(
    Exception originalException,
  ) {
    return FlCameraPhotoException(
      type: FlCameraPhotoExceptionType.galleryImagePickFailed,
      message: '从相册获取图片失败',
      originalException: originalException,
    );
  }

  /// 从相册获取多张图片失败异常
  factory FlCameraPhotoException.multipleImagesPickFailed(
    Exception originalException,
  ) {
    return FlCameraPhotoException(
      type: FlCameraPhotoExceptionType.multipleImagesPickFailed,
      message: '从相册获取多张图片失败',
      originalException: originalException,
    );
  }

  /// 从相机录制视频失败异常
  factory FlCameraPhotoException.cameraVideoPickFailed(
    Exception originalException,
  ) {
    return FlCameraPhotoException(
      type: FlCameraPhotoExceptionType.cameraVideoPickFailed,
      message: '从相机录制视频失败',
      originalException: originalException,
    );
  }

  /// 从相册获取视频失败异常
  factory FlCameraPhotoException.galleryVideoPickFailed(
    Exception originalException,
  ) {
    return FlCameraPhotoException(
      type: FlCameraPhotoExceptionType.galleryVideoPickFailed,
      message: '从相册获取视频失败',
      originalException: originalException,
    );
  }

  /// 文件操作失败异常
  factory FlCameraPhotoException.fileOperationFailed(
    String operation,
    Exception originalException,
  ) {
    return FlCameraPhotoException(
      type: FlCameraPhotoExceptionType.fileOperationFailed,
      message: '文件操作失败: $operation',
      originalException: originalException,
    );
  }

  @override
  String toString() {
    final buffer = StringBuffer();
    buffer.write('FlCameraPhotoException(');
    buffer.write('type: $type, ');
    buffer.write('message: $message');
    if (originalException != null) {
      buffer.write(', originalException: $originalException');
    }
    buffer.write(')');
    return buffer.toString();
  }

  /// 获取详细的错误信息
  String get detailedMessage {
    final buffer = StringBuffer();
    buffer.write(message);
    if (originalException != null) {
      buffer.write('\n原始错误: $originalException');
    }
    return buffer.toString();
  }

  /// 获取用户友好的错误提示
  String get userFriendlyMessage {
    switch (type) {
      case FlCameraPhotoExceptionType.cameraPermissionDenied:
        return '需要相机权限才能拍照，请在设置中开启相机权限';
      case FlCameraPhotoExceptionType.photosPermissionDenied:
        return '需要相册权限才能选择图片，请在设置中开启相册权限';
      case FlCameraPhotoExceptionType.cameraImagePickFailed:
        return '拍照失败，请重试';
      case FlCameraPhotoExceptionType.galleryImagePickFailed:
        return '选择图片失败，请重试';
      case FlCameraPhotoExceptionType.multipleImagesPickFailed:
        return '选择多张图片失败，请重试';
      case FlCameraPhotoExceptionType.cameraVideoPickFailed:
        return '录制视频失败，请重试';
      case FlCameraPhotoExceptionType.galleryVideoPickFailed:
        return '选择视频失败，请重试';
      case FlCameraPhotoExceptionType.fileOperationFailed:
        return '文件操作失败，请重试';
    }
  }
}

/// 相机和相册异常类型枚举
enum FlCameraPhotoExceptionType {
  /// 相机权限未获得
  cameraPermissionDenied,

  /// 相册权限未获得
  photosPermissionDenied,

  /// 从相机获取图片失败
  cameraImagePickFailed,

  /// 从相册获取图片失败
  galleryImagePickFailed,

  /// 从相册获取多张图片失败
  multipleImagesPickFailed,

  /// 从相机录制视频失败
  cameraVideoPickFailed,

  /// 从相册获取视频失败
  galleryVideoPickFailed,

  /// 文件操作失败
  fileOperationFailed,
}
