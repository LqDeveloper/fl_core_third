import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../utils/fl_file_utils.dart';
import 'fl_cache_image_model.dart';
import 'image_storage.dart';

/// App 图片缓存管理器（单例）。
///
/// 管理网络图片的磁盘与内存缓存，支持获取/查询/清空缓存等操作。
///
/// ```dart
/// FlImageCache.instance.getSizeStr();        // "1.23 MB"
/// FlImageCache.instance.clear();             // 清空全部图片缓存
/// ```
class FlImageCache {
  static final FlImageCache instance = FlImageCache._();

  factory FlImageCache() => instance;

  /// 缓存文件夹名称。
  static const String _cacheDirName = 'app_cache_image';

  final Config _config;
  late final ImageStorage _imageStorage;
  late final Future<CacheInfoRepository> _cacheInfoRepository;

  FlImageCache._() : _config = Config(_cacheDirName) {
    _imageStorage = ImageStorage(_config);
    // 底层 CacheStore 构造时已触发 _config.repo.open()，
    // 此处再次调用是幂等的（openConnections +1，非首次则等待首次完成）。
    _cacheInfoRepository = _config.repo.open().then((_) => _config.repo);
  }

  /// 图片缓存存储器。
  ImageStorage get imageStorage => _imageStorage;

  /// 获取图片缓存总大小（字节）。
  Future<int> getSize() async {
    final provider = await _cacheInfoRepository;
    final cacheList = await provider.getAllObjects();
    var size = 0;
    for (final item in cacheList) {
      size += item.length ?? 0;
    }
    return size;
  }

  /// 获取图片缓存大小（可读格式，如 `"1.23 MB"`）。
  Future<String> getSizeStr() async {
    final size = await getSize();
    return FlFileUtils.formatSize(size);
  }

  /// 获取所有缓存文件的详细信息。
  Future<List<FlCacheImageModel>> getAllCache() async {
    final provider = await _cacheInfoRepository;
    final list = await provider.getAllObjects();
    final basePath = await _imageStorage.cachePath;
    return list
        .map(
          (e) => FlCacheImageModel(
            url: e.url,
            fileName: e.relativePath,
            path: '$basePath/${e.relativePath}',
            validTill: e.validTill,
            eTag: e.eTag,
            id: e.id,
            length: e.length,
            touched: e.touched,
          ),
        )
        .toList();
  }

  /// 从缓存中获取指定 [key] 的文件信息。
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) => _imageStorage.getFileFromCache(key, ignoreMemCache: ignoreMemCache);

  /// 从内存缓存中获取指定 [key] 的文件信息。
  Future<FileInfo?> getFileFromMemory(String key) =>
      _imageStorage.getFileFromMemory(key);

  /// 移除指定 URL 的图片缓存。
  ///
  /// 委托给 [CacheManager.removeFile]，由 [CacheStore.removeCachedFile]
  /// 统一处理内存缓存清除、物理文件删除和数据记录清理。
  Future<void> removeFile(String key) => _imageStorage.removeFile(key);

  /// 清空所有图片缓存。
  Future<void> clear() async {
    await _imageStorage.emptyCache();
    await FlFileUtils.deleteDir(await _imageStorage.cacheDir);
  }
}
