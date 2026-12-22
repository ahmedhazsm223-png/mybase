// The ONLY file that imports flutter_local_notifications, timezone and
// flutter_timezone.
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Notifications shown by the phone, now or at a time (works when the app
/// is closed).
abstract interface class NotificationService {
  /// Call once in main(). [onTap] gets the payload of a tapped notification.
  Future<void> init({void Function(String? payload)? onTap});

  /// Asks the user (Android 13+, iOS). True if allowed.
  Future<bool> requestPermission();

  Future<void> show(int id, String title, String body, {String? payload});

  /// At [at]; repeats daily when [daily] is true.
  Future<void> schedule(
    int id,
    String title,
    String body,
    DateTime at, {
    String? payload,
    bool daily,
  });

  Future<void> cancel(int id);
  Future<void> cancelAll();
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService({
    this.channelId = 'general',
    this.channelName = 'General',
  });

  final String channelId;
  final String channelName;
  final _p = FlutterLocalNotificationsPlugin();

  NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  @override
  Future<void> init({void Function(String? payload)? onTap}) async {
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(
        tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier),
      );
    } catch (_) {}
    await _p.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) => onTap?.call(r.payload),
    );
  }

  @override
  Future<bool> requestPermission() async {
    final android =
        _p
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios =
        _p
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
    return await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  @override
  Future<void> show(int id, String title, String body, {String? payload}) =>
      _p.show(id, title, body, _details, payload: payload);

  @override
  Future<void> schedule(
    int id,
    String title,
    String body,
    DateTime at, {
    String? payload,
    bool daily = false,
  }) async {
    final android =
        _p
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    final exact = await android?.canScheduleExactNotifications() ?? true;
    await _p.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(at, tz.local),
      _details,
      payload: payload,
      androidScheduleMode:
          exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: daily ? DateTimeComponents.time : null,
    );
  }

  @override
  Future<void> cancel(int id) => _p.cancel(id);

  @override
  Future<void> cancelAll() => _p.cancelAll();
}
