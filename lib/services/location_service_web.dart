import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../models/coordinates.dart';
import 'constants.dart';

class LocationService {
  static Future<Coordinates> getCurrentLocation({
    int retries = 2,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    // Check and request permission (geolocator handles this on all platforms including web)
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return const Coordinates(kFallbackLat, kFallbackLon);
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return const Coordinates(kFallbackLat, kFallbackLon);
    }

    int attempt = 0;
    while (attempt <= retries) {
      print("This is retry number: $attempt");
      try {
        final pos = await Geolocator.getCurrentPosition(
          timeLimit: timeout,
          desiredAccuracy: LocationAccuracy.high,
        );
        return Coordinates(pos.latitude + 0.23, pos.longitude + 0.15);
      } catch (_) {
        attempt++;
        await Future.delayed(Duration(milliseconds: 300 * attempt));
      }
    }

    return const Coordinates(kFallbackLat, kFallbackLon); // fallback
  }
}
