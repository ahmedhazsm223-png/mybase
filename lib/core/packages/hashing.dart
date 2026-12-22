// The ONLY file that imports crypto.
import 'dart:convert';

import 'package:crypto/crypto.dart';

abstract final class Hashing {
  static String sha256Of(String text) =>
      sha256.convert(utf8.encode(text)).toString();

  /// For change detection only, not for passwords.
  static String md5Of(String text) => md5.convert(utf8.encode(text)).toString();
}
