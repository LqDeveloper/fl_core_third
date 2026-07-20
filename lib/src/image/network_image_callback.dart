import 'package:flutter/material.dart';

/// 加载中占位组件构建器。
typedef PlaceholderBuilder = Widget Function(BuildContext context, String? url);

/// 加载进度组件构建器。
typedef ProgressBuilder =
    Widget Function(
      BuildContext context,
      String? url,
      int? totalSize,
      int? downloaded,
      double? progress,
    );

/// 加载错误组件构建器。
typedef ErrorBuilder =
    Widget Function(BuildContext context, String? url, dynamic error);
