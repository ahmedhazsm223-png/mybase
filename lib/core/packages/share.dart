// The ONLY file that imports share_plus.
import 'package:share_plus/share_plus.dart';

/// Opens the phone's share menu.
abstract final class AppShare {
  static Future<void> text(String text, {String? subject}) =>
      SharePlus.instance.share(ShareParams(text: text, subject: subject));

  static Future<void> files(List<String> paths, {String? text}) => SharePlus
      .instance
      .share(ShareParams(files: [for (final p in paths) XFile(p)], text: text));
}
