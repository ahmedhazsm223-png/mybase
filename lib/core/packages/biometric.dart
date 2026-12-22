// The ONLY file that imports local_auth.
import 'package:local_auth/local_auth.dart';

/// Fingerprint / face / phone PIN check.
abstract final class Biometric {
  static final _auth = LocalAuthentication();

  static Future<bool> available() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  /// True if the user passed. [reason] is shown in the system dialog.
  static Future<bool> verify(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }
}
