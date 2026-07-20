import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:flutter_svg/svg.dart';
import 'package:meta/meta.dart';

/// Asset 中的 SVG 图片加载组件。
///
/// ```dart
/// SvgAssetImage(name: 'assets/icon.svg', width: 24, height: 24);
/// ```
@internal
class SvgAssetImage extends StatelessWidget {
  /// SVG 资源名称（`pubspec.yaml` 中 `assets` 配置的路径）。
  final String name;

  /// Asset bundle。
  final AssetBundle? bundle;

  /// 资源包名。
  final String? package;

  /// 图片宽度。
  final double? width;

  /// 图片高度。
  final double? height;

  /// 图片填充模式。
  final BoxFit fit;

  /// 对齐方式。
  final AlignmentGeometry alignment;

  /// 加载中占位组件。
  final WidgetBuilder? placeholderBuilder;

  /// 裁剪行为。
  final Clip clipBehavior;

  /// SVG 主题配置。
  final SvgTheme? theme;

  /// 颜色滤镜。
  final ui.ColorFilter? colorFilter;

  const SvgAssetImage({
    required this.name,
    super.key,
    this.bundle,
    this.package,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholderBuilder,
    this.clipBehavior = Clip.hardEdge,
    this.theme,
    this.colorFilter,
  });

  @override
  Widget build(BuildContext context) {
    if (name.isEmpty) {
      return placeholderBuilder?.call(context) ??
          SizedBox(width: width, height: height);
    }
    return SvgPicture.asset(
      name,
      bundle: bundle,
      package: package,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      placeholderBuilder: placeholderBuilder,
      clipBehavior: clipBehavior,
      theme: theme,
      colorFilter: colorFilter,
    );
  }
}

/// 本地 SVG 文件加载组件。
///
/// ```dart
/// SvgFileImage(file: File('/path/to/image.svg'), width: 100, height: 100);
/// ```
class SvgFileImage extends StatelessWidget {
  /// SVG 文件对象。
  final File? file;

  /// 图片宽度。
  final double? width;

  /// 图片高度。
  final double? height;

  /// 图片填充模式。
  final BoxFit fit;

  /// 对齐方式。
  final AlignmentGeometry alignment;

  /// 加载中占位组件。
  final WidgetBuilder? placeholderBuilder;

  /// 裁剪行为。
  final Clip clipBehavior;

  /// SVG 主题配置（默认使用 [SvgTheme] 默认值）。
  final SvgTheme? theme;

  /// 颜色滤镜。
  final ui.ColorFilter? colorFilter;

  const SvgFileImage({
    required this.file,
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholderBuilder,
    this.clipBehavior = Clip.hardEdge,
    this.theme,
    this.colorFilter,
  });

  @override
  Widget build(BuildContext context) {
    if (file == null) {
      return placeholderBuilder?.call(context) ??
          SizedBox(width: width, height: height);
    }
    return SvgPicture.file(
      file!,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      placeholderBuilder: placeholderBuilder,
      clipBehavior: clipBehavior,
      theme: theme,
      colorFilter: colorFilter,
    );
  }
}

/// 网络 SVG 图片加载组件。
///
/// ```dart
/// SvgNetworkImage(url: 'https://example.com/icon.svg', width: 24, height: 24);
/// ```
class SvgNetworkImage extends StatelessWidget {
  /// SVG 图片 URL。
  final String? url;

  /// HTTP 请求头。
  final Map<String, String>? headers;

  /// 图片宽度。
  final double? width;

  /// 图片高度。
  final double? height;

  /// 图片填充模式。
  final BoxFit fit;

  /// 对齐方式。
  final AlignmentGeometry alignment;

  /// 加载中占位组件。
  final WidgetBuilder? placeholderBuilder;

  /// 裁剪行为。
  final Clip clipBehavior;

  /// SVG 主题配置（默认使用 [SvgTheme] 默认值）。
  final SvgTheme? theme;

  /// 颜色滤镜。
  final ui.ColorFilter? colorFilter;

  const SvgNetworkImage({
    required this.url,
    super.key,
    this.headers,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholderBuilder,
    this.clipBehavior = Clip.hardEdge,
    this.theme,
    this.colorFilter,
  });

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return placeholderBuilder?.call(context) ??
          SizedBox(width: width, height: height);
    }
    return SvgPicture.network(
      url!,
      headers: headers,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      placeholderBuilder: placeholderBuilder,
      clipBehavior: clipBehavior,
      theme: theme,
      colorFilter: colorFilter,
    );
  }
}

/// SVG 字符串渲染组件。
///
/// ```dart
/// SvgStringImage(string: '<svg>...</svg>', width: 100, height: 100);
/// ```
class SvgStringImage extends StatelessWidget {
  /// SVG 格式的 XML 字符串。
  final String? string;

  /// 图片宽度。
  final double? width;

  /// 图片高度。
  final double? height;

  /// 图片填充模式。
  final BoxFit fit;

  /// 对齐方式。
  final AlignmentGeometry alignment;

  /// 是否根据文本方向镜像对齐。
  final bool matchTextDirection;

  /// 是否允许在 viewBox 外绘制。
  final bool allowDrawingOutsideViewBox;

  /// 加载中占位组件。
  final WidgetBuilder? placeholderBuilder;

  /// 颜色滤镜。
  final ui.ColorFilter? colorFilter;

  /// 裁剪行为。
  final Clip clipBehavior;

  /// SVG 解析错误组件。
  final Widget Function(
    BuildContext context,
    Object error,
    StackTrace stackTrace,
  )?
  errorBuilder;

  /// SVG 主题配置。
  final SvgTheme? theme;

  const SvgStringImage({
    required this.string,
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.allowDrawingOutsideViewBox = false,
    this.placeholderBuilder,
    this.colorFilter,
    this.clipBehavior = Clip.hardEdge,
    this.errorBuilder,
    this.theme,
  });

  @override
  Widget build(BuildContext context) {
    if (string == null || string!.isEmpty) {
      return placeholderBuilder?.call(context) ??
          SizedBox(width: width, height: height);
    }
    return SvgPicture.string(
      string!,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      matchTextDirection: matchTextDirection,
      allowDrawingOutsideViewBox: allowDrawingOutsideViewBox,
      placeholderBuilder: placeholderBuilder,
      colorFilter: colorFilter,
      clipBehavior: clipBehavior,
      errorBuilder: errorBuilder,
      theme: theme,
    );
  }
}
