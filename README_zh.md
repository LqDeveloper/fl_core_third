# fl_core_third

Flutter 第三方能力聚合包——统一封装图片加载、WebView、存储、设备信息、加密、日期/数值格式化等常见场景，提供类型安全且 API 风格一致的调用入口。

> 所有公开 API 均通过 `fl_core_third.dart` 导出：
> ```dart
> import 'package:fl_core_third/fl_core_third.dart';
> ```

## 目录

1. [应用初始化 — FlThirdInit](#1-应用初始化--flthirdinit)
2. [应用路径 — FlPath](#2-应用路径--flpath)
3. [轻量存储 — FlSPUtils](#3-轻量存储--flsputils)
4. [安全存储 — FlFSUtils](#4-安全存储--flfsutils)
5. [统一存储 — FlStore](#5-统一存储--flstore)
6. [设备信息 — FlDeviceInfoManager](#6-设备信息--fldeviceinfomanager)
7. [包信息 — FlPackageInfoManager](#7-包信息--flpackageinfomanager)
8. [设备唯一标识 — FlDeviceIdManager](#8-设备唯一标识--fldeviceidmanager)
9. [URL 启动 — FlUrlLauncherUtils](#9-url-启动--flurllauncherutils)
10. [分享 — FlShareUtils](#10-分享--flshareutils)
11. [系统设置跳转 — FlSettingUtils](#11-系统设置跳转--flsettingutils)
12. [高精度数值 — FlDecimalUtils](#12-高精度数值--fldecimalutils)
13. [数字格式化 — FlNumFormatUtils](#13-数字格式化--flnumformaturils)
14. [日期时间 — FlDateTimeUtils](#14-日期时间--fldatetimeutils)
15. [生物识别 — FlLocalAuthUtils](#15-生物识别--fllocalauthutils)
16. [加密工具 — FlCryptoUtils](#16-加密工具--flcryptoutils)
17. [文件操作 — FlFileUtils](#17-文件操作--flfileutils)
18. [相机相册工具 — FlCameraPhotoUtils](#18-相机相册工具--flcameraphotoutils)
19. [WebView 组件 — FlWebView](#19-webview-组件--flwebview)
20. [WebView 管理器 — FlWebViewManager](#20-webview-管理器--flwebviewmanager)
21. [图片缓存 — FlImageCache](#21-图片缓存--flimagecache)
22. [统一图片组件 — FlImageView](#22-统一图片组件--flimageview)
23. [扩展方法](#23-扩展方法)
24. [依赖清单](#24-依赖清单)

---

## 1. 应用初始化 — FlThirdInit

统一初始化路径、存储、设备信息等模块。建议在 `main()` 中最早调用。

```dart
await FlThirdInit.init(); // 并发初始化 FlPath / FlSPUtils / FlFSUtils / FlDeviceInfoManager / FlPackageInfoManager
```

## 2. 应用路径 — FlPath

获取系统缓存目录和应用文档目录路径（基于 `path_provider`）。

```dart
await FlPath.initPath();
print(FlPath.cacheDir);   // /var/.../tmp/...
print(FlPath.appDocDir);  // /var/.../Documents/
```

## 3. 轻量存储 — FlSPUtils

基于 `shared_preferences` 的键值对存储，支持 String / bool / int / double / 字符串列表 / JSON Map。

```dart
await FlSPUtils.instance.init();
await FlSPUtils.instance.setString('token', 'abc123');
final token = await FlSPUtils.instance.getString('token');
```

## 4. 安全存储 — FlFSUtils

基于 `flutter_secure_storage` 的加密存储（Android EncryptedSharedPreferences / iOS Keychain）。

```dart
await FlFSUtils.instance.init();
await FlFSUtils.instance.setString('token', 'xyz789');
```

## 5. 统一存储 — FlStore

可配置全局存储入口，默认使用 FlSPUtils，可切换为 FlFSUtils 或自定义后端。支持按标签（tag）隔离数据，适用于多用户场景。

```dart
await FlStore.instance.init();
FlStore.instance.tag = 'user_42';
await FlStore.instance.setString('name', '张三');
final keys = await FlStore.instance.getKeysForTag('user_42');
await FlStore.instance.clearByTag('user_42');
```

## 6. 设备信息 — FlDeviceInfoManager

基于 `device_info_plus` 获取双端对齐的设备信息，包括型号、系统版本、设备类型、指纹等。

```dart
final info = await FlDeviceInfoManager.getDeviceInfo();
print(info.deviceModel); // "iPhone 15 Pro"
print(info.deviceType);  // FlDeviceType.phone
```

## 7. 包信息 — FlPackageInfoManager

基于 `package_info_plus` 获取 App 包信息。

```dart
final pkg = await FlPackageInfoManager.getPackageInfo();
print(pkg.version); // "1.2.3"
```

## 8. 设备唯一标识 — FlDeviceIdManager

确设备 ID 在 App 重装后不改变（Android ID / Keychain UUID）。

```dart
final deviceId = await FlDeviceIdManager.getDeviceId();
```

## 9. URL 启动 — FlUrlLauncherUtils

应用内 WebView 或外部跳转启动 URL。

```dart
final launcher = FlUrlLauncherUtils();
await launcher.launchInApp('https://example.com');
```

## 10. 分享 — FlShareUtils

基于 `share_plus`，支持文本、URI、文件分享。

```dart
FlShareUtils.share(text: '分享内容', subject: '主题');
```

## 11. 系统设置跳转 — FlSettingUtils

基于 `app_settings`，一键跳转到各系统设置页。

```dart
await FlSettingUtils.openWifi();
await FlSettingUtils.openAppSettings();
```

## 12. 高精度数值 — FlDecimalUtils

基于 `decimal` 包，避免浮点数精度问题。

```dart
FlDecimalUtils.add('0.1', '0.2');           // "0.3"
FlDecimalUtils.divide('10', '3', precision: 2); // "3.33"
```

## 13. 数字格式化 — FlNumFormatUtils

提供千分位、百分比、紧凑、科学计数法、货币、有效数字格式化。支持 truncate / round / ceil / floor 四种舍入模式。

```dart
FlNumFormatUtils.formatWithSeparate('1234567.89');           // "1,234,567.89"
FlNumFormatUtils.formatPercent('0.1234');                     // "12.34%"
FlNumFormatUtils.formatCurrency('1234.56', symbol: '\$');      // "\$1,234.56"
```

## 14. 日期时间 — FlDateTimeUtils

基于 `jiffy` 封装，提供日期解析、格式化、计算和信息查询。支持 `isUtc` 参数处理 UTC 时间。

```dart
FlDateTimeUtils.parse('2023-12-25');
FlDateTimeUtils.formatDate(DateTime.now(), format: 'yyyy-MM-dd');
FlDateTimeUtils.quarter('2023-12-25'); // 4
FlDateTimeUtils.formatDate(dt, format: 'HH:mm'); // 按格式输出
```

## 15. 生物识别 — FlLocalAuthUtils

基于 `local_auth`，提供指纹 / 面部 / 虹膜识别。

```dart
final result = await FlLocalAuthUtils.authenticate(localizedReason: '请验证身份');
if (result.isSuccess) { /* 认证成功 */ }
```

## 16. 加密工具 — FlCryptoUtils

哈希（MD5/SHA-1/256/512）、HMAC、Base64、十六进制转换、防时序比较。

```dart
FlCryptoUtils.md5('hello');                               // 32 位 MD5
FlCryptoUtils.hmac('secret', 'message');                   // HMAC-SHA256
FlCryptoUtils.base64Encode('hello');                       // "aGVsbG8="
FlCryptoUtils.secureCompare(hashA, hashB);                 // 防时序攻击比较
```

## 17. 文件操作 — FlFileUtils

文件读写、目录创建、缓存清理、文件大小格式化。

```dart
FlFileUtils.formatSize(2048); // "2.00 KB"
await FlFileUtils.clearCacheDir();
```

## 18. 相机相册工具 — FlCameraPhotoUtils

基于 `image_picker` + `permission_handler`，提供相机 / 相册的权限检查与图片/视频获取。

```dart
final photo = await FlCameraPhotoUtils.pickImageFromCamera();
final images = await FlCameraPhotoUtils.pickMultipleImages(limit: 9);
```

## 19. WebView 组件 — FlWebView

基于 `flutter_inappwebview`，提供 URL / 本地文件 / HTML 字符串三种加载方式。

```dart
FlWebView.url(urlStr: 'https://example.com');
FlWebView.html(html: '<h1>Hello</h1>', baseUrl: 'https://example.com');
FlWebView.file(filePath: '/path/to/local.html');
```

## 20. WebView 管理器 — FlWebViewManager

全局 WebView 配置、Cookie 管理、缓存清理（单例）。

```dart
FlWebViewManager.instance.globalSetting.useWideViewPort = true;
await FlWebViewManager.instance.getCookies(url: uri);
await FlWebViewManager.instance.clearWebCache();
```

## 21. 图片缓存 — FlImageCache

基于 `flutter_cache_manager` 的网络图片磁盘+内存缓存管理。

```dart
FlImageCache.instance.getSizeStr(); // "1.23 MB"
await FlImageCache.instance.clear();
```

## 22. 统一图片组件 — FlImageView

一个组件搞定所有图片类型：网络图、Asset、SVG（Asset / 文件 / 网络 / 字符串）。

```dart
FlImageView.network(imageUrl: 'https://example.com/img.png');
FlImageView.svgAsset(name: 'assets/icon.svg');
FlImageView.svgString(string: '<svg>...</svg>');
```

## 23. 扩展方法

**String 扩展：** `.md5`、`.sha256`、`.base64Encode`、`.formatWithSeparator()`、`.formatPercent()`、`.toDecimal`、`.toDateTime()` 等。

**DateTime 扩展：** `.formatDate(format:)`、`.quarter`、`.daysInMonth`、`.startOfDay`、`.endOfMonth`、`.isToday`、`.isLeapYear`、`.age`、`.ymd`、`.hms` 等。

## 24. 依赖清单

| 包 | 用途 |
|------|------|
| `android_id` | Android 设备 ID |
| `app_settings` | 系统设置跳转 |
| `cached_network_image` | 网络图片缓存 |
| `crypto` | 哈希 / HMAC |
| `decimal` | 高精度数值运算 |
| `device_info_plus` | 设备信息 |
| `flutter_cache_manager` | 文件缓存管理 |
| `flutter_inappwebview` | 应用内 WebView |
| `flutter_secure_storage` | 安全存储 |
| `flutter_svg` | SVG 渲染 |
| `image_picker` | 相机/相册 |
| `intl` | 国际化 / 格式化 |
| `jiffy` | 日期时间解析 |
| `local_auth` | 生物识别 |
| `meta` | 注解 |
| `package_info_plus` | 包信息 |
| `path` | 路径拼接 |
| `path_provider` | 系统目录 |
| `permission_handler` | 运行时权限 |
| `share_plus` | 系统分享 |
| `shared_preferences` | 轻量存储 |
| `url_launcher` | URL 启动 |
| `uuid` | UUID 生成 |
