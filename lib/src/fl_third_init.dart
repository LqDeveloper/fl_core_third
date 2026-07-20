import 'package:flutter/foundation.dart';

import 'storage/fl_fs_utils.dart';
import 'storage/fl_sp_utils.dart';
import 'utils/fl_device_info_manager.dart';
import 'utils/fl_package_info_manager.dart';
import 'utils/fl_path.dart';

class FlThirdInit {
  FlThirdInit._();

  static Future<void> init() async {
    try {
      await Future.wait([
        FlPath.initPath(),
        FlSPUtils.instance.init(),
        FlFSUtils.instance.init(),
        FlDeviceInfoManager.initInfo(),
        FlPackageInfoManager.initInfo(),
      ]);
    } catch (e, s) {
      debugPrint(
        "*******************ThirdInit.init() 抛出异常**************************",
      );
      debugPrint(e.toString());
      debugPrint(s.toString());
      debugPrint(
        "********************************************************************",
      );
    }
  }
}
