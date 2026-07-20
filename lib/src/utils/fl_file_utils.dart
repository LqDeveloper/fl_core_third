import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// 文件操作工具类。
///
/// 提供文件读写、目录创建、缓存清理、文件大小格式化等常用操作。
///
/// ```dart
/// await FileUtils.createFile('/path/to/file.txt');
/// final size = FileUtils.formatSize(2048); // "2.00 KB"
/// ```
class FlFileUtils {
  FlFileUtils._();

  /// 获取临时目录路径。
  static Future<String?> getTempDir() async {
    try {
      return (await getTemporaryDirectory()).path;
    } catch (_) {
      return null;
    }
  }

  /// 获取应用文档目录路径。
  static Future<String?> getAppDocDir() async {
    try {
      return (await getApplicationDocumentsDirectory()).path;
    } catch (_) {
      return null;
    }
  }

  /// 读取指定文件的内容字符串。
  ///
  /// 文件不存在或读取失败时返回 `null`。
  static Future<String?> readStringDir(String? filePath) async {
    if (filePath == null || filePath.isEmpty) return null;
    try {
      final file = File(filePath);
      if (file.existsSync()) return await file.readAsString();
      return null;
    } catch (_) {
      return null;
    }
  }

  /// 将 [obj] 序列化为 JSON 并写入 [filePath]。
  static Future<File?> writeJsonToFile(Object? obj, String? filePath) async {
    if (obj == null || filePath == null || filePath.isEmpty) return null;
    try {
      final file = File(filePath);
      if (!file.existsSync()) file.createSync(recursive: true);
      return await file.writeAsString(jsonEncode(obj));
    } catch (_) {
      return null;
    }
  }

  /// 创建文件（含父目录）。
  ///
  /// 文件已存在时直接返回 `true`。
  static Future<bool> createFile(String? filePath) async {
    if (filePath == null) return false;
    try {
      final file = File(filePath);
      if (!file.existsSync()) file.createSync(recursive: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 删除指定文件。
  ///
  /// 文件不存在时返回 `true`（视为删除成功）。
  static Future<bool> deleteFile(String? filePath) async {
    if (filePath == null) return false;
    try {
      final file = File(filePath);
      if (file.existsSync()) await file.delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 递归删除 [file]（文件或目录树）。
  static Future<void> deleteDir(FileSystemEntity file) async {
    if (file is Directory) {
      final children = file.listSync();
      for (final child in children) {
        await deleteDir(child);
      }
    }
    await file.delete();
  }

  // ────────────────────────────────────────────
  //  目录初始化
  // ────────────────────────────────────────────

  static Future<Directory?> _initTempDir() async {
    try {
      return await getTemporaryDirectory();
    } catch (_) {
      return null;
    }
  }

  static Future<Directory?> _initSupportDir() async {
    try {
      return await getApplicationSupportDirectory();
    } catch (_) {
      return null;
    }
  }

  static Future<Directory?> _initAppDocDir() async {
    try {
      return await getApplicationDocumentsDirectory();
    } catch (_) {
      return null;
    }
  }

  static Future<Directory?> _initStorageDir() async {
    try {
      return await getExternalStorageDirectory();
    } catch (_) {
      return null;
    }
  }

  // ────────────────────────────────────────────
  //  目录创建
  // ────────────────────────────────────────────

  /// 创建目录（同步）。
  static Directory? createDir(String? path) {
    if (path == null || path.isEmpty) return null;
    final dir = Directory(path);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  /// 创建目录（异步）。
  static Future<Directory?> createDirSync(String? path) async {
    if (path == null || path.isEmpty) return null;
    try {
      final dir = Directory(path);
      return await dir.create(recursive: true);
    } catch (_) {
      return null;
    }
  }

  // ────────────────────────────────────────────
  //  路径拼接
  // ────────────────────────────────────────────

  /// 拼接临时目录下的子路径。目录不存在时自动创建。
  static Future<String> getTempPath({String? fileName, String? dirName}) async {
    final tempDir = await _initTempDir();
    if (tempDir == null) return '';
    return _buildPath(tempDir.path, dirName, fileName);
  }

  /// 拼接文档目录下的子路径。目录不存在时自动创建。
  static Future<String> getAppDocPath({
    String? fileName,
    String? dirName,
  }) async {
    final appDocDir = await _initAppDocDir();
    if (appDocDir == null) return '';
    return _buildPath(appDocDir.path, dirName, fileName);
  }

  /// 拼接外部存储目录下的子路径。目录不存在时自动创建。
  static Future<String> getStoragePath({
    String? fileName,
    String? dirName,
  }) async {
    final storageDir = await _initStorageDir();
    if (storageDir == null) return '';
    return _buildPath(storageDir.path, dirName, fileName);
  }

  /// 拼接基础路径 [base] + [dirName] + [fileName]，中间目录自动创建。
  static Future<String> _buildPath(
    String base,
    String? dirName,
    String? fileName,
  ) async {
    final sb = StringBuffer(base);
    if (dirName != null && dirName.isNotEmpty) {
      sb.write('/$dirName');
      await createDirSync(sb.toString());
    }
    if (fileName != null && fileName.isNotEmpty) {
      sb.write('/$fileName');
    }
    return sb.toString();
  }

  // ────────────────────────────────────────────
  //  子目录创建
  // ────────────────────────────────────────────

  static Future<Directory?> createTempDir(String? dirName) =>
      _createSubDir(dirName, _initTempDir);

  static Future<Directory?> createAppDocDir(String? dirName) =>
      _createSubDir(dirName, _initAppDocDir);

  static Future<Directory?> createStorageDir(String? dirName) =>
      _createSubDir(dirName, _initStorageDir);

  static Future<Directory?> createSupportDir(String? dirName) =>
      _createSubDir(dirName, _initSupportDir);

  static Future<Directory?> _createSubDir(
    String? dirName,
    Future<Directory?> Function() initDir,
  ) async {
    if (dirName == null || dirName.isEmpty) return null;
    final base = await initDir();
    if (base == null) return null;
    return createDirSync('${base.path}/$dirName');
  }

  // ────────────────────────────────────────────
  //  缓存大小与清理
  // ────────────────────────────────────────────

  /// 计算临时目录的总大小（字节）。
  static Future<double> loadCacheDirSize() async {
    final tempDir = await getTemporaryDirectory();
    return tempDir.existsSync() ? await getTotalSizeOfFilesInDir(tempDir) : 0;
  }

  /// 清空临时目录。
  static Future<void> clearCacheDir() async {
    final tempDir = await getTemporaryDirectory();
    if (tempDir.existsSync()) {
      await deleteDir(tempDir);
    }
  }

  /// 递归计算 [file]（文件或目录树）的总大小（字节）。
  static Future<double> getTotalSizeOfFilesInDir(FileSystemEntity file) async {
    if (file is File) {
      return (await file.length()).toDouble();
    }
    if (file is Directory) {
      double total = 0;
      for (final child in file.listSync()) {
        total += await getTotalSizeOfFilesInDir(child);
      }
      return total;
    }
    return 0;
  }

  // ────────────────────────────────────────────
  //  文件大小格式化
  // ────────────────────────────────────────────

  /// 将字节数格式化为可读的文件大小字符串。
  ///
  /// 如：`0` → `"0.00 B"`，`2048` → `"2.00 KB"`，`1048576` → `"1.00 MB"`。
  static String formatSize(num value) {
    if (value <= 0) return '0.00 B';

    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    var size = value.toDouble();
    var index = 0;

    while (size >= 1024 && index < units.length - 1) {
      size /= 1024;
      index++;
    }

    return '${size.toStringAsFixed(2)} ${units[index]}';
  }
}
