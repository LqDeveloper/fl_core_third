import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'fl_web_view_manager.dart';

/// 应用内 WebView 组件。
///
/// 封装 [InAppWebView]，提供三个命名构造器分别加载 URL / 本地文件 / HTML 字符串。
/// 支持滚动控制、缩放、缓存、Cookie 管理等功能。
///
/// ```dart
/// // 加载 URL
/// FlWebView.url(urlStr: 'https://example.com');
///
/// // 加载本地 HTML
/// FlWebView.html(html: '<h1>Hello</h1>');
/// ```
class FlWebView extends StatelessWidget {
  // ────────────────────────────────────────────
  //  数据源（三选一）
  // ────────────────────────────────────────────

  /// 目标 URL。
  final String? urlStr;

  /// 本地文件路径。
  final String? filePath;

  /// HTML 字符串内容。
  final String? html;

  /// HTML 的基础 URL（仅 [.html] 构造器使用）。
  final String? baseUrl;

  // ────────────────────────────────────────────
  //  滚动 & 缩放
  // ────────────────────────────────────────────

  /// 是否允许垂直滚动。
  final bool enableVerticalScroll;

  /// 是否显示垂直滚动条。
  final bool verticalScrollBarEnabled;

  /// 是否允许水平滚动。
  final bool enableHorizontalScroll;

  /// 是否显示水平滚动条。
  final bool horizontalScrollBarEnabled;

  /// 是否支持双指缩放。
  final bool supportZoom;

  /// 初始缩放比例。
  final int? initialScale;

  /// 是否以总览模式加载（仅 Android）。
  final bool? loadWithOverviewMode;

  /// 是否使用宽视口（仅 Android）。
  final bool? useWideViewPort;

  // ────────────────────────────────────────────
  //  缓存 & 持久化
  // ────────────────────────────────────────────

  /// 是否启用缓存。
  final bool cacheEnabled;

  /// 保持 WebView 存活（跨页面/路由切换时复用）。
  final InAppWebViewKeepAlive? keepAlive;

  // ────────────────────────────────────────────
  //  高级配置
  // ────────────────────────────────────────────

  /// 自定义初始设置，覆盖 [FlWebViewManager.globalSetting]。
  final InAppWebViewSettings? initialSettings;

  /// 初始注入的用户脚本。
  final UnmodifiableListView<UserScript>? initialUserScripts;

  /// 下拉刷新控制器。
  final PullToRefreshController? pullToRefreshController;

  // ────────────────────────────────────────────
  //  事件回调
  // ────────────────────────────────────────────

  /// 标题变化回调。
  final void Function(InAppWebViewController controller, String? title)?
  onTitleChanged;

  /// 手势识别器集合。
  final Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers;

  /// WebView 创建完成回调。
  final void Function(InAppWebViewController? controller)? onWebViewCreated;

  /// 新窗口创建回调。
  final Future<bool?> Function(
    InAppWebViewController controller,
    CreateWindowAction createWindowAction,
  )?
  onCreateWindow;

  /// 窗口关闭回调。
  final void Function(InAppWebViewController controller)? onCloseWindow;

  /// 资源加载回调。
  final void Function(
    InAppWebViewController controller,
    LoadedResource resource,
  )?
  onLoadResource;

  /// URL 加载拦截回调（可拦截/放行）。
  final Future<NavigationActionPolicy?> Function(
    InAppWebViewController? controller,
    NavigationAction navigationAction,
  )?
  shouldOverrideUrlLoading;

  /// 页面开始加载回调。
  final void Function(InAppWebViewController? controller, Uri? url)?
  onLoadStart;

  /// 页面加载完成回调。
  final void Function(InAppWebViewController? controller, Uri? url)? onLoadStop;

  /// 加载出错回调。
  final void Function(
    InAppWebViewController controller,
    WebResourceRequest request,
    WebResourceError error,
  )?
  onReceivedError;

  /// 收到 HTTP 错误回调（如 404）。
  final void Function(
    InAppWebViewController controller,
    WebResourceRequest request,
    WebResourceResponse errorResponse,
  )?
  onReceivedHttpError;

  /// 控制台消息回调。
  final void Function(
    InAppWebViewController controller,
    ConsoleMessage consoleMessage,
  )?
  onConsoleMessage;

  /// 加载进度变化回调。
  final void Function(InAppWebViewController? controller, int progress)?
  onProgressChanged;

  /// 滚动位置变化回调。
  final void Function(InAppWebViewController? controller, int x, int y)?
  onScrollChanged;

  /// 打印请求回调。
  final Future<bool?> Function(
    InAppWebViewController controller,
    WebUri? url,
    PlatformPrintJobController? printJobController,
  )?
  onPrintRequest;

  /// 客户端证书请求回调。
  final Future<ClientCertResponse?> Function(
    InAppWebViewController controller,
    URLAuthenticationChallenge challenge,
  )?
  onReceivedClientCertRequest;

  /// HTTP 认证请求回调。
  final Future<HttpAuthResponse?> Function(
    InAppWebViewController controller,
    URLAuthenticationChallenge challenge,
  )?
  onReceivedHttpAuthRequest;

  /// 服务器信任认证请求回调。
  final Future<ServerTrustAuthResponse?> Function(
    InAppWebViewController controller,
    URLAuthenticationChallenge challenge,
  )?
  onReceivedServerTrustAuthRequest;

  // ────────────────────────────────────────────
  //  构造器
  // ────────────────────────────────────────────

  /// 加载 URL。
  const FlWebView.url({
    required this.urlStr,
    super.key,
    this.enableVerticalScroll = true,
    this.verticalScrollBarEnabled = true,
    this.enableHorizontalScroll = true,
    this.horizontalScrollBarEnabled = true,
    this.supportZoom = false,
    this.initialScale = 0,
    this.loadWithOverviewMode,
    this.useWideViewPort,
    this.cacheEnabled = true,
    this.keepAlive,
    this.initialSettings,
    this.initialUserScripts,
    this.pullToRefreshController,
    this.onTitleChanged,
    this.onCreateWindow,
    this.onCloseWindow,
    this.onLoadResource,
    this.gestureRecognizers,
    this.onWebViewCreated,
    this.shouldOverrideUrlLoading,
    this.onLoadStart,
    this.onLoadStop,
    this.onReceivedError,
    this.onReceivedHttpError,
    this.onConsoleMessage,
    this.onProgressChanged,
    this.onScrollChanged,
    this.onPrintRequest,
    this.onReceivedClientCertRequest,
    this.onReceivedHttpAuthRequest,
    this.onReceivedServerTrustAuthRequest,
  }) : filePath = null,
       html = null,
       baseUrl = null;

  /// 加载本地文件。
  const FlWebView.file({
    required this.filePath,
    super.key,
    this.enableVerticalScroll = true,
    this.verticalScrollBarEnabled = true,
    this.enableHorizontalScroll = true,
    this.horizontalScrollBarEnabled = true,
    this.supportZoom = false,
    this.initialScale = 0,
    this.loadWithOverviewMode,
    this.useWideViewPort,
    this.cacheEnabled = true,
    this.keepAlive,
    this.initialSettings,
    this.initialUserScripts,
    this.pullToRefreshController,
    this.onTitleChanged,
    this.onCreateWindow,
    this.onCloseWindow,
    this.onLoadResource,
    this.gestureRecognizers,
    this.onWebViewCreated,
    this.shouldOverrideUrlLoading,
    this.onLoadStart,
    this.onLoadStop,
    this.onReceivedError,
    this.onReceivedHttpError,
    this.onConsoleMessage,
    this.onProgressChanged,
    this.onScrollChanged,
    this.onPrintRequest,
    this.onReceivedClientCertRequest,
    this.onReceivedHttpAuthRequest,
    this.onReceivedServerTrustAuthRequest,
  }) : urlStr = null,
       html = null,
       baseUrl = null;

  /// 加载 HTML 字符串内容。
  ///
  /// [baseUrl] 为 HTML 中相对路径的基准地址（默认 `about:blank`）。
  const FlWebView.html({
    required this.html,
    super.key,
    this.baseUrl,
    this.enableVerticalScroll = true,
    this.verticalScrollBarEnabled = true,
    this.enableHorizontalScroll = true,
    this.horizontalScrollBarEnabled = true,
    this.supportZoom = false,
    this.initialScale = 0,
    this.loadWithOverviewMode,
    this.useWideViewPort,
    this.cacheEnabled = true,
    this.keepAlive,
    this.initialSettings,
    this.initialUserScripts,
    this.pullToRefreshController,
    this.onTitleChanged,
    this.onCreateWindow,
    this.onCloseWindow,
    this.onLoadResource,
    this.gestureRecognizers,
    this.onWebViewCreated,
    this.shouldOverrideUrlLoading,
    this.onLoadStart,
    this.onLoadStop,
    this.onReceivedError,
    this.onReceivedHttpError,
    this.onConsoleMessage,
    this.onProgressChanged,
    this.onScrollChanged,
    this.onPrintRequest,
    this.onReceivedClientCertRequest,
    this.onReceivedHttpAuthRequest,
    this.onReceivedServerTrustAuthRequest,
  }) : urlStr = null,
       filePath = null;

  // ────────────────────────────────────────────
  //  Build
  // ────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return InAppWebView(
      initialUrlRequest: urlStr == null
          ? null
          : URLRequest(url: WebUri(urlStr!)),
      initialFile: filePath,
      initialData: html == null
          ? null
          : InAppWebViewInitialData(
              data: html!,
              baseUrl: WebUri(baseUrl ?? 'about:blank'),
            ),
      keepAlive: keepAlive,
      initialSettings: _getSetting(),
      initialUserScripts: initialUserScripts,
      onWebViewCreated: onWebViewCreated,
      pullToRefreshController: pullToRefreshController,
      onTitleChanged: onTitleChanged,
      onCreateWindow: onCreateWindow,
      onCloseWindow: onCloseWindow,
      onLoadResource: onLoadResource,
      gestureRecognizers: gestureRecognizers,
      shouldOverrideUrlLoading: shouldOverrideUrlLoading,
      onLoadStart: onLoadStart,
      onLoadStop: onLoadStop,
      onReceivedError: onReceivedError,
      onReceivedHttpError: onReceivedHttpError,
      onConsoleMessage: onConsoleMessage,
      onProgressChanged: onProgressChanged,
      onScrollChanged: onScrollChanged,
      onPrintRequest: onPrintRequest,
      onReceivedClientCertRequest: onReceivedClientCertRequest,
      onReceivedHttpAuthRequest: onReceivedHttpAuthRequest,
      onReceivedServerTrustAuthRequest: onReceivedServerTrustAuthRequest,
    );
  }

  /// 合并全局默认设置与当前实例的自定义设置。
  InAppWebViewSettings _getSetting() {
    final settings =
        initialSettings ?? FlWebViewManager.instance.globalSetting.copy();
    settings
      ..disableVerticalScroll = !enableVerticalScroll
      ..initialScale = initialScale
      ..useWideViewPort = useWideViewPort
      ..loadWithOverviewMode = loadWithOverviewMode
      ..verticalScrollBarEnabled = verticalScrollBarEnabled
      ..disableHorizontalScroll = !enableHorizontalScroll
      ..horizontalScrollBarEnabled = horizontalScrollBarEnabled
      ..supportZoom = supportZoom
      ..cacheEnabled = cacheEnabled;
    return settings;
  }
}
