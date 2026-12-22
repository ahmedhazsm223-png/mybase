// The ONLY file that imports url_launcher.
import 'package:url_launcher/url_launcher.dart';

/// Opens links, the phone dialer, email, WhatsApp and maps.
/// Each returns false when nothing on the phone can open it.
abstract final class AppLauncher {
  static Future<bool> url(String link, {bool inApp = false}) => launchUrl(
    Uri.parse(link),
    mode: inApp ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication,
  );

  static Future<bool> call(String phone) =>
      launchUrl(Uri(scheme: 'tel', path: phone));

  static Future<bool> sms(String phone, [String body = '']) => launchUrl(
    Uri(
      scheme: 'sms',
      path: phone,
      queryParameters: body.isEmpty ? null : {'body': body},
    ),
  );

  static Future<bool> email(
    String to, {
    String subject = '',
    String body = '',
  }) => launchUrl(
    Uri(
      scheme: 'mailto',
      path: to,
      query:
          'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
    ),
  );

  /// [phone] with country code, e.g. 201001234567.
  static Future<bool> whatsapp(String phone, [String text = '']) => launchUrl(
    Uri.parse(
      'https://wa.me/${phone.replaceAll(RegExp(r'\D'), '')}'
      '${text.isEmpty ? '' : '?text=${Uri.encodeComponent(text)}'}',
    ),
    mode: LaunchMode.externalApplication,
  );

  /// Directions in Google Maps (or the phone's map app).
  static Future<bool> directions(double lat, double lng) => launchUrl(
    Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'),
    mode: LaunchMode.externalApplication,
  );
}
