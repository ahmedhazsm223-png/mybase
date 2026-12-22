// The ONLY file that imports google_maps_flutter.
//
// Needs a Google Maps API key. Android: put MAPS_API_KEY=... in
// android/local.properties (not committed). Never put the key in code.
import 'package:flutter/material.dart';
import 'package:mybase/core/packages/location.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// A pin on the map.
typedef AppMarker =
    ({String id, AppLatLng at, String? title, VoidCallback? onTap});

/// Moves the camera of an [AppMap].
class AppMapController {
  GoogleMapController? _c;

  Future<void> moveTo(AppLatLng p, {double zoom = 15}) async =>
      _c?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(p.lat, p.lng), zoom));

  /// Zooms so all [points] are visible.
  Future<void> fit(List<AppLatLng> points, {double padding = 60}) async {
    if (points.isEmpty || _c == null) return;
    double minLat = points.first.lat, maxLat = minLat;
    double minLng = points.first.lng, maxLng = minLng;
    for (final p in points) {
      if (p.lat < minLat) minLat = p.lat;
      if (p.lat > maxLat) maxLat = p.lat;
      if (p.lng < minLng) minLng = p.lng;
      if (p.lng > maxLng) maxLng = p.lng;
    }
    await _c!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        padding,
      ),
    );
  }
}

class AppMap extends StatelessWidget {
  const AppMap({
    super.key,
    required this.center,
    this.zoom = 14,
    this.markers = const [],
    this.route = const [],
    this.showMyLocation = false,
    this.onTap,
    this.controller,
  });

  final AppLatLng center;
  final double zoom;
  final List<AppMarker> markers;

  /// A line through these points (a delivery route, a trip…).
  final List<AppLatLng> route;

  /// Needs location permission first (LocationService.current()).
  final bool showMyLocation;
  final void Function(AppLatLng point)? onTap;
  final AppMapController? controller;

  @override
  Widget build(BuildContext context) {
    LatLng ll(AppLatLng p) => LatLng(p.lat, p.lng);
    return GoogleMap(
      initialCameraPosition: CameraPosition(target: ll(center), zoom: zoom),
      myLocationEnabled: showMyLocation,
      myLocationButtonEnabled: showMyLocation,
      onMapCreated: (c) => controller?._c = c,
      onTap:
          onTap == null
              ? null
              : (p) => onTap!((lat: p.latitude, lng: p.longitude)),
      markers: {
        for (final m in markers)
          Marker(
            markerId: MarkerId(m.id),
            position: ll(m.at),
            infoWindow:
                m.title == null
                    ? InfoWindow.noText
                    : InfoWindow(title: m.title),
            onTap: m.onTap,
          ),
      },
      polylines: {
        if (route.length > 1)
          Polyline(
            polylineId: const PolylineId('route'),
            points: route.map(ll).toList(),
            width: 5,
            color: Theme.of(context).colorScheme.primary,
          ),
      },
    );
  }
}
