// The ONLY file that imports geolocator and geocoding.
import 'package:mybase/core/result/result.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';

/// A point on Earth. Also used by AppMap.
typedef AppLatLng = ({double lat, double lng});

/// The phone's location, distances and addresses.
abstract interface class LocationService {
  /// Asks for permission if needed; fails with a clear message.
  Future<Result<AppLatLng>> current();

  /// Updates when the phone moves at least [meters].
  Stream<AppLatLng> watch({int meters = 10});

  double distanceMeters(AppLatLng a, AppLatLng b);

  /// "Street, City, Country" for a point.
  Future<Result<String>> addressOf(AppLatLng point);

  /// The first point found for an address text.
  Future<Result<AppLatLng>> pointOf(String address);

  Future<void> openSettings();
}

class GeoLocationService implements LocationService {
  const GeoLocationService();

  @override
  Future<Result<AppLatLng>> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const Err(Failure('Location is off. Turn it on in settings.'));
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    if (p == LocationPermission.denied) {
      return const Err(Failure('Location permission was refused.'));
    }
    if (p == LocationPermission.deniedForever) {
      return const Err(
        Failure('Location is blocked. Allow it in app settings.', code: 403),
      );
    }
    return Result.guard(() async {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      return (lat: pos.latitude, lng: pos.longitude);
    });
  }

  @override
  Stream<AppLatLng> watch({int meters = 10}) => Geolocator.getPositionStream(
    locationSettings: LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: meters,
    ),
  ).map((p) => (lat: p.latitude, lng: p.longitude));

  @override
  double distanceMeters(AppLatLng a, AppLatLng b) =>
      Geolocator.distanceBetween(a.lat, a.lng, b.lat, b.lng);

  @override
  Future<Result<String>> addressOf(AppLatLng point) => Result.guard(() async {
    final list = await geo.placemarkFromCoordinates(point.lat, point.lng);
    if (list.isEmpty) return '';
    final m = list.first;
    return [
      m.street,
      m.locality,
      m.administrativeArea,
      m.country,
    ].where((s) => s != null && s.isNotEmpty).join(', ');
  });

  @override
  Future<Result<AppLatLng>> pointOf(String address) => Result.guard(() async {
    final list = await geo.locationFromAddress(address);
    if (list.isEmpty) throw const Failure('Address not found.');
    return (lat: list.first.latitude, lng: list.first.longitude);
  });

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}
