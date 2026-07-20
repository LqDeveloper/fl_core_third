# fl_core_third

Flutter 第三方能力聚合包 —— 统一封装设备信息、存储、加密、WebView、图片加载、日期/数值格式化等常见场景，提供类型安全且 API 风格一致的调用入口。

> 所有公开 API 均通过 `fl_core_third.dart` 导出。使用前只需 `import 'package:fl_core_third/fl_core_third.dart';`

---

## 目录

1. [应用初始化 — FlThirdInit](#1-应用初始化--flthirdinit)
2. [应用路径 — FlPath](#2-应用路径--flpath)
3. [轻量存储 — FlSPUtils（SharedPreferences）](#3-轻量存储--flsputilssharedpreferences)
4. [安全存储 — FlFSUtils（FlutterSecureStorage）](#4-安全存储--flfsutilsfluttersecurestorage)
5. [设备信息 — FlDeviceInfoManager](#5-设备信息--fldeviceinfomanager)
6. [包信息 — FlPackageInfoManager](#6-包信息--flpackageinfomanager)
7. [设备唯一标识 — FlDeviceIdManager](#7-设备唯一标识--fldeviceidmanager)
8. [URL 启动 — FlUrlLauncherUtils](#8-url-启动--flurllauncherutils)
9. [分享 — FlShareUtils](#9-分享--flshareutils)
10. [系统设置跳转 — FlSettingUtils](#10-系统设置跳转--flsettingutils)
11. [高精度数值 — FlDecimalUtils](#11-高精度数值--fldecimalutils)
12. [数字格式化 — FlNumFormatUtils](#12-数字格式化--flnumformaturils)
13. [日期时间 — FlDateTimeUtils](#13-日期时间--fldatetimeutils)
14. [生物识别 — FlLocalAuthUtils](#14-生物识别--fllocalauthutils)
15. [加密工具 — FlCryptoUtils](#15-加密工具--flcryptoutils)
16. [文件操作 — FlFileUtils](#16-文件操作--flfileutils)
17. [相机相册工具 — FlCameraPhotoUtils](#17-相机相册工具--flcameraphotoutils)
18. [WebSocket 连接管理器 — FlWebSocketManager](#18-websocket-连接管理器--flwebsocketmanager)
19. [WebView 组件 — FlWebView](#19-webview-组件--flwebview)
20. [WebView 管理器 — FlWebViewManager](#20-webview-管理器--flwebviewmanager)
21. [图片缓存 — AppImageCache](#21-图片缓存--appimagecache)
22. [统一图片组件 — ImageView](#22-统一图片组件--imageview)
23. [扩展方法](#23-扩展方法)
24. [依赖清单](#24-依赖清单)

---

## 1. 应用初始化 — FlThirdInit

统一初始化路径、存储、设备信息等模块。**建议在 `main()` 中最早调用。**

```dart
import 'package:fl_core_third/fl_core_third.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FlThirdInit.init();   // 并发初始化 FlPath / FlSPUtils / FlFSUtils / FlDeviceInfoManager / FlPackageInfoManager
  runApp(MyApp());
}
```

### API 清单

| 方法 | 返回 | 说明 |
|------|------|------|
| `init()` | `Future<void>` | 并发初始化全部模块，异常只打日志不抛错 |

---

## 2. 应用路径 — FlPath

获取系统缓存目录和应用文档目录路径（基于 `path_provider`）。

### 使用前提

```dart
await FlPath.initPath();
```

### API 清单

| 成员 | 类型 | 说明 |
|------|------|------|
| `initPath()` | `Future` (static) | 初始化并缓存缓存目录和文档目录路径 |
| `cacheDir` | `String?` (static getter) | 临时/缓存目录绝对路径 |
| `appDocDir` | `String?` (static getter) | 应用文档目录绝对路径 |
| `getTempDir()` | `Future<String?>` (static) | 直接获取临时目录路径（不依赖缓存） |
| `getAppDocDir()` | `Future<String?>` (static) | 直接获取文档目录路径（不依赖缓存） |

```dart
await FlPath.initPath();
print(FlPath.cacheDir);   // /var/.../tmp/...
print(FlPath.appDocDir);  // /var/.../Documents/
```

---

## 3. 轻量存储 — FlSPUtils（SharedPreferences）

基于 `shared_preferences` 的键值对存储，支持 String / bool / int / double / String List / JSON Map。

### 使用前提

```dart
await FlSPUtils.initSP();
```

### API 清单

| 方法 | 返回 | 说明 |
|------|------|------|
| `initSP()` | `Future<void>` | 初始化 SharedPreferences 实例 |
| `hasKey(key)` | `bool` | 判断 key 是否存在 |
| `putString(key, value)` | `Future<bool>` | 写入字符串 |
| `getString(key, {defValue})` | `String` | 读取字符串 |
| `putBool(key, value)` | `Future<bool>` | 写入布尔值 |
| `getBool(key, {defValue})` | `bool` | 读取布尔值 |
| `putInt(key, value)` | `Future<bool>` | 写入整数 |
| `getInt(key, {defValue})` | `int` | 读取整数 |
| `putDouble(key, value)` | `Future<bool>` | 写入浮点数 |
| `getDouble(key, {defValue})` | `double` | 读取浮点数 |
| `putStringList(key, value)` | `Future<bool>` | 写入字符串列表 |
| `getStringList(key, {defValue})` | `List<String>` | 读取字符串列表 |
| `putStringMap(key, value)` | `Future<bool>` | JSON 序列化写入 Map |
| `getStringMap(key, {defValue})` | `Map` | 读取 JSON 解析为 Map |
| `remove(key)` | `Future<bool>` | 删除键值对 |
| `clear()` | `Future<bool>` | 清空全部 |
| `forEach(callback)` | `void` | 遍历所有键值对 |
| `allKayValueMap` | `Map<String, dynamic>` | 获取全部数据的 Map 副本 |

```dart
await FlSPUtils.putString('token', 'abc123');
final token = FlSPUtils.getString('token');       // "abc123"
final exists = FlSPUtils.hasKey('token');          // true
await FlSPUtils.remove('token');
```

---

## 4. 安全存储 — FlFSUtils（FlutterSecureStorage）

基于 `flutter_secure_storage` 的加密存储（Android EncryptedSharedPreferences / iOS Keychain）。API 风格与 SPUtils 对齐。

### 使用前提

```dart
await FlFSUtils.initFS();
```

### API 清单

| 方法 | 返回 | 说明 |
|------|------|------|
| `initFS()` | `Future<void>` | 初始化安全存储实例 |
| `putString(key, value)` | `Future<bool>` | 写入加密字符串 |
| `getString(key, {defValue})` | `Future<String>` | 读取加密字符串 |
| `putBool(key, value)` | `Future<bool>` | 写入布尔值（存为 "true"/"false"） |
| `getBool(key, {defValue})` | `Future<bool>` | 读取布尔值 |
| `putInt(key, value)` | `Future<bool>` | 写入整数 |
| `getInt(key, {defValue})` | `Future<int>` | 读取整数 |
| `putDouble(key, value)` | `Future<bool>` | 写入浮点数 |
| `getDouble(key, {defValue})` | `Future<double>` | 读取浮点数 |
| `putStringMap(key, value)` | `Future<bool>` | JSON 序列化加密写入 Map |
| `getStringMap(key, {defValue})` | `Future<Map<String, dynamic>>` | 读取解密 JSON |
| `containsKey(key)` | `Future<bool>` | 判断 key 是否存在 |
| `remove(key)` | `Future<bool>` | 删除键值对 |
| `deleteAll()` | `Future<bool>` | 清空全部 |
| `readAll()` | `Future<Map<String, String>>` | 读取全部键值对 |

```dart
await FlFSUtils.putString('refresh_token', 'xyz789');
final refreshToken = await FlFSUtils.getString('refresh_token');
```

---

## 5. 设备信息 — FlDeviceInfoManager

基于 `device_info_plus` 获取双端对齐的设备信息，包括型号、系统版本、设备类型、指纹等。

### 使用前提

```dart
await FlDeviceInfoManager.initInfo();
// 或直接调用 getDeviceInfo() 自动触发初始化
```

### 数据模型：FlDeviceInfo

| 字段 | 类型 | 说明 |
|------|------|------|
| `osType` | `String` | 系统类型 "Android" / "iOS" |
| `osVersion` | `String` | 系统版本，如 "14" / "17.4.1" |
| `deviceName` | `String` | 设备名称 |
| `deviceModel` | `String` | 设备型号，如 "iPhone 15 Pro" / "Pixel 8" |
| `brand` | `String` | 品牌，如 "google" / "Apple" |
| `hardwareId` | `String` | 硬件底层代号 |
| `deviceType` | `FlDeviceType` | 设备类型枚举（phone / tablet / desktop / tv / wearable / unknown） |
| `isPhysicalDevice` | `bool` | 是否为真机 |
| `systemLanguage` | `String` | 系统语言 |
| `timezone` | `String` | 时区 |
| `fingerPrintId` | `String` | 设备指纹 |
| `deviceId` | `String` | 设备唯一 ID（Android ID / IDFV） |
| `isIOS` | `bool` | 是否为 iOS |
| `isAndroid` | `bool` | 是否为 Android |

### 设备类型枚举：FlDeviceType

| 值 | 说明 |
|------|------|
| `FlDeviceType.phone` | 手机（默认） |
| `FlDeviceType.tablet` | 平板 |
| `FlDeviceType.desktop` | 桌面设备 |
| `FlDeviceType.tv` | 电视 |
| `FlDeviceType.wearable` | 可穿戴设备 |
| `FlDeviceType.unknown` | 未知 |

### API 清单

| 方法 | 返回 | 说明 |
|------|------|------|
| `initInfo()` | `Future<void>` | 预初始化设备信息缓存 |
| `getDeviceInfo()` | `Future<FlDeviceInfo>` | 获取设备信息（首次调用自动初始化） |
| `deviceInfo` | `FlDeviceInfo?` | 缓存的设备信息（只读） |

```dart
await DeviceInfoManager.initInfo();
final info = FlDeviceInfoManager.deviceInfo!;
print(info.osType);       // "Android"
print(info.deviceModel);  // "Pixel 8"
print(info.deviceType);   // DeviceType.phone
```

---

## 6. 包信息 — FlPackageInfoManager

基于 `package_info_plus` 获取 App 包信息。

### 数据模型：FlAppPackageInfo

| 字段 | 类型 | 说明 |
|------|------|------|
| `appName` | `String` | App 显示名称 |
| `packageName` | `String` | 包名 / Bundle Identifier |
| `version` | `String` | 版本号 |
| `buildNumber` | `String` | Build 号 |
| `buildSignature` | `String` | 构建签名（仅 Android） |
| `installerStore` | `String` | 安装来源（仅 Android） |

### API 清单

| 方法 | 返回 | 说明 |
|------|------|------|
| `initInfo()` | `Future<void>` | 预初始化包信息缓存 |
| `getPackageInfo()` | `Future<FlAppPackageInfo>` | 获取包信息 |
| `deviceInfo` | `FlAppPackageInfo?` | 缓存的包信息（只读） |

```dart
final pkg = await FlPackageInfoManager.getPackageInfo();
print(pkg.version);     // "1.2.3"
print(pkg.packageName); // "com.example.app"
```

---

## 7. 设备唯一标识 — FlDeviceIdManager

确保设备 ID 在 App 重装后不改变。

| 平台 | 方案 |
|------|------|
| Android | 使用 Android ID（签名密钥作用域，卸载重装不变） |
| iOS | 首次启动生成 UUID v4 → 写入 Keychain；后续读取同一 UUID |

### 使用前提

```dart
await FlFSUtils.initFS();   // FlDeviceIdManager 内部依赖 FlFSUtils (iOS Keychain)
```

### API 清单

| 方法 | 返回 | 说明 |
|------|------|------|
| `getDeviceId()` | `Future<String>` | 获取持久化设备唯一标识符 |

```dart
await FlFSUtils.initFS();
final deviceId = await FlDeviceIdManager.getDeviceId();
print(deviceId);  // Android ID 或 Keychain 持久化 UUID
```

---

## 8. URL 启动 — FlUrlLauncherUtils

基于 `url_launcher`，支持应用内 WebView 和外部跳转两种模式。

### API 清单

| 方法 | 返回 | 说明 |
|------|------|------|
| `canLaunchUrl(uriStr)` | `Future<bool>` | 检查 URL 是否能被打开 |
| `launchInApp(uriStr)` | `Future<bool>` | 在应用内 WebView 中打开 URL |
| `launchInExternalApp(uriStr)` | `Future<bool>` | 在外部浏览器或系统应用中打开 |

```dart
final launcher = FlUrlLauncherUtils();
await launcher.launchInApp('https://example.com');
await launcher.launchInExternalApp('tel:10086');
await launcher.launchInExternalApp('mailto:test@example.com');
```

---

## 9. 分享 — FlShareUtils

基于 `share_plus`，支持文本、URI、文件等多种分享方式。

### API 清单

```dart
FlShareUtils.share(
  text: '分享内容',
  subject: '主题',
  uri: Uri.parse('https://example.com'),
  files: [XFile('/path/to/file.pdf')],
  sharePositionOrigin: rect,  // iPad 需要
);
```

### 参数说明

| 参数 | 类型 | 说明 |
|------|------|------|
| `text` | `String?` | 分享文本 |
| `subject` | `String?` | 主题（邮件等场景） |
| `title` | `String?` | 分享弹窗标题 |
| `uri` | `Uri?` | 分享 URL |
| `files` | `List<XFile>?` | 分享文件列表 |
| `previewThumbnail` | `XFile?` | 预览缩略图 |
| `sharePositionOrigin` | `Rect?` | 分享弹窗位置（iPad 必须） |
| `fileNameOverrides` | `List<String>?` | 文件名覆盖 |
| `downloadFallbackEnabled` | `bool` | 下载回退（默认 true） |
| `mailToFallbackEnabled` | `bool` | 邮件回退（默认 true） |

---

## 10. 系统设置跳转 — FlSettingUtils

基于 `app_settings`，提供一键跳转到各系统设置页的能力。

### API 清单

| 方法 | 说明 |
|------|------|
| `openWifi()` | WiFi 设置 |
| `openLocation()` | 位置服务设置 |
| `openSecurity()` | 安全设置 |
| `openLockAndPassword()` | 锁屏与密码设置 |
| `openSettings()` | 系统设置主页 |
| `openBluetooth()` | 蓝牙设置 |
| `openDataRoaming()` | 数据漫游设置 |
| `openDate()` | 日期和时间设置 |
| `openDisplay()` | 显示设置 |
| `openNotification()` | 通知设置 |
| `openSound()` | 声音设置 |
| `openInternalStorage()` | 内部存储设置 |
| `openBatteryOptimization()` | 电池优化设置 |
| `openNFC()` | NFC 设置 |
| `openVPN()` | VPN 设置（新任务） |
| `openDevice()` | 设备信息设置（新任务） |
| `openAccessibility()` | 辅助功能设置（新任务） |
| `openDeveloper()` | 开发者选项（新任务） |
| `openHotspot()` | 热点设置（新任务） |
| `openAPN()` | APN 设置（新任务） |
| `openAlarm()` | 闹钟设置（新任务） |
| `openSubscriptions()` | 订阅管理（新任务） |
| `openCamera()` | 相机设置 |
| `openAppSettings()` | 当前应用设置 |
| `openSettingsByType(type, {asAnotherTask})` | 通用——根据 AppSettingsType 打开指定页面 |

```dart
await FlSettingUtils.openWifi();
await FlSettingUtils.openNotification();
await FlSettingUtils.openBatteryOptimization();
```

---

## 11. 高精度数值 — FlDecimalUtils

基于 `decimal` 包的 Decimal 类型，避免浮点数精度问题，适合金额、比例等场景。

### API 清单

**解析**

| 方法 | 返回 | 说明 |
|------|------|------|
| `parse(number)` | `Decimal` | 字符串解析为 Decimal，失败返回 Decimal.zero |
| `tryParse(number)` | `Decimal?` | 尝试解析，失败返回 null |
| `parseDouble(number)` | `Decimal` | double 解析为 Decimal |
| `tryParseDouble(number)` | `Decimal?` | double 尝试解析 |

**比较**

| 方法 | 返回 | 说明 |
|------|------|------|
| `max(a, b)` | `String?` | 较大值 |
| `min(a, b)` | `String?` | 较小值 |
| `isZero(number)` | `bool` | 是否为 0 |
| `lessThan(a, b)` | `bool` | a < b |
| `greatThan(a, b)` | `bool` | a > b |

**四则运算**

| 方法 | 返回 | 说明 |
|------|------|------|
| `add(a, b)` | `String` | 加法 |
| `subtract(a, b)` | `String` | 减法 |
| `multiply(a, b)` | `String` | 乘法 |
| `divide(a, b, {precision, defaultResult})` | `String` | 除法（precision 默认 18） |
| `pow(a, {exponent, precision})` | `String` | 幂运算 |
| `shift(a, {value})` | `String` | 小数点移位 |

**范围与舍入**

| 方法 | 返回 | 说明 |
|------|------|------|
| `clamp(a, {min, max})` | `String` | 限制在 [min, max] 区间 |
| `floor(a, {scale})` | `String` | 向下取整 |
| `ceil(a, {scale})` | `String` | 向上取整 |
| `round(a, {scale})` | `String` | 四舍五入 |

```dart
final sum = FlDecimalUtils.add('0.1', '0.2');     // "0.3"
final q   = FlDecimalUtils.divide('10', '3', precision: 2); // "3.33"
final r   = FlDecimalUtils.round('3.14159', scale: 2);       // "3.14"
```

---

## 12. 数字格式化 — FlNumFormatUtils

基于 `intl` + `decimal`，提供千分位、百分比、紧凑、科学计数法、货币、有效数字等多种格式化能力。

### 舍入模式枚举：FlRoundingMode

| 值 | 说明 |
|------|------|
| `FlRoundingMode.truncate` | 截断（直接去掉小数） |
| `FlRoundingMode.round` | 四舍五入 |
| `FlRoundingMode.ceil` | 向上取整 |
| `FlRoundingMode.floor` | 向下取整 |

### API 清单

**基础格式化**

| 方法 | 返回 | 说明 |
|------|------|------|
| `formatWithSeparate(numStr, {decimalDigits, defVal, roundingMode})` | `String` | 千位分隔符格式化，如 `1234567.89` → `1,234,567.89` |
| `format(numStr, {decimalDigits, defVal, roundingMode})` | `String` | 普通格式化（无千分位） |
| `formatTruncated(numStr, {decimalDigits, defVal})` | `String` | 截断格式化（不四舍五入） |

**百分比 / 紧凑 / 科学计数法**

| 方法 | 返回 | 说明 |
|------|------|------|
| `formatPercent(numStr, {decimalDigits, defVal, roundingMode})` | `String` | 百分比，如 `0.1234` → `12.34%` |
| `formatCompactNumber(numStr, {defVal})` | `String` | 紧凑格式，如 `1234567` → `1.2M` |
| `formatScientific(numStr, {defVal})` | `String` | 科学计数法，如 `1234567` → `1.234567E6` |

**货币**

| 方法 | 返回 | 说明 |
|------|------|------|
| `formatCurrency(numStr, {symbol, defVal, locale, decimalDigits, roundingMode})` | `String` | 货币格式，如 `$1,234.56` |
| `formatCompactCurrency(numStr, {symbol, defVal, locale})` | `String` | 紧凑货币格式，如 `$1.2M` |

**有效数字**

| 方法 | 返回 | 说明 |
|------|------|------|
| `formatValidNumbers(value, {maxCount, defValue})` | `String` | 保留 maxCount 位有效小数位，如 `0.00001234567` → `0.00001234` |

```dart
FlNumFormatUtils.formatWithSeparate('1234567.89');           // "1,234,567.89"
FlNumFormatUtils.formatPercent('0.1234');                     // "12.34%"
FlNumFormatUtils.formatCompactNumber('1234567');              // "1.2M"
FlNumFormatUtils.formatCurrency('1234.56', symbol: '\$');      // "$1,234.56"
FlNumFormatUtils.formatValidNumbers('0.00001234567');          // "0.00001234"
```

---

## 13. 日期时间 — FlDateTimeUtils

基于 `jiffy` 封装，提供日期解析、格式化、计算和信息查询。

### API 清单

| 方法 | 返回 | 说明 |
|------|------|------|
| `parse(dateStr)` | `DateTime?` | 解析日期字符串为 DateTime |
| `formatDate(dateTime, {format})` | `String?` | DateTime 按格式字符串格式化 |
| `formatDateStr(dateStr, {format})` | `String?` | 日期字符串解析后格式化 |
| `format(dateStr, {format})` | `String?` | 日期字符串直接格式化（Jiffy 原生） |
| `millisecondsSinceEpoch(dateStr)` | `int` | 毫秒时间戳 |
| `quarter(dateStr)` | `int` | 季度（1–4） |
| `dayOfWeek(dateStr)` | `int` | 星期几（1=周一 … 7=周日） |
| `daysInMonth(dateStr)` | `int` | 当月天数（28–31） |
| `dayOfYear(dateStr)` | `int` | 年中的第几天（1–366） |
| `weekOfYear(dateStr)` | `int` | 年中的第几周（1–53） |
| `addDuration(dateStr, {duration})` | `DateTime?` | 增加 Duration |
| `subtractDuration(dateStr, {duration})` | `DateTime?` | 减去 Duration |

```dart
final dt = FlDateTimeUtils.parse('2023-12-25');
final str = FlDateTimeUtils.formatDate(DateTime.now(), format: 'yyyy-MM-dd');
final q   = FlDateTimeUtils.quarter('2023-12-25');          // 4
final dow = FlDateTimeUtils.dayOfWeek('2023-12-25');         // 1（周一）
```

### 支持的格式占位符

| 占位符 | 说明 | 示例 |
|--------|------|------|
| `yyyy` | 四位数年份 | 2025 |
| `yy` | 两位数年份 | 25 |
| `MM` | 两位数月份 | 01 |
| `dd` | 两位数日期 | 15 |
| `HH` | 两位数小时（24h） | 14 |
| `mm` | 两位数分钟 | 30 |
| `ss` | 两位数秒 | 05 |
| `SSS` | 毫秒 | 123 |

---

## 14. 生物识别 — FlLocalAuthUtils

基于 `local_auth` 封装，提供指纹 / 面部 / 虹膜识别能力。

### 平台配置

**Android** — `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC" />
```

**iOS** — `ios/Runner/Info.plist`:
```xml
<key>NSFaceIDUsageDescription</key>
<string>此应用使用面部识别进行安全认证</string>
```

### API 清单

| 方法 | 返回 | 说明 |
|------|------|------|
| `isDeviceSupported()` | `Future<bool>` | 设备是否支持生物识别 |
| `canCheckBiometrics()` | `Future<bool>` | 是否有已录入的生物识别方式 |
| `getAvailableBiometrics()` | `Future<List<BiometricType>>` | 获取已有生物识别类型列表 |
| `getAvailableBiometricsText()` | `Future<List<String>>` | 获取中文描述的已有类型 |
| `authenticate({localizedReason, ...})` | `Future<FlAuthResult>` | 执行认证 |
| `quickAuth([reason])` | `Future<bool>` | 快速认证（仅返回成功/失败） |
| `getCapability()` | `Future<FlBiometricCapability>` | 获取能力摘要 |
| `canAuthenticate()` | `Future<bool>` | 综合判断能否认证 |
| `stopAuthentication()` | `Future<bool>` | 取消认证流程 |

### 认证结果模型：FlAuthResult

| 字段/方法 | 类型 | 说明 |
|-----------|------|------|
| `isSuccess` | `bool` | 是否成功 |
| `isFailure` | `bool` | 是否失败 |
| `message` | `String?` | 错误消息 |
| `errorType` | `FlAuthErrorType?` | 错误类型 |

### 错误类型枚举：FlAuthErrorType

`notSupported` / `notAvailable` / `notEnrolled` / `lockedOut` / `permanentlyLockedOut` / `biometricOnlyNotSupported` / `userCancel` / `userFallback` / `systemCancel` / `invalidContext` / `unknown`

### FlBiometricCapability 模型

| 字段/方法 | 类型 | 说明 |
|-----------|------|------|
| `isSupported` | `bool` | 设备是否支持 |
| `canCheck` | `bool` | 是否能检测 |
| `availableTypes` | `List<BiometricType>` | 已有类型 |
| `supportsFingerprint` | `bool` | 是否支持指纹 |
| `supportsFace` | `bool` | 是否支持面部 |
| `supportsIris` | `bool` | 是否支持虹膜 |
| `hasAnyBiometric` | `bool` | 是否有可用方式 |
| `typesDescription` | `String` | 可读的类型描述 |

```dart
final result = await FlLocalAuthUtils.authenticate(
  localizedReason: '请验证身份以访问敏感信息',
);
if (result.isSuccess) { /* 认证成功 */ }

final ok = await FlLocalAuthUtils.quickAuth();   // 快速版
```

---

## 15. 加密工具 — FlCryptoUtils

基于 `crypto` 包，提供哈希、HMAC、Base64、十六进制转换和防时序比较。

### 算法枚举：FlCryptoAlgorithm

`md5` / `sha1` / `sha256` / `sha512`

### API 清单

**哈希**

| 方法 | 返回 | 说明 |
|------|------|------|
| `md5(input)` | `String` | MD5 哈希（32 位） |
| `sha1(input)` | `String` | SHA-1 哈希（40 位） |
| `sha256(input)` | `String` | SHA-256 哈希（64 位） |
| `sha512(input)` | `String` | SHA-512 哈希（128 位） |
| `convertHash(input, algorithm)` | `Digest` | 指定算法的哈希 Digest |

**HMAC**

| 方法 | 返回 | 说明 |
|------|------|------|
| `hmac(key, message, {algorithm})` | `String` | HMAC 签名，默认 SHA-256 |

**十六进制 / Base64**

| 方法 | 返回 | 说明 |
|------|------|------|
| `hexDecode(hex)` | `List<int>` | 十六进制 → 字节列表 |
| `hexEncode(bytes)` | `String` | 字节列表 → 十六进制 |
| `base64Encode(input)` | `String` | Base64 编码 |
| `base64Decode(input)` | `String` | Base64 解码 |
| `base64UrlEncode(input)` | `String` | URL 安全 Base64 编码 |
| `base64UrlDecode(input)` | `String` | URL 安全 Base64 解码 |
| `base64EncodeBytes(bytes)` | `String` | 字节数组 Base64 编码 |
| `base64DecodeBytes(input)` | `List<int>` | Base64 解码为字节数组 |

**安全比较**

| 方法 | 返回 | 说明 |
|------|------|------|
| `secureCompare(a, b)` | `bool` | 常量时间比较，防时序攻击 |

```dart
FlCryptoUtils.md5('hello');                                   // "5d41402abc4b2a76b9719d911017c592"
FlCryptoUtils.sha256('hello');                                // SHA-256 哈希
FlCryptoUtils.hmac('secret', 'hello');                         // HMAC-SHA256
FlCryptoUtils.base64Encode('hello');                           // "aGVsbG8="
FlCryptoUtils.secureCompare(hashA, hashB);                     // 防时序攻击比较
```

---

## 16. 文件操作 — FlFileUtils

提供文件读写、目录创建、缓存清理、文件大小格式化等操作。

### API 清单

**目录获取**

| 方法 | 返回 | 说明 |
|------|------|------|
| `getTempDir()` | `Future<String?>` | 临时目录路径 |
| `getAppDocDir()` | `Future<String?>` | 文档目录路径 |

**文件读写**

| 方法 | 返回 | 说明 |
|------|------|------|
| `readStringDir(filePath)` | `Future<String?>` | 读取文件内容字符串 |
| `writeJsonToFile(obj, filePath)` | `Future<File?>` | JSON 序列化写入文件 |
| `createFile(filePath)` | `Future<bool>` | 创建文件（含父目录） |
| `deleteFile(filePath)` | `Future<bool>` | 删除文件 |
| `deleteDir(file)` | `Future<void>` | 递归删除文件或目录树 |

**目录创建**

| 方法 | 返回 | 说明 |
|------|------|------|
| `createDir(path)` | `Directory?` | 同步创建目录 |
| `createDirSync(path)` | `Future<Directory?>` | 异步创建目录 |

**路径拼接**

| 方法 | 返回 | 说明 |
|------|------|------|
| `getTempPath({fileName, dirName})` | `Future<String>` | 拼接临时目录下路径 |
| `getAppDocPath({fileName, dirName})` | `Future<String>` | 拼接文档目录下路径 |
| `getStoragePath({fileName, dirName})` | `Future<String>` | 拼接外部存储下路径 |

**子目录创建**

| 方法 | 返回 | 说明 |
|------|------|------|
| `createTempDir(dirName)` | `Future<Directory?>` | 在临时目录下创建子目录 |
| `createAppDocDir(dirName)` | `Future<Directory?>` | 在文档目录下创建子目录 |
| `createStorageDir(dirName)` | `Future<Directory?>` | 在外部存储下创建子目录 |
| `createSupportDir(dirName)` | `Future<Directory?>` | 在支持目录下创建子目录 |

**缓存管理**

| 方法 | 返回 | 说明 |
|------|------|------|
| `loadCacheDirSize()` | `Future<double>` | 临时目录总大小（字节） |
| `clearCacheDir()` | `Future<void>` | 清空临时目录 |

**文件大小格式化**

| 方法 | 返回 | 说明 |
|------|------|------|
| `getTotalSizeOfFilesInDir(file)` | `Future<double>` | 递归计算文件/目录总大小 |
| `formatSize(value)` | `String` | 字节 → 可读格式，如 `2048` → `"2.00 KB"` |

```dart
await FileUtils.createFile('/path/to/file.txt');
final size = FileUtils.formatSize(2048);          // "2.00 KB"
await FileUtils.clearCacheDir();
```

---

## 17. 相机相册工具 — FlCameraPhotoUtils

基于 `image_picker` + `permission_handler`，提供相机 / 相册的权限检查与请求、图片 / 视频资源获取、文件大小格式化等能力。所有方法均为静态方法。

> 本工具类不依赖 `FlThirdInit.init()` 预初始化，可直接调用。

### ⚠️ 原生平台权限配置要求

**iOS — `ios/Runner/Info.plist`**:

```xml
<key>NSCameraUsageDescription</key>
<string>需要使用相机拍照或录制视频</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>需要访问相册以选择图片或视频</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>需要保存图片到相册</string>
```

**Android — `android/app/src/main/AndroidManifest.xml`**:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />
```

### API 清单

**权限检查与请求**

| 方法 | 返回 | 说明 |
|------|------|------|
| `checkCameraPermission()` | `Future<PermissionStatus>` | 检查相机权限状态 |
| `checkPhotosPermission()` | `Future<PermissionStatus>` | 检查相册权限状态 |
| `checkPhotosAddOnlyPermission()` | `Future<PermissionStatus>` | 检查 iOS 相册"仅添加"权限（14+） |
| `requestCameraPermission()` | `Future<PermissionStatus>` | 请求相机权限 |
| `requestPhotosPermission()` | `Future<PermissionStatus>` | 请求相册权限 |
| `requestPhotosAddOnlyPermission()` | `Future<PermissionStatus>` | 请求 iOS 相册"仅添加"权限 |
| `checkAndRequestCameraPermission()` | `Future<bool>` | 检查并请求相机权限（返回是否最终获得授权） |
| `checkAndRequestPhotosPermission()` | `Future<bool>` | 检查并请求相册权限（返回是否最终获得授权） |
| `getPermissionStatusDescription(status)` | `String` | 权限状态转中文描述 |
| `openAppSettings()` | `Future<void>` | 打开系统设置页面 |
| `isCameraAvailable()` | `bool` | 检查当前平台是否支持相机 |

**图片获取**

| 方法 | 返回 | 说明 |
|------|------|------|
| `pickImageFromCamera({imageQuality, maxWidth, maxHeight, preferredCameraDevice})` | `Future<XFile?>` | 从相机拍照获取图片 |
| `pickImageFromGallery({imageQuality, maxWidth, maxHeight})` | `Future<XFile?>` | 从相册选取图片 |
| `pickMultipleImages({imageQuality, maxWidth, maxHeight, limit})` | `Future<List<XFile>>` | 从相册选取多张图片 |

**视频获取**

| 方法 | 返回 | 说明 |
|------|------|------|
| `pickVideoFromCamera({maxDuration, preferredCameraDevice})` | `Future<XFile?>` | 从相机录制视频 |
| `pickVideoFromGallery({maxDuration})` | `Future<XFile?>` | 从相册选取视频 |

**文件工具**

| 方法 | 返回 | 说明 |
|------|------|------|
| `xFileToFile(xFile)` | `File` | XFile 转换为 File |
| `getFileSize(xFile)` | `Future<int>` | 获取文件大小（字节） |
| `formatFileSize(bytes)` | `String` | 格式化字节数为可读字符串（B / KB / MB / GB / TB） |
| `getReadableFileSize(xFile)` | `Future<String>` | 获取文件大小的可读格式 |

### 异常类型：FlCameraPhotoExceptionType

| 值 | 说明 |
|------|------|
| `cameraPermissionDenied` | 相机权限未获得 |
| `photosPermissionDenied` | 相册权限未获得 |
| `cameraImagePickFailed` | 从相机获取图片失败 |
| `galleryImagePickFailed` | 从相册获取图片失败 |
| `multipleImagesPickFailed` | 从相册获取多张图片失败 |
| `cameraVideoPickFailed` | 从相机录制视频失败 |
| `galleryVideoPickFailed` | 从相册获取视频失败 |
| `fileOperationFailed` | 文件操作失败 |

### 异常类：FlCameraPhotoException

| 工厂构造器 | 说明 |
|------|------|
| `FlCameraPhotoException.cameraPermissionDenied()` | 相机权限未获得 |
| `FlCameraPhotoException.photosPermissionDenied()` | 相册权限未获得 |
| `FlCameraPhotoException.cameraImagePickFailed(e)` | 相机拍照失败 |
| `FlCameraPhotoException.galleryImagePickFailed(e)` | 相册选图失败 |
| `FlCameraPhotoException.multipleImagesPickFailed(e)` | 多图选取失败 |
| `FlCameraPhotoException.cameraVideoPickFailed(e)` | 相机录像失败 |
| `FlCameraPhotoException.galleryVideoPickFailed(e)` | 相册选视频失败 |
| `FlCameraPhotoException.fileOperationFailed(op, e)` | 文件操作失败 |

```dart
// 拍照
final photo = await FlCameraPhotoUtils.pickImageFromCamera();
if (photo != null) {
  final file = FlCameraPhotoUtils.xFileToFile(photo);
  final size = await FlCameraPhotoUtils.getReadableFileSize(photo);
  print('拍照完成，大小: $size');
}

// 选多图
final images = await FlCameraPhotoUtils.pickMultipleImages(limit: 9);
for (final img in images) {
  print('选中: ${img.path}');
}

// 录制视频
final video = await FlCameraPhotoUtils.pickVideoFromCamera(
  maxDuration: const Duration(seconds: 30),
);
```

---

## 18. WebSocket 连接管理器 — FlWebSocketManager

基于 `web_socket_channel` + `rxdart`，提供 WebSocket 连接管理、自动重连（指数退避 + jitter）、心跳保活、主题订阅 / 取消订阅、消息流与异常流监控等能力。

### 构造参数

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `url` | `String` | — | WebSocket 服务端地址（wss:// 或 ws://） |
| `headers` | `Map<String, String>?` | `null` | 额外请求头（握手阶段附带） |
| `pingInterval` | `Duration` | 30 秒 | 心跳间隔 |
| `pongTimeout` | `Duration` | 10 秒 | 心跳超时（等待 pong 响应的最长时间） |
| `maxReconnectAttempts` | `int` | 10 | 最大重连次数 |
| `reconnectBaseDelay` | `Duration` | 2 秒 | 重连基础延迟 |
| `reconnectMaxDelay` | `Duration` | 30 秒 | 重连最大延迟（指数退避上限） |
| `topicField` | `String` | `"topic"` | 消息中标识"主题"的字段名 |
| `pingMessage` | `Map<String, dynamic>` | `{"type": "ping"}` | 心跳 ping 消息体 |
| `pongMessage` | `Map<String, dynamic>` | `{"type": "pong"}` | 心跳 pong 消息体 |
| `subscribeActionType` | `String` | `"subscribe"` | 订阅指令的 type 值 |
| `unsubscribeActionType` | `String` | `"unsubscribe"` | 取消订阅指令的 type 值 |

### API 清单

**连接与断开**

| 方法 | 返回 | 说明 |
|------|------|------|
| `connect()` | `Future<void>` | 建立 WebSocket 连接，成功后自动启动心跳和消息监听 |
| `disconnect({code, reason})` | `Future<void>` | 断开 WebSocket 连接（code 默认 1000） |
| `reconnect()` | `Future<void>` | 立即断开并重新建立连接 |

**发送消息**

| 方法 | 返回 | 说明 |
|------|------|------|
| `send(message)` | `void` | 发送 JSON Map 消息（自动 jsonEncode） |
| `sendRaw(message)` | `void` | 发送原始字符串消息 |
| `sendPing()` | `void` | 手动发送一次心跳 ping |

**订阅 / 取消订阅**

| 方法 | 返回 | 说明 |
|------|------|------|
| `subscribe(topic)` | `void` | 订阅指定主题（重连后自动重新订阅） |
| `unsubscribe(topic)` | `void` | 取消订阅指定主题 |

**状态与流**

| 成员 | 类型 | 说明 |
|------|------|------|
| `status` | `FlWebSocketStatus` | 当前连接状态（synced getter） |
| `isConnected` | `bool` | 是否已连接 |
| `statusStream` | `Stream<FlWebSocketStatus>` | 连接状态流（自动过滤重复值） |
| `messageStream` | `Stream<Map<String, dynamic>?>` | 原始消息流（所有收到的 JSON 消息） |
| `errorStream` | `Stream<FlWebSocketException?>` | 异常流 |

**资源释放**

| 方法 | 返回 | 说明 |
|------|------|------|
| `dispose()` | `void` | 释放所有资源，断开连接并取消所有订阅 |

### 连接状态枚举：FlWebSocketStatus

| 值 | 说明 |
|------|------|
| `disconnected` | 已断开 |
| `connecting` | 正在连接 |
| `connected` | 已连接 |
| `reconnecting` | 正在重连 |

```dart
final manager = FlWebSocketManager(
  url: 'wss://example.com/ws',
);

// 监听状态
manager.statusStream.listen((status) {
  print('状态: $status');
});

// 监听消息
manager.messageStream.listen((data) {
  if (data != null) print('收到: $data');
});

// 监听异常
manager.errorStream.listen((error) {
  print('异常: ${error?.userFriendlyMessage}');
});

// 订阅主题
manager.subscribe('chat');

// 连接
await manager.connect();

// 发送
manager.send({'type': 'hello', 'content': 'Hi'});

// 断开
await manager.disconnect();
```

### 异常类型枚举：FlWebSocketExceptionType

| 值 | 说明 |
|------|------|
| `connectFailed` | 连接失败 |
| `connectionClosed` | 连接已关闭 |
| `sendFailed` | 发送消息失败 |
| `heartbeatTimeout` | 心跳超时 |
| `reconnectExhausted` | 重连次数耗尽 |
| `notConnected` | 未连接 |
| `messageParseFailed` | 消息解析或路由失败 |
| `channelError` | 通道错误 |

### 异常类：FlWebSocketException

| 工厂构造器 | 说明 |
|------|------|
| `FlWebSocketException.connectFailed(error)` | 连接失败 |
| `FlWebSocketException.connectionClosed(code, reason)` | 连接已关闭 |
| `FlWebSocketException.sendFailed(error)` | 发送失败 |
| `FlWebSocketException.heartbeatTimeout()` | 心跳超时 |
| `FlWebSocketException.reconnectExhausted(attempts)` | 重连次数耗尽 |
| `FlWebSocketException.notConnected()` | 未连接 |
| `FlWebSocketException.messageParseFailed(error)` | 消息解析失败 |
| `FlWebSocketException.channelError(error)` | 通道错误 |

| 实例成员 | 类型 | 说明 |
|------|------|------|
| `type` | `FlWebSocketExceptionType` | 异常类型 |
| `message` | `String` | 异常消息 |
| `originalError` | `Object?` | 原始错误对象 |
| `detailedMessage` | `String` | 详细错误信息（含原始错误） |
| `userFriendlyMessage` | `String` | 用户友好错误提示 |

---

## 19. WebView 组件 — FlWebView

基于 `flutter_inappwebview`，提供三个命名构造器分别加载 URL / 本地文件 / HTML 字符串。

### 构造器

| 构造器 | 必填参数 | 说明 |
|--------|----------|------|
| `WebView.url(urlStr: ...)` | `urlStr` | 加载网络 URL |
| `WebView.file(filePath: ...)` | `filePath` | 加载本地 HTML 文件 |
| `WebView.html(html: ..., baseUrl: ...)` | `html` | 加载 HTML 字符串 |

### 滚动 & 缩放参数

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `enableVerticalScroll` | `bool` | `true` | 允许垂直滚动 |
| `verticalScrollBarEnabled` | `bool` | `true` | 显示垂直滚动条 |
| `enableHorizontalScroll` | `bool` | `true` | 允许水平滚动 |
| `horizontalScrollBarEnabled` | `bool` | `true` | 显示水平滚动条 |
| `supportZoom` | `bool` | `false` | 支持双指缩放 |
| `initialScale` | `int?` | `0` | 初始缩放比例 |
| `loadWithOverviewMode` | `bool?` | — | 总览模式（Android） |
| `useWideViewPort` | `bool?` | — | 宽视口（Android） |

### 缓存参数

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `cacheEnabled` | `bool` | `true` | 启用缓存 |
| `keepAlive` | `InAppWebViewKeepAlive?` | — | 跨页面/路由复用 WebView |

### 事件回调

| 回调 | 签名 | 说明 |
|------|------|------|
| `onWebViewCreated` | `(InAppWebViewController?) → void` | WebView 创建完成 |
| `onTitleChanged` | `(controller, title?) → void` | 标题变化 |
| `onLoadStart` | `(controller?, url?) → void` | 页面开始加载 |
| `onLoadStop` | `(controller?, url?) → void` | 页面加载完成 |
| `onProgressChanged` | `(controller?, progress) → void` | 加载进度变化 |
| `onScrollChanged` | `(controller?, x, y) → void` | 滚动位置变化 |
| `shouldOverrideUrlLoading` | `(controller?, action) → NavigationActionPolicy?` | URL 加载拦截 |
| `onReceivedError` | `(controller, request, error) → void` | 加载出错 |
| `onReceivedHttpError` | `(controller, request, response) → void` | HTTP 错误（如 404） |
| `onConsoleMessage` | `(controller, message) → void` | 控制台消息 |
| `onCreateWindow` | `(controller, action) → Future<bool?>` | 新窗口创建 |
| `onCloseWindow` | `(controller) → void` | 窗口关闭 |
| `onLoadResource` | `(controller, resource) → void` | 资源加载 |
| `onPrintRequest` | `(controller, url?, printJob?) → Future<bool?>` | 打印请求 |
| `onReceivedClientCertRequest` | `(controller, challenge) → Future<ClientCertResponse?>` | 客户端证书请求 |
| `onReceivedHttpAuthRequest` | `(controller, challenge) → Future<HttpAuthResponse?>` | HTTP 认证 |
| `onReceivedServerTrustAuthRequest` | `(controller, challenge) → Future<ServerTrustAuthResponse?>` | 服务器信任认证 |

```dart
WebView.url(
  urlStr: 'https://example.com',
  onLoadStart: (controller, url) => print('loading: $url'),
  onLoadStop: (controller, url) => print('loaded: $url'),
);

WebView.html(
  html: '<h1>Hello</h1><p>World</p>',
  baseUrl: 'https://example.com',
);

WebView.file(
  filePath: '/path/to/local.html',
);
```

---

## 20. WebView 管理器 — FlWebViewManager

全局 WebView 配置（单例），提供 Cookie 管理、缓存清理、Android 远程调试开关。

### API 清单

**全局设置**

| 成员 | 类型 | 说明 |
|------|------|------|
| `instance` | `WebViewManager` | 单例 |
| `globalSetting` | `InAppWebViewSettings` | 全局默认 WebView 设置对象 |

**调试**

| 方法 | 返回 | 说明 |
|------|------|------|
| `setAndroidDebugEnabled(enable)` | `Future<void>` | Android WebView 远程调试开关 |

**Cookie 管理**

| 方法 | 返回 | 说明 |
|------|------|------|
| `setCookie({url, name, value, ...})` | `Future<void>` | 设置 Cookie |
| `getCookies({url})` | `Future<List<WebCookie>>` | 获取 URL 下所有 Cookie |
| `getCookie({url, name})` | `Future<WebCookie?>` | 获取指定名称的 Cookie |
| `deleteCookie({url, name, ...})` | `Future<void>` | 删除单个 Cookie |
| `deleteCookies({url})` | `Future<void>` | 删除 URL 下所有 Cookie |
| `deleteAllCookies()` | `Future<void>` | 删除全部 Cookie |

**缓存**

| 方法 | 返回 | 说明 |
|------|------|------|
| `clearWebCache()` | `Future<void>` | 清空 WebView 缓存（含 LocalStorage） |

```dart
final manager = WebViewManager.instance;
manager.globalSetting.useWideViewPort = true;

await manager.setCookie(
  url: Uri.parse('https://example.com'),
  name: 'token',
  value: 'abc123',
);

final cookies = await manager.getCookies(url: Uri.parse('https://example.com'));
await manager.clearWebCache();
```

---

## 21. 图片缓存 — AppImageCache

基于 `flutter_cache_manager` 管理网络图片的磁盘与内存缓存（单例）。

### API 清单

| 方法 | 返回 | 说明 |
|------|------|------|
| `getSize()` | `Future<int>` | 缓存总大小（字节） |
| `getSizeStr()` | `Future<String>` | 缓存总大小（可读格式） |
| `getAllCache()` | `Future<List<CacheImageModel>>` | 获取所有缓存文件明细 |
| `getFileFromCache(key, {ignoreMemCache})` | `Future<FileInfo?>` | 从缓存获取文件 |
| `getFileFromMemory(key)` | `Future<FileInfo?>` | 从内存缓存获取文件 |
| `removeFile(key)` | `Future<void>` | 移除指定 URL 的缓存 |
| `clear()` | `Future<void>` | 清空全部图片缓存 |

### 缓存数据模型：CacheImageModel

| 字段 | 类型 | 说明 |
|------|------|------|
| `id` | `int?` | 缓存记录 ID |
| `url` | `String` | 图片原始 URL |
| `fileName` | `String` | 缓存文件名 |
| `path` | `String` | 本地绝对路径 |
| `validTill` | `DateTime` | 过期时间 |
| `eTag` | `String?` | ETag |
| `length` | `int?` | 文件大小（字节） |
| `touched` | `DateTime?` | 最后访问时间 |

```dart
AppImageCache.instance.getSizeStr();    // "1.23 MB"
AppImageCache.instance.clear();          // 清空全部图片缓存
final allCache = await AppImageCache.instance.getAllCache();
```

---

## 22. 统一图片组件 — ImageView

一个组件搞定所有图片类型：网络图、Asset、SVG（Asset / 本地文件 / 网络 / 字符串）。

### 构造器

| 构造器 | 必填参数 | 说明 |
|--------|----------|------|
| `ImageView.network(imageUrl: ...)` | `imageUrl` | 网络图片（CachedNetworkImage 缓存） |
| `ImageView.asset(name: ...)` | `name` | Asset 图片 |
| `ImageView.svgAsset(name: ...)` | `name` | Asset SVG |
| `ImageView.svgFile(file: ...)` | `file` | 本地 SVG 文件 |
| `ImageView.svgNetwork(url: ...)` | `url` | 网络 SVG |
| `ImageView.svgString(string: ...)` | `string` | SVG 字符串 |

### 网络图片特有回调

| 回调类型 | 签名 | 说明 |
|----------|------|------|
| `PlaceholderBuilder` | `(BuildContext, String? url) → Widget` | 加载中占位图 |
| `ProgressBuilder` | `(BuildContext, url, totalSize?, downloaded?, progress?) → Widget` | 加载进度 |
| `ErrorBuilder` | `(BuildContext, url, error) → Widget` | 加载错误图 |

```dart
ImageView.network(
  imageUrl: 'https://example.com/img.png',
  placeholder: (ctx, url) => CircularProgressIndicator(),
  error: (ctx, url, err) => Icon(Icons.error),
  width: 100,
  height: 100,
  fit: BoxFit.cover,
);

ImageView.svgAsset(
  name: 'assets/icon.svg',
  width: 24,
  height: 24,
);

ImageView.svgString(
  string: '<svg viewBox="0 0 24 24">...</svg>',
  width: 48,
  height: 48,
);
```

---

## 23. 扩展方法

`fl_core_third` 在 `String` 和 `DateTime` 上提供了丰富扩展，直接 `.` 调用。

### String 扩展

**加密扩展 (CryptoStringExtension)**

| 扩展 | 返回 | 说明 |
|------|------|------|
| `'str'.md5` | `String` | MD5 哈希 |
| `'str'.sha1` | `String` | SHA-1 哈希 |
| `'str'.sha256` | `String` | SHA-256 哈希 |
| `'str'.sha512` | `String` | SHA-512 哈希 |
| `'str'.hmac(key, {algorithm})` | `String` | HMAC 签名 |
| `'str'.hexDecode` | `List<int>` | 十六进制 → 字节数组 |
| `'str'.base64Encode` | `String` | Base64 编码 |
| `'str'.base64Decode` | `String` | Base64 解码 |

**数字格式化扩展 (NumFormatExtension)**

| 扩展 | 返回 | 说明 |
|------|------|------|
| `'1234567.89'.formatWithSeparator()` | `String` | 千位分隔符 |
| `'1234.5678'.formatNumber()` | `String` | 普通格式化 |
| `'1234.56789'.formatTruncated()` | `String` | 截断格式化 |
| `'0.1234'.formatPercent()` | `String` | 百分比 |
| `'1234567'.formatCompact()` | `String` | 紧凑格式 |
| `'1234567'.formatScientific()` | `String` | 科学计数法 |
| `'1234.56'.formatCurrency(symbol: '\$')` | `String` | 货币格式 |
| `'1234567'.formatCompactCurrency(symbol: '\$')` | `String` | 紧凑货币 |
| `'0.00001234'.formatValidNumbers()` | `String` | 有效数字 |

**高精度数值扩展 (DecimalExtension)**

| 扩展 | 返回 | 说明 |
|------|------|------|
| `'123.456'.toDecimal` | `Decimal` | 解析为 Decimal |
| `'123.456'.tryToDecimal` | `Decimal?` | 尝试解析 |
| `'0'.isZero` | `bool` | 是否为 0 |
| `'10.5'.greatThan('20.3')` | `bool` | a > b |
| `'10.5'.lessThan('20.3')` | `bool` | a < b |
| `'10.5'.max('20.3')` | `String?` | 较大值 |
| `'10.5'.min('20.3')` | `String?` | 较小值 |
| `'0.1'.add('0.2')` | `String` | 加法 |
| `'0.3'.subtract('0.1')` | `String` | 减法 |
| `'3'.multiply('4')` | `String` | 乘法 |
| `'10'.divide('3')` | `String` | 除法 |
| `'2'.pow(exponent: 3)` | `String` | 幂运算 |
| `'123.456'.shift(value: 2)` | `String` | 小数点移位 |
| `'5'.clamp(min: '1', max: '10')` | `String` | 范围限制 |
| `'3.14159'.floor(scale: 2)` | `String` | 向下取整 |
| `'3.14159'.ceil(scale: 2)` | `String` | 向上取整 |
| `'3.14159'.roundDecimal(scale: 2)` | `String` | 四舍五入 |

**日期时间扩展 (DateTimeStringExtension)**

| 扩展 | 返回 | 说明 |
|------|------|------|
| `'2023-12-25'.toDateTime()` | `DateTime?` | 解析为 DateTime |
| `'2023-12-25'.formatDate(format: 'yyyy/MM/dd')` | `String?` | 格式化 |
| `'2023-12-25'.epochMs` | `int` | 毫秒时间戳 |
| `'2023-12-25'.quarter` | `int` | 季度 |
| `'2023-12-25'.dayOfWeek` | `int` | 星期几 |
| `'2023-12-25'.daysInMonth` | `int` | 当月天数 |
| `'2023-12-25'.dayOfYear` | `int` | 年中的第几天 |
| `'2023-12-25'.weekOfYear` | `int` | 年中的第几周 |
| `'2023-12-25'.addDuration(Duration(days: 7))` | `DateTime?` | 增加 Duration |
| `'2023-12-25'.subtractDuration(Duration(days: 7))` | `DateTime?` | 减去 Duration |

### DateTime 扩展

| 扩展 | 返回 | 说明 |
|------|------|------|
| `dateTime.formatDate(format: 'yyyy-MM-dd')` | `String?` | 格式化 |
| `dateTime.quarter` | `int` | 季度（1–4） |
| `dateTime.dayOfWeek` | `int` | 星期几（1–7） |
| `dateTime.daysInMonth` | `int` | 当月天数 |
| `dateTime.dayOfYear` | `int` | 年中的第几天 |
| `dateTime.weekOfYear` | `int` | 年中的第几周 |
| `dateTime.startOfDay` | `DateTime` | 当天开始（00:00:00） |
| `dateTime.endOfDay` | `DateTime` | 当天结束（23:59:59.999） |
| `dateTime.startOfMonth` | `DateTime` | 当月第一天 |
| `dateTime.endOfMonth` | `DateTime` | 当月最后一天 |
| `dateTime.isToday` | `bool` | 是否为今天 |
| `dateTime.isYesterday` | `bool` | 是否为昨天 |
| `dateTime.isTomorrow` | `bool` | 是否为明天 |
| `dateTime.isLeapYear` | `bool` | 是否为闰年 |
| `dateTime.age` | `int` | 周岁年龄 |
| `dateTime.isWeekend` | `bool` | 是否为周末 |
| `dateTime.isWeekday` | `bool` | 是否为工作日 |
| `dateTime.ymd` | `String` | `yyyy-MM-dd` |
| `dateTime.hms` | `String` | `HH:mm:ss` |
| `dateTime.ymdHms` | `String` | `yyyy-MM-dd HH:mm:ss` |

---

## 24. 依赖清单

| 包 | 用途 |
|------|------|
| `android_id` | Android 设备 ID 获取 |
| `app_settings` | 系统设置页面跳转 |
| `cached_network_image` | 网络图片缓存加载 |
| `crypto` | 哈希 / HMAC 加密 |
| `decimal` | 高精度数值运算 |
| `device_info_plus` | 设备信息获取 |
| `flutter_cache_manager` | 图片缓存管理 |
| `flutter_inappwebview` | 应用内 WebView |
| `flutter_secure_storage` | 安全存储（Keychain / EncryptedSP） |
| `flutter_svg` | SVG 图片渲染 |
| `image_picker` | 相机/相册图片视频选择 |
| `intl` | 国际化 / 数字格式化 |
| `jiffy` | 日期时间解析与格式化 |
| `local_auth` | 生物识别认证 |
| `local_auth_android` | Android 生物识别 |
| `local_auth_darwin` | iOS 生物识别 |
| `meta` | Dart 注解（@protected / @required 等） |
| `package_info_plus` | App 包信息 |
| `path` | 路径拼接 |
| `path_provider` | 系统目录路径 |
| `permission_handler` | 运行时权限请求 |
| `rxdart` | 响应式扩展（Stream 组合操作） |
| `share_plus` | 系统分享 |
| `shared_preferences` | 轻量键值存储 |
| `url_launcher` | URL 启动 |
| `uuid` | UUID 生成 |
| `web_socket_channel` | WebSocket 连接 |
