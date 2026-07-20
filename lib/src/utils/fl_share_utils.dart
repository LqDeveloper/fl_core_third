import 'package:flutter/material.dart';

import 'package:share_plus/share_plus.dart';

///分享工具
class FlShareUtils {
  FlShareUtils._();

  static Future<ShareResult> share({
    String? text,
    String? subject,
    String? title,
    XFile? previewThumbnail,
    Rect? sharePositionOrigin,
    Uri? uri,
    List<XFile>? files,
    List<String>? fileNameOverrides,
    bool downloadFallbackEnabled = true,
    bool mailToFallbackEnabled = true,
  }) {
    return SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: subject,
        title: title,
        previewThumbnail: previewThumbnail,
        sharePositionOrigin: sharePositionOrigin,
        uri: uri,
        files: files,
        fileNameOverrides: fileNameOverrides,
        downloadFallbackEnabled: downloadFallbackEnabled,
        mailToFallbackEnabled: mailToFallbackEnabled,
      ),
    );
  }
}
