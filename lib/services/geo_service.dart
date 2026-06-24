import 'dart:math' as math;

import 'geo_sample.dart';
import 'geo_service_stub.dart'
    if (dart.library.html) 'geo_service_web.dart' as impl;

export 'geo_sample.dart';

/// Requests the device/browser location. Returns an ungranted sample when
/// geolocation is unavailable or denied.
Future<GeoSample> requestGeoLocation() => impl.requestGeoLocation();

/// Distance in meters between two coordinates (haversine).
double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  const earthRadius = 6371000.0;
  final dLat = _toRadians(lat2 - lat1);
  final dLng = _toRadians(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_toRadians(lat1)) *
          math.cos(_toRadians(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadius * c;
}

double _toRadians(double degrees) => degrees * math.pi / 180.0;
