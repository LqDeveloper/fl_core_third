import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// WebView Cookie 包装类。
///
/// 继承自 [flutter_inappwebview] 的 `Cookie`，提供与 SDK 一致的 Cookie 模型。
/// 由 [WebViewManager] 的 Cookie 操作方法返回。
class FlWebCookie extends Cookie {
  FlWebCookie({
    required super.name,
    required super.value,
    super.expiresDate,
    super.isSessionOnly,
    super.domain,
    super.sameSite,
    super.isSecure,
    super.isHttpOnly,
    super.path,
  });

  /// 从 SDK [Cookie] 实例快速构建。
  factory FlWebCookie.fromCookie(Cookie cookie) => FlWebCookie(
        name: cookie.name,
        value: cookie.value,
        expiresDate: cookie.expiresDate,
        isSessionOnly: cookie.isSessionOnly,
        domain: cookie.domain,
        sameSite: cookie.sameSite,
        isSecure: cookie.isSecure,
        isHttpOnly: cookie.isHttpOnly,
        path: cookie.path,
      );
}
