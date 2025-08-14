import 'dart:convert';

import '../models/coordinates.dart';
import 'cache_service.dart';
import 'constants.dart';
import 'http_client.dart';

class GeocodeService {
  final _client = ResilientHttp(defaultHeaders: {'User-Agent': kUserAgent});
  static String _cacheKey(Coordinates c) =>
      'geocode_${c.lat.toStringAsFixed(5)}_${c.lon.toStringAsFixed(5)}';

  Future<String?> reverse(Coordinates c) async {
    // Try cache first
    final cached = await CacheService.getJson(_cacheKey(c));
    if (cached != null) {
      final ts = (cached['ts'] ?? 0) as int;
      if (DateTime.now().millisecondsSinceEpoch ~/ 1000 - ts <
          kGeocodeCacheTtl) {
        return cached['name'] as String?;
      }
    }

    // Primary: Nominatim
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${c.lat}&lon=${c.lon}',
      );
      final resp = await _client.get(uri);
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final display = data['display_name'] as String?;
      if (display != null) {
        await CacheService.setJson(_cacheKey(c), {
          'name': display,
          'ts': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        });
        return display;
      }
    } catch (_) {}

    // Fallback: Pelias demo (if available) – here we just return a friendly fallback.
    return null;
  }
}
