// The ONLY file that imports firebase_core.
import 'package:firebase_core/firebase_core.dart';

abstract final class FirebaseSetup {
  static bool _ready = false;
  static bool get isReady => _ready;

  /// Call once in main() before using AuthService / CloudDatabase /
  /// CloudFiles. Needs the project's google-services.json (Android) and
  /// GoogleService-Info.plist (iOS), or [options] from `flutterfire configure`.
  /// Returns false (and the app keeps working) when Firebase isn't set up.
  static Future<bool> init([FirebaseOptions? options]) async {
    if (_ready) return true;
    try {
      await Firebase.initializeApp(options: options);
      return _ready = true;
    } catch (_) {
      return false;
    }
  }
}
