import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'fl_web_cookie.dart';

/// WebView 管理器（单例）。
///
/// 提供全局 WebView 设置、Cookie 管理、缓存清理等功能。
///
/// ```dart
/// FlWebViewManager.instance.globalSetting.useWideViewPort = true;
/// await FlWebViewManager.instance.setCookie(url: uri, name: 'token', value: 'abc');
/// ```
class FlWebViewManager {
  static final FlWebViewManager instance = FlWebViewManager._();

  factory FlWebViewManager() => instance;

  FlWebViewManager._();

  late final CookieManager _cookieManager = CookieManager.instance();

  /// 全局 WebView 默认设置。[FlWebView] 创建时若未传 [InAppWebViewSettings]，
  /// 会 clone 此对象作为初始配置。
  final InAppWebViewSettings globalSetting = InAppWebViewSettings();

  /// 开启/关闭 Android WebView 远程调试。
  ///
  /// 仅 Android 生效。开启后可通过 Chrome DevTools 调试 WebView 内容。
  static Future<void> setAndroidDebugEnabled(bool enable) async {
    if (!kIsWeb && Platform.isAndroid) {
      await InAppWebViewController.setWebContentsDebuggingEnabled(enable);
    }
  }

  /// 设置 Cookie。
  ///
  /// [url] 为 Cookie 所属的 URL，[name] 和 [value] 为 Cookie 的键值对。
  /// 可选参数：domain、path、expiresDate、isSecure、isHttpOnly、sameSite 等。
  Future<void> setCookie({
    required Uri url,
    required String name,
    required String value,
    String path = "/",
    String? domain,
    int? expiresDate,
    int? maxAge,
    bool? isSecure,
    bool? isHttpOnly,
    HTTPCookieSameSitePolicy? sameSite,
    InAppWebViewController? webViewController,
  }) {
    return _cookieManager.setCookie(
      url: WebUri.uri(url),
      name: name,
      value: value,
      path: path,
      domain: domain,
      expiresDate: expiresDate,
      maxAge: maxAge,
      isSecure: isSecure,
      isHttpOnly: isHttpOnly,
      sameSite: sameSite,
      webViewController: webViewController,
    );
  }

  /// 获取 [url] 下的所有 Cookie。
  Future<List<FlWebCookie>> getCookies({
    required Uri url,
    InAppWebViewController? webViewController,
  }) async {
    final list = await _cookieManager.getCookies(
      url: WebUri.uri(url),
      webViewController: webViewController,
    );
    return list.map(FlWebCookie.fromCookie).toList();
  }

  /// 获取 [url] 下指定 [name] 的单个 Cookie。不存在时返回 `null`。
  Future<FlWebCookie?> getCookie({
    required Uri url,
    required String name,
    InAppWebViewController? webViewController,
  }) async {
    final cookie = await _cookieManager.getCookie(
      url: WebUri.uri(url),
      name: name,
      webViewController: webViewController,
    );
    return cookie != null ? FlWebCookie.fromCookie(cookie) : null;
  }

  /// 删除 [url] 下指定 [name] 的 Cookie。
  Future<void> deleteCookie({
    required Uri url,
    required String name,
    String path = "/",
    String? domain,
    InAppWebViewController? webViewController,
  }) {
    return _cookieManager.deleteCookie(
      url: WebUri.uri(url),
      name: name,
      path: path,
      domain: domain,
      webViewController: webViewController,
    );
  }

  /// 删除 [url] 下的所有 Cookie。
  Future<void> deleteCookies({
    required Uri url,
    String path = "/",
    String? domain,
    InAppWebViewController? webViewController,
  }) {
    return _cookieManager.deleteCookies(
      url: WebUri.uri(url),
      path: path,
      domain: domain,
      webViewController: webViewController,
    );
  }

  /// 删除所有 Cookie。
  Future<void> deleteAllCookies() {
    return _cookieManager.deleteAllCookies();
  }

  /// 清空 WebView 缓存（含 LocalStorage、SessionStorage 等）。
  ///
  /// - Android：调用 `deleteAllData()` 清空全部 WebStorage。
  /// - iOS / macOS：遍历 [WebsiteDataType] 并删除所有记录。
  Future<void> clearWebCache() async {
    final webStorageManager = WebStorageManager.instance();
    if (!kIsWeb) {
      if (Platform.isAndroid) {
        await webStorageManager.deleteAllData();
      } else if (Platform.isIOS || Platform.isMacOS) {
        final records = await webStorageManager.fetchDataRecords(
          dataTypes: WebsiteDataType.values,
        );
        await webStorageManager.removeDataFor(
          dataTypes: WebsiteDataType.values,
          dataRecords: records,
        );
      }
    }
  }
}
