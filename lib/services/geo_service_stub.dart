import 'geo_sample.dart';

/// Fallback for non-web platforms — browser geolocation is unavailable.
Future<GeoSample> requestGeoLocation() async {
  return const GeoSample(granted: false, error: 'unsupported');
}
