import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:meta/meta.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

/// 网络图片缓存存储器。
///
/// 继承 [CacheManager] 与 [ImageCacheManager]，提供图片文件的磁盘与内存缓存管理。
/// 由 [AppImageCache] 内部持有，外部通常不直接使用。
///
/// 缓存文件实际存储于 `getTemporaryDirectory() / config.cacheKey`，
/// 由 [IOFileSystem] 管理。
@internal
class ImageStorage extends CacheManager with ImageCacheManager {
  ImageStorage(super.config);

  /// 缓存文件夹的绝对路径。
  Future<String> get cachePath async {
    final tempDir = await getTemporaryDirectory();
    return join(tempDir.path, config.cacheKey);
  }

  /// 缓存文件夹的 [Directory] 对象。
  Future<Directory> get cacheDir async => Directory(await cachePath);
}
