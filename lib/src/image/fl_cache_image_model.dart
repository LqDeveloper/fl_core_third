/// 缓存图片信息数据模型。
///
/// 由 [AppImageCache] 的 `getAllCache()` 返回，包含图片缓存文件的
/// URL、文件名、本地路径、过期时间、ETag、大小等信息。
class FlCacheImageModel {
  /// 缓存记录 ID。
  final int? id;

  /// 图片原始 URL。
  final String url;

  /// 缓存文件名（相对路径）。
  final String fileName;

  /// 缓存文件本地绝对路径。
  final String path;

  /// 缓存过期时间。
  final DateTime validTill;

  /// ETag。
  final String? eTag;

  /// 文件大小（字节）。
  final int? length;

  /// 最后访问时间。
  final DateTime? touched;

  FlCacheImageModel({
    required this.url,
    required this.fileName,
    required this.path,
    required this.validTill,
    this.eTag,
    this.id,
    this.length,
    this.touched,
  });
}
