/// # fl_core_third
///
/// Flutter 常用功能工具集：统一图片加载、WebView、键值存储、
/// 日期/数字格式化、高精度计算、加密等。
library;

// ─── 基础设施 ───
export 'src/fl_third_init.dart';

// ─── 存储 ───
export 'src/storage/fl_storage.dart';
export 'src/storage/fl_sp_utils.dart';
export 'src/storage/fl_fs_utils.dart';
export 'src/storage/fl_store.dart';

// ─── 图片 ───
export 'src/image/fl_image_view.dart';
export 'src/image/fl_network_image.dart' hide FlNetworkImage;
export 'src/image/network_image_callback.dart';
export 'src/image/svg_image.dart' hide SvgAssetImage;
export 'src/image/fl_image_cache.dart';
export 'src/image/fl_cache_image_model.dart';

// ─── WebView ───
export 'src/web_view/fl_web_view.dart';
export 'src/web_view/fl_web_view_manager.dart';
export 'src/web_view/fl_web_cookie.dart';

// ─── 工具 ───
export 'src/utils/fl_path.dart';
export 'src/utils/fl_file_utils.dart';
export 'src/utils/fl_decimal_utils.dart';
export 'src/utils/fl_num_format_utils.dart';
export 'src/utils/fl_date_time_utils.dart';
export 'src/utils/fl_crypto_utils.dart';
export 'src/utils/fl_device_info_manager.dart';
export 'src/utils/fl_device_id_manager.dart' hide FlDeviceIdManager;
export 'src/utils/fl_package_info_manager.dart';
export 'src/utils/fl_url_launcher_utils.dart';
export 'src/utils/fl_share_utils.dart';
export 'src/utils/fl_setting_utils.dart';
export 'src/utils/fl_camera_photo_utils.dart';
export 'src/utils/fl_google_api_util.dart';
export 'src/utils/fl_local_auth_utils.dart';

// ─── 扩展 ───
export 'src/extensions/date_time_extension.dart';
export 'src/extensions/string_extension.dart';
