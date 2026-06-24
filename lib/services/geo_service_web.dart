// This file is only ever loaded on Flutter web (via conditional import), where
// dart:html geolocation is the simplest way to prompt for the browser location.
// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'geo_sample.dart';

/// Requests the browser's current position (prompts the user for permission).
Future<GeoSample> requestGeoLocation() async {
  try {
    final position = await html.window.navigator.geolocation.getCurrentPosition(
      enableHighAccuracy: true,
      timeout: const Duration(seconds: 10),
    );
    final coords = position.coords;
    return GeoSample(
      granted: true,
      latitude: coords?.latitude?.toDouble(),
      longitude: coords?.longitude?.toDouble(),
    );
  } catch (e) {
    return GeoSample(granted: false, error: e.toString());
  }
}
