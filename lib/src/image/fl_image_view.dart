import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:flutter_svg/svg.dart';

import 'fl_network_image.dart';
import 'network_image_callback.dart';
import 'svg_image.dart';

/// 图片加载类型。
enum ImageType {
  /// 网络图片（基于 [CachedNetworkImage]）。
  network,

  /// 本地 Asset 图片。
  asset,

  /// Asset SVG 图片。
  svgAsset,

  /// 本地 SVG 文件。
  svgFile,

  /// 网络 SVG 图片。
  svgNetwork,

  /// SVG 字符串。
  svgString,
}

/// 统一图片加载组件。
///
/// 通过命名构造器区分图片来源，内部自动路由到对应的实现组件。
///
/// ```dart
/// FlImageView.network(imageUrl: 'https://example.com/img.png');
/// FlImageView.asset(name: 'assets/logo.png');
/// FlImageView.svgAsset(name: 'assets/icon.svg');
/// FlImageView.svgFile(file: myFile);
/// FlImageView.svgNetwork(url: 'https://example.com/icon.svg');
/// FlImageView.svgString(string: '<svg>...</svg>');
/// ```
class FlImageView extends StatelessWidget {
  final ImageType _imageType;

  // ── 网络图片参数 ──
  final String? imageUrl;
  final Map<String, String>? httpHeaders;
  final PlaceholderBuilder? placeholder;
  final ProgressBuilder? progress;
  final ErrorBuilder? error;
  final Duration fadeInDuration;
  final Curve fadeInCurve;
  final Duration fadeOutDuration;
  final Curve fadeOutCurve;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final int? maxWidthDiskCache;
  final int? maxHeightDiskCache;

  // ── Asset / SVG Asset 参数 ──
  final String? name;
  final AssetBundle? bundle;
  final ImageFrameBuilder? frameBuilder;
  final ImageErrorWidgetBuilder? errorBuilder;
  final Color? color;
  final Animation<double>? opacity;
  final BlendMode? colorBlendMode;
  final bool isAntiAlias;
  final String? package;
  final FilterQuality filterQuality;
  final int? cacheWidth;
  final int? cacheHeight;

  // ── SVG 参数 ──
  final File? file;
  final String? url;
  final Map<String, String>? headers;
  final String? string;
  final WidgetBuilder? placeholderBuilder;
  final Clip clipBehavior;
  final ui.ColorFilter? colorFilter;
  final SvgTheme? svgTheme;
  final bool svgMatchTextDirection;
  final bool svgAllowDrawingOutsideViewBox;
  final Widget Function(
    BuildContext context,
    Object error,
    StackTrace stackTrace,
  )?
  svgErrorBuilder;

  // ── 通用参数 ──
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Alignment alignment;

  const FlImageView._({
    required ImageType imageType,
    super.key,
    this.imageUrl,
    this.httpHeaders,
    this.placeholder,
    this.progress,
    this.error,
    this.fadeInDuration = const Duration(milliseconds: 500),
    this.fadeInCurve = Curves.easeIn,
    this.fadeOutDuration = const Duration(milliseconds: 500),
    this.fadeOutCurve = Curves.easeOut,
    this.memCacheWidth,
    this.memCacheHeight,
    this.maxWidthDiskCache,
    this.maxHeightDiskCache,
    this.name,
    this.bundle,
    this.frameBuilder,
    this.errorBuilder,
    this.color,
    this.opacity,
    this.colorBlendMode,
    this.isAntiAlias = false,
    this.package,
    this.filterQuality = FilterQuality.low,
    this.cacheWidth,
    this.cacheHeight,
    this.file,
    this.url,
    this.headers,
    this.string,
    this.placeholderBuilder,
    this.clipBehavior = Clip.hardEdge,
    this.colorFilter,
    this.svgTheme,
    this.svgMatchTextDirection = false,
    this.svgAllowDrawingOutsideViewBox = false,
    this.svgErrorBuilder,
    this.width,
    this.height,
    this.fit,
    this.alignment = Alignment.center,
  }) : _imageType = imageType;

  /// 加载网络图片（基于 [CachedNetworkImage] + [AppImageCache] 缓存）。
  factory FlImageView.network({
    required String? imageUrl,
    Key? key,
    Map<String, String>? httpHeaders,
    PlaceholderBuilder? placeholder,
    ProgressBuilder? progress,
    ErrorBuilder? error,
    double? width,
    double? height,
    BoxFit? fit,
    Alignment alignment = Alignment.center,
    Duration fadeInDuration = const Duration(milliseconds: 500),
    Curve fadeInCurve = Curves.easeIn,
    Duration fadeOutDuration = const Duration(milliseconds: 500),
    Curve fadeOutCurve = Curves.easeOut,
    FilterQuality filterQuality = FilterQuality.low,
    int? memCacheWidth,
    int? memCacheHeight,
    int? maxWidthDiskCache,
    int? maxHeightDiskCache,
  }) {
    return FlImageView._(
      imageType: ImageType.network,
      key: key,
      imageUrl: imageUrl,
      httpHeaders: httpHeaders,
      placeholder: placeholder,
      progress: progress,
      error: error,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      fadeInDuration: fadeInDuration,
      fadeInCurve: fadeInCurve,
      fadeOutDuration: fadeOutDuration,
      fadeOutCurve: fadeOutCurve,
      filterQuality: filterQuality,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      maxWidthDiskCache: maxWidthDiskCache,
      maxHeightDiskCache: maxHeightDiskCache,
    );
  }

  /// 加载本地 Asset 图片。
  factory FlImageView.asset({
    required String name,
    Key? key,
    AssetBundle? bundle,
    ImageFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    double? width,
    double? height,
    Color? color,
    Animation<double>? opacity,
    BlendMode? colorBlendMode,
    BoxFit? fit,
    bool isAntiAlias = false,
    String? package,
    Alignment alignment = Alignment.center,
    FilterQuality filterQuality = FilterQuality.low,
    int? cacheWidth,
    int? cacheHeight,
  }) {
    return FlImageView._(
      imageType: ImageType.asset,
      key: key,
      name: name,
      bundle: bundle,
      frameBuilder: frameBuilder,
      errorBuilder: errorBuilder,
      width: width,
      height: height,
      color: color,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      fit: fit,
      isAntiAlias: isAntiAlias,
      package: package,
      alignment: alignment,
      filterQuality: filterQuality,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
    );
  }

  /// 加载 Asset 中的 SVG 图片。
  factory FlImageView.svgAsset({
    required String name,
    Key? key,
    AssetBundle? bundle,
    String? package,
    double? width,
    double? height,
    BoxFit? fit,
    Alignment alignment = Alignment.center,
    WidgetBuilder? placeholderBuilder,
    Clip clipBehavior = Clip.hardEdge,
    ui.ColorFilter? colorFilter,
    SvgTheme? theme,
  }) {
    return FlImageView._(
      imageType: ImageType.svgAsset,
      key: key,
      name: name,
      bundle: bundle,
      package: package,
      width: width,
      height: height,
      fit: fit ?? BoxFit.contain,
      alignment: alignment,
      placeholderBuilder: placeholderBuilder,
      clipBehavior: clipBehavior,
      colorFilter: colorFilter,
      svgTheme: theme,
    );
  }

  /// 加载本地 SVG 文件。
  factory FlImageView.svgFile({
    required File? file,
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    WidgetBuilder? placeholderBuilder,
    Clip clipBehavior = Clip.hardEdge,
    ui.ColorFilter? colorFilter,
    SvgTheme? theme,
  }) {
    return FlImageView._(
      imageType: ImageType.svgFile,
      key: key,
      file: file,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      placeholderBuilder: placeholderBuilder,
      clipBehavior: clipBehavior,
      colorFilter: colorFilter,
      svgTheme: theme,
    );
  }

  /// 加载网络 SVG 图片。
  factory FlImageView.svgNetwork({
    required String? url,
    Key? key,
    Map<String, String>? headers,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    WidgetBuilder? placeholderBuilder,
    Clip clipBehavior = Clip.hardEdge,
    ui.ColorFilter? colorFilter,
    SvgTheme? theme,
  }) {
    return FlImageView._(
      imageType: ImageType.svgNetwork,
      key: key,
      url: url,
      headers: headers,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      placeholderBuilder: placeholderBuilder,
      clipBehavior: clipBehavior,
      colorFilter: colorFilter,
      svgTheme: theme,
    );
  }

  /// 渲染 SVG 字符串。
  factory FlImageView.svgString({
    required String? string,
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    WidgetBuilder? placeholderBuilder,
    Clip clipBehavior = Clip.hardEdge,
    ui.ColorFilter? colorFilter,
    bool matchTextDirection = false,
    bool allowDrawingOutsideViewBox = false,
    SvgTheme? theme,
    Widget Function(BuildContext context, Object error, StackTrace stackTrace)?
    errorBuilder,
  }) {
    return FlImageView._(
      imageType: ImageType.svgString,
      key: key,
      string: string,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      placeholderBuilder: placeholderBuilder,
      clipBehavior: clipBehavior,
      colorFilter: colorFilter,
      svgTheme: theme,
      svgMatchTextDirection: matchTextDirection,
      svgAllowDrawingOutsideViewBox: allowDrawingOutsideViewBox,
      svgErrorBuilder: errorBuilder,
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (_imageType) {
      case ImageType.network:
        return FlNetworkImage(
          imageUrl: imageUrl,
          httpHeaders: httpHeaders,
          placeholder: placeholder,
          progress: progress,
          error: error,
          memCacheWidth: memCacheWidth,
          memCacheHeight: memCacheHeight,
          maxWidthDiskCache: maxWidthDiskCache,
          maxHeightDiskCache: maxHeightDiskCache,
          filterQuality: filterQuality,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          fadeInDuration: fadeInDuration,
          fadeInCurve: fadeInCurve,
          fadeOutDuration: fadeOutDuration,
          fadeOutCurve: fadeOutCurve,
        );
      case ImageType.asset:
        return Image.asset(
          name!,
          bundle: bundle,
          frameBuilder: frameBuilder,
          errorBuilder: errorBuilder,
          width: width,
          height: height,
          color: color,
          opacity: opacity,
          colorBlendMode: colorBlendMode,
          fit: fit,
          isAntiAlias: isAntiAlias,
          package: package,
          alignment: alignment,
          filterQuality: filterQuality,
          cacheWidth: cacheWidth,
          cacheHeight: cacheHeight,
        );
      case ImageType.svgAsset:
        return SvgAssetImage(
          name: name!,
          bundle: bundle,
          package: package,
          width: width,
          height: height,
          fit: fit ?? BoxFit.contain,
          alignment: alignment,
          placeholderBuilder: placeholderBuilder,
          clipBehavior: clipBehavior,
          colorFilter: colorFilter,
          theme: svgTheme,
        );
      case ImageType.svgFile:
        return SvgFileImage(
          file: file,
          width: width,
          height: height,
          fit: fit ?? BoxFit.contain,
          alignment: alignment,
          placeholderBuilder: placeholderBuilder,
          clipBehavior: clipBehavior,
          colorFilter: colorFilter,
          theme: svgTheme,
        );
      case ImageType.svgNetwork:
        return SvgNetworkImage(
          url: url,
          headers: headers,
          width: width,
          height: height,
          fit: fit ?? BoxFit.contain,
          alignment: alignment,
          placeholderBuilder: placeholderBuilder,
          clipBehavior: clipBehavior,
          colorFilter: colorFilter,
          theme: svgTheme,
        );
      case ImageType.svgString:
        return SvgStringImage(
          string: string,
          width: width,
          height: height,
          fit: fit ?? BoxFit.contain,
          alignment: alignment,
          placeholderBuilder: placeholderBuilder,
          clipBehavior: clipBehavior,
          colorFilter: colorFilter,
          matchTextDirection: svgMatchTextDirection,
          allowDrawingOutsideViewBox: svgAllowDrawingOutsideViewBox,
          theme: svgTheme,
          errorBuilder: svgErrorBuilder,
        );
    }
  }
}
