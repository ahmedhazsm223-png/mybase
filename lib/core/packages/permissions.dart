// The ONLY file that imports permission_handler.
import 'package:permission_handler/permission_handler.dart';

enum AppPermission {
  camera,
  photos,
  microphone,
  notifications,
  location,
  contacts,
}

enum PermissionAnswer { granted, denied, blocked }

abstract final class AppPermissions {
  static Permission _of(AppPermission p) => switch (p) {
    AppPermission.camera => Permission.camera,
    AppPermission.photos => Permission.photos,
    AppPermission.microphone => Permission.microphone,
    AppPermission.notifications => Permission.notification,
    AppPermission.location => Permission.locationWhenInUse,
    AppPermission.contacts => Permission.contacts,
  };

  /// Asks only if not decided yet. "blocked" means: send the user to
  /// settings with [openSettings].
  static Future<PermissionAnswer> request(AppPermission p) async {
    final s = await _of(p).request();
    if (s.isGranted || s.isLimited) return PermissionAnswer.granted;
    if (s.isPermanentlyDenied || s.isRestricted) {
      return PermissionAnswer.blocked;
    }
    return PermissionAnswer.denied;
  }

  static Future<bool> isGranted(AppPermission p) => _of(p).isGranted;

  static Future<bool> openSettings() => openAppSettings();
}
