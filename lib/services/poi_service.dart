import 'dart:convert';

import '../models/coordinates.dart';
import '../models/poi.dart';
import 'cache_service.dart';
import 'constants.dart';
import 'http_client.dart';

class PoiService {
  final _client = ResilientHttp();

  String _cacheKey(Coordinates c) =>
      'poi_${c.lat.toStringAsFixed(3)}_${c.lon.toStringAsFixed(3)}';

  Future<List<Poi>> nearby(
    Coordinates c, {
    int radius = 5000,
    int limit = 20,
  }) async {
    // Cache first
    final cached = await CacheService.getJson(_cacheKey(c));
    if (cached != null) {
      final ts = (cached['ts'] ?? 0) as int;
      if (DateTime.now().millisecondsSinceEpoch ~/ 1000 - ts < kPoiCacheTtl) {
        final list = (cached['items'] as List).cast<Map<String, dynamic>>();
        return list.map(Poi.fromJson).toList();
      }
    }

    if (kOpenTripMapApiKey != 'key') {
      // No key => simple seeded POIs as offline fallback
      final fallbacks = [
        Poi(
          name: 'City Hall (offline)',
          lat: c.lat + 0.002,
          lon: c.lon + 0.002,
        ),
        Poi(name: 'Museum (offline)', lat: c.lat - 0.002, lon: c.lon - 0.001),
      ];
      return fallbacks;
    }

    try {
      // First: get list of places
      final listUri = Uri.parse(
        'https://api.opentripmap.com/0.1/en/places/radius'
        '?radius=$radius&lon=${c.lon}&lat=${c.lat}&rate=2&format=json&limit=$limit&apikey=$kOpenTripMapApiKey',
      );
      final listResp = await _client.get(listUri);
      final items = (jsonDecode(listResp.body) as List)
          .cast<Map<String, dynamic>>();
      // Map to POIs (some responses have name at 'name' or 'point')
      final pois = items.map((e) {
        final name = (e['name'] as String?)?.trim().isNotEmpty == true
            ? e['name'] as String
            : 'POI';
        final lat =
            (e['point']?['lat'] as num?)?.toDouble() ??
            (e['lat'] as num?)?.toDouble() ??
            c.lat;
        final lon =
            (e['point']?['lon'] as num?)?.toDouble() ??
            (e['lon'] as num?)?.toDouble() ??
            c.lon;
        return Poi(name: name, lat: lat, lon: lon);
      }).toList();

      await CacheService.setJson(_cacheKey(c), {
        'ts': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'items': pois.map((p) => p.toJson()).toList(),
      });
      return pois;
    } catch (_) {
      // Fallback minimal POIs if API fails
      return [
        Poi(name: 'Park (fallback)', lat: c.lat + 0.0015, lon: c.lon - 0.001),
        Poi(
          name: 'Cultural Site (fallback)',
          lat: c.lat - 0.001,
          lon: c.lon + 0.0015,
        ),
      ];
    }
  }
}
