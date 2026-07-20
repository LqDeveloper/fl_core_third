import 'package:flutter/foundation.dart';

import 'utils/fl_device_info_manager.dart';
import 'utils/fl_fs_utils.dart';
import 'utils/fl_package_info_manager.dart';
import 'utils/fl_path.dart';
import 'utils/fl_sp_utils.dart';

class FlThirdInit {
  FlThirdInit._();

  static Future<void> init() async {
    try {
      await Future.wait([
        FlPath.initPath(),
        FlSPUtils.initSP(),
        FlFSUtils.initFS(),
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
