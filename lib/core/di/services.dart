import 'package:flutter/foundation.dart';
import 'package:mybase/core/packages/auth_service.dart';
import 'package:mybase/core/packages/cloud_database.dart';
import 'package:mybase/core/packages/cloud_files.dart';
import 'package:mybase/core/packages/firebase_setup.dart';
import 'package:mybase/core/packages/http_client.dart';
import 'package:mybase/core/packages/key_value_storage.dart';
import 'package:mybase/core/packages/local_notifications.dart';
import 'package:mybase/core/packages/location.dart';
import 'package:mybase/core/packages/media_picker.dart';
import 'package:mybase/core/packages/secure_storage.dart';

/// The one place that picks each service's implementation.
///
/// Swap a package: write a class for the interface and set it here.
/// Tests: set fakes here before pumping widgets.
abstract final class Services {
  static late KeyValueStorage storage;
  static SecureStorage secure = const FlutterSecureStore();
  static MediaPicker picker = DeviceMediaPicker();
  static LocationService location = const GeoLocationService();
  static NotificationService notifications = LocalNotificationService();
  static late ApiClient api;

  /// Cloud: set only when Firebase is ready (see [init]).
  static AuthService? auth;
  static CloudDatabase? database;
  static CloudFiles? files;

  /// Call once in main() before runApp.
  ///
  /// [useFirebase]: true only when the project has its Firebase files.
  static Future<void> init({
    required String apiBaseUrl,
    bool useFirebase = false,
    bool useNotifications = true,
  }) async {
    storage = await SharedPrefsStorage.create();
    api = DioApiClient(baseUrl: apiBaseUrl);
    // Local notifications are phone-only (not web).
    if (useNotifications && !kIsWeb) await notifications.init();
    if (useFirebase && await FirebaseSetup.init()) {
      auth = FirebaseAuthService();
      database = FirestoreDatabase();
      files = FirebaseCloudFiles();
    }
  }
}
