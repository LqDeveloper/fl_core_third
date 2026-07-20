import 'package:url_launcher/url_launcher.dart' as url_launcher;

/// URL 启动工具类。
///
/// 封装 [url_launcher] 包，提供 URL 打开能力，支持应用内 WebView 和外部浏览器两种模式。
///
/// ```dart
/// await UrlLauncherUtils().launchInApp('https://example.com');
/// await UrlLauncherUtils().launchInExternalApp('tel:10086');
/// ```
class FlUrlLauncherUtils {
  FlUrlLauncherUtils._();

  /// 检查 [uriStr] 是否能被成功打开。
  ///
  /// 返回 `true` 表示设备上有应用能处理该 URL Scheme。
  ///
  /// ```dart
  /// final ok = await UrlLauncherUtils().canLaunchUrl('https://example.com');
  /// ```
  Future<bool> canLaunchUrl(String? uriStr) async {
    if (uriStr == null || uriStr.isEmpty) return false;
    final uri = Uri.tryParse(uriStr);
    if (uri == null) return false;
    return url_launcher.canLaunchUrl(uri);
  }

  /// 在应用内 WebView 中打开 [uriStr]。
  ///
  /// 适合 H5 页面等需要嵌在 App 内的场景。返回 `true` 表示打开成功。
  ///
  /// ```dart
  /// await UrlLauncherUtils().launchInApp('https://example.com/page');
  /// ```
  Future<bool> launchInApp(String? uriStr) async {
    if (uriStr == null || uriStr.isEmpty) return false;
    final uri = Uri.tryParse(uriStr);
    if (uri == null) return false;
    return url_launcher.launchUrl(
      uri,
      mode: url_launcher.LaunchMode.inAppWebView,
    );
  }

  /// 在外部浏览器或系统应用中打开 [uriStr]。
  ///
  /// 适合跳转至外部 App（如 `tel:` / `mailto:` / 第三方 App 的 URL Scheme）。
  ///
  /// ```dart
  /// await UrlLauncherUtils().launchInExternalApp('tel:10086');
  /// await UrlLauncherUtils().launchInExternalApp('mailto:test@example.com');
  /// ```
  Future<bool> launchInExternalApp(String? uriStr) async {
    if (uriStr == null || uriStr.isEmpty) return false;
    final uri = Uri.tryParse(uriStr);
    if (uri == null) return false;
    return url_launcher.launchUrl(
      uri,
      mode: url_launcher.LaunchMode.externalApplication,
    );
  }
}
