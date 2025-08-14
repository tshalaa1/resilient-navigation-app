import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/coordinates.dart';
import 'constants.dart';

class LocationService {
  static Future<Coordinates> getCurrentLocation({
    int retries = 2,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    // Permissions (resilience: request & handle denied)
    final perm = await Permission.locationWhenInUse.status;
    if (!perm.isGranted) {
      final r = await Permission.locationWhenInUse.request();
      if (!r.isGranted) {
        return const Coordinates(kFallbackLat, kFallbackLon);
      }
    }

    int attempt = 0;
    while (attempt <= retries) {
      try {
        final pos = await Geolocator.getCurrentPosition(
          timeLimit: timeout,
          desiredAccuracy: LocationAccuracy.high,
        );
        return Coordinates(pos.latitude, pos.longitude);
      } catch (_) {
        attempt++;
        await Future.delayed(Duration(milliseconds: 300 * attempt));
      }
    }
    return const Coordinates(kFallbackLat, kFallbackLon); // fallback
  }
}
