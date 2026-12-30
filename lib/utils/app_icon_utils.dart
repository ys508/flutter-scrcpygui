import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Local cache of app icons.
///
/// Icons are only read from disk; nothing is fetched from the
/// network and no APK is pulled from the device.
class IconDb {
  static const String _iconDirName = 'app_icons';

  static Future<Directory> getIconsDirectory() async {
    final supportDir = await getApplicationSupportDirectory();
    final iconsDir = Directory(p.join(supportDir.path, _iconDirName));
    if (!await iconsDir.exists()) {
      await iconsDir.create(recursive: true);
    }
    return iconsDir;
  }

  static String _getIconFileName(String packageIdentifier) {
    return '$packageIdentifier.png';
  }

  static Future<File?> getIconFile(String packageIdentifier) async {
    try {
      final iconsDir = await getIconsDirectory();
      final iconFile =
          File(p.join(iconsDir.path, _getIconFileName(packageIdentifier)));
      if (await iconFile.exists()) {
        return iconFile;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> iconExists(String packageIdentifier) async {
    return (await getIconFile(packageIdentifier)) != null;
  }
}
