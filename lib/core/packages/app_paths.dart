// The ONLY file that imports path_provider.
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Folders on the phone.
abstract final class AppPaths {
  /// Kept until the app is removed.
  static Future<Directory> documents() => getApplicationDocumentsDirectory();

  /// May be cleared by the phone.
  static Future<Directory> temp() => getTemporaryDirectory();

  /// A folder inside documents, created if missing.
  static Future<Directory> folder(String name) async {
    final d = Directory('${(await documents()).path}/$name');
    if (!d.existsSync()) await d.create(recursive: true);
    return d;
  }
}
