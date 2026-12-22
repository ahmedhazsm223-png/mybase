// The ONLY file that imports connectivity_plus.
import 'package:connectivity_plus/connectivity_plus.dart';

/// Is the phone on Wi-Fi / mobile data? (Not a guarantee the internet works.)
abstract final class AppConnectivity {
  static bool _on(List<ConnectivityResult> r) =>
      r.any((e) => e != ConnectivityResult.none);

  static Future<bool> isOnline() async =>
      _on(await Connectivity().checkConnectivity());

  /// Emits true / false when the connection changes.
  static Stream<bool> get changes =>
      Connectivity().onConnectivityChanged.map(_on).distinct();
}
