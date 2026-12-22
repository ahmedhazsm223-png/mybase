// The ONLY file that imports open_filex.
import 'package:open_filex/open_filex.dart';

abstract final class FileOpener {
  /// Opens a file in the app the phone chooses. False if none can open it.
  static Future<bool> open(String path) async =>
      (await OpenFilex.open(path)).type == ResultType.done;
}
