import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:meta/meta.dart';

import 'fl_image_cache.dart';
import 'network_image_callback.dart';

/// 网络图片加载组件。
///
/// 基于 [CachedNetworkImage] 封装，集成 [AppImageCache] 实现磁盘+内存双缓存。
/// 支持占位图、加载进度、错误图、淡入淡出动画等。
///
/// ```dart
/// FlNetworkImage(
///   imageUrl: 'https://example.com/image.png',
///   placeholder: (ctx, url) => CircularProgressIndicator(),
///   error: (ctx, url, err) => Icon(Icons.error),
/// );
/// ```
@internal
class FlNetworkImage extends StatelessWidget {
  /// 图片 URL。
  final String? imageUrl;

  /// HTTP 请求头。
  final Map<String, String>? httpHeaders;

  /// 加载中占位组件。
  final PlaceholderBuilder? placeholder;

  /// 加载进度组件（回调中可获取 total / downloaded / progress）。
  final ProgressBuilder? progress;

  /// 加载错误组件。
  final ErrorBuilder? error;

  /// 图片宽度。
  final double? width;

  /// 图片高度。
  final double? height;

  /// 内存缓存宽度（默认取 [width]）。
  final int? memCacheWidth;

  /// 内存缓存高度（默认取 [height]）。
  final int? memCacheHeight;

  /// 磁盘缓存最大宽度。
  final int? maxWidthDiskCache;

  /// 磁盘缓存最大高度。
  final int? maxHeightDiskCache;

  /// 图片填充模式。
  final BoxFit? fit;

  /// 对齐方式。
  final Alignment alignment;

  /// 图片渲染滤镜质量。
  final FilterQuality filterQuality;

  /// 淡入动画时长。
  final Duration fadeInDuration;

  /// 淡入动画曲线。
  final Curve fadeInCurve;

  /// 淡出动画时长。
  final Duration fadeOutDuration;

  /// 淡出动画曲线。
  final Curve fadeOutCurve;

  const FlNetworkImage({
    required this.imageUrl,
    super.key,
    this.httpHeaders,
    this.placeholder,
    this.progress,
    this.error,
    this.width,
    this.height,
    this.memCacheWidth,
    this.memCacheHeight,
    this.maxWidthDiskCache,
    this.maxHeightDiskCache,
    this.fit,
    this.fadeInDuration = const Duration(milliseconds: 500),
    this.fadeInCurve = Curves.easeIn,
    this.alignment = Alignment.center,
    this.filterQuality = FilterQuality.low,
    this.fadeOutDuration = const Duration(milliseconds: 1000),
    this.fadeOutCurve = Curves.easeOut,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return error?.call(context, imageUrl, 'imageUrl 为空') ??
          SizedBox(width: width, height: height);
    }
    return CachedNetworkImage(
      imageUrl: imageUrl!,
      cacheManager: FlImageCache.instance.imageStorage,
      httpHeaders: httpHeaders,
      placeholder: placeholder,
      progressIndicatorBuilder: _progressIndicatorBuilder,
      errorWidget: error,
      memCacheWidth: _effectiveMemCacheWidth,
      memCacheHeight: _effectiveMemCacheHeight,
      maxWidthDiskCache: maxWidthDiskCache,
      maxHeightDiskCache: maxHeightDiskCache,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: filterQuality,
      fadeOutDuration: fadeOutDuration,
      fadeOutCurve: fadeOutCurve,
      fadeInDuration: fadeInDuration,
      fadeInCurve: fadeInCurve,
    );
  }

  /// 当未提供 [placeholder] 时，使用 [progress] 回调构建加载进度组件。
  Widget Function(BuildContext, String, DownloadProgress)?
  get _progressIndicatorBuilder {
    if (placeholder != null) return null;
    if (progress == null) return null;
    return (context, url, info) =>
        progress!(context, url, info.totalSize, info.downloaded, info.progress);
  }

  /// 内存缓存宽度：未显式设置时取 [width] 的整数值。
  int? get _effectiveMemCacheWidth => memCacheWidth ?? width?.toInt();

  /// 内存缓存高度：未显式设置时取 [height] 的整数值。
  int? get _effectiveMemCacheHeight => memCacheHeight ?? height?.toInt();
}
