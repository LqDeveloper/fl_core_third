import 'package:path_provider/path_provider.dart';

/// 应用路径管理工具类
///
/// 提供应用程序常用路径的获取和管理功能，包括：
/// - 临时目录路径（缓存目录）
/// - 应用文档目录路径
///
/// 使用示例：
/// ```dart
/// // 初始化路径（通常在应用启动时调用）
/// await FlPath.initPath();
///
/// // 获取缓存目录路径
/// String? cacheDir = FlPath.cacheDir;
/// print('缓存目录: $cacheDir');
///
/// // 获取应用文档目录路径
/// String? appDocDir = FlPath.appDocDir;
/// print('文档目录: $appDocDir');
///
/// // 直接获取临时目录
/// String? tempDir = await FlPath.getTempDir();
///
/// // 直接获取应用文档目录
/// String? docDir = await FlPath.getAppDocDir();
/// ```
class FlPath {
  FlPath._();

  /// 缓存目录路径（私有变量）
  static String? _cacheDir;

  /// 获取缓存目录路径
  ///
  /// 返回：
  /// - 缓存目录的绝对路径，如果未初始化则返回 null
  ///
  /// 注意：需要先调用 [initPath] 方法进行初始化
  static String? get cacheDir => _cacheDir;

  /// 应用文档目录路径（私有变量）
  static String? _appDocDir;

  /// 获取应用文档目录路径
  ///
  /// 返回：
  /// - 应用文档目录的绝对路径，如果未初始化则返回 null
  ///
  /// 注意：需要先调用 [initPath] 方法进行初始化
  static String? get appDocDir => _appDocDir;

  /// 初始化应用路径
  ///
  /// 该方法会异步获取并缓存应用的临时目录和文档目录路径。
  /// 建议在应用启动时调用此方法。
  ///
  /// 示例：
  /// ```dart
  /// void main() async {
  ///   WidgetsFlutterBinding.ensureInitialized();
  ///   await FlPath.initPath();
  ///   runApp(MyApp());
  /// }
  /// ```
  static Future initPath() async {
    _cacheDir = await getTempDir();
    _appDocDir = await getAppDocDir();
  }

  /// 获取临时目录路径
  ///
  /// 返回：
  /// - 成功时返回临时目录的绝对路径
  /// - 失败时返回 null
  ///
  /// 示例：
  /// ```dart
  /// String? tempDir = await FlPath.getTempDir();
  /// if (tempDir != null) {
  ///   print('临时目录: $tempDir');
  ///   // 可以在此目录下创建临时文件
  /// }
  /// ```
  static Future<String?> getTempDir() async {
    try {
      final tempDir = await getTemporaryDirectory();
      return tempDir.path;
    } on Exception catch (_) {
      return null;
    }
  }

  /// 获取应用文档目录路径
  ///
  /// 返回：
  /// - 成功时返回应用文档目录的绝对路径
  /// - 失败时返回 null
  ///
  /// 示例：
  /// ```dart
  /// String? appDocDir = await FlPath.getAppDocDir();
  /// if (appDocDir != null) {
  ///   print('文档目录: $appDocDir');
  ///   // 可以在此目录下存储应用数据
  /// }
  /// ```
  static Future<String?> getAppDocDir() async {
    try {
      final appDocDir = await getApplicationDocumentsDirectory();
      return appDocDir.path;
    } on Exception catch (_) {
      return null;
    }
  }
}
