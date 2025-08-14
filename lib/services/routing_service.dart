import 'dart:convert';

import '../models/coordinates.dart';
import 'http_client.dart';

class RoutingService {
  final _client = ResilientHttp();

  // OSRM public demo server (OK for demos; not for production)
  Future<List<Coordinates>?> route(Coordinates a, Coordinates b) async {
    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/foot/${a.lon},${a.lat};${b.lon},${b.lat}?overview=full&geometries=geojson',
      );
      final resp = await _client.get(url);
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final coords = (data['routes']?[0]?['geometry']?['coordinates'] as List?)
          ?.cast<List>();
      if (coords == null) return null;
      return coords
          .map(
            (e) =>
                Coordinates((e[1] as num).toDouble(), (e[0] as num).toDouble()),
          )
          .toList();
    } catch (_) {
      return null;
    }
  }
}
