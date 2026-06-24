/// Result of a browser geolocation request.
class GeoSample {
  const GeoSample({
    required this.granted,
    this.latitude,
    this.longitude,
    this.error,
  });

  final bool granted;
  final double? latitude;
  final double? longitude;
  final String? error;
}
