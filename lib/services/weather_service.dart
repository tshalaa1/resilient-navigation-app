import 'dart:convert';

import '../models/coordinates.dart';
import '../models/weather.dart';
import 'cache_service.dart';
import 'constants.dart';
import 'http_client.dart';

class WeatherService {
  final _client = ResilientHttp();

  String _cacheKey(Coordinates c) =>
      'weather_${c.lat.toStringAsFixed(3)}_${c.lon.toStringAsFixed(3)}';

  Future<WeatherNow?> getWeather(Coordinates c) async {
    // Cache first
    final cached = await CacheService.getJson(_cacheKey(c));
    if (cached != null) {
      final ts = (cached['timestamp'] ?? 0) as int;
      if (DateTime.now().millisecondsSinceEpoch ~/ 1000 - ts <
          kWeatherCacheTtl) {
        return WeatherNow.fromJson(cached);
      }
    }

    // Live call
    if (kOpenWeatherApiKey != 'key') {
      //
      // No key => skip live call, stay cache-only
      return null;
    }

    try {
      final uri = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather'
        '?lat=${c.lat}&lon=${c.lon}&appid=$kOpenWeatherApiKey&units=metric',
      );
      final resp = await _client.get(uri);
      final j = jsonDecode(resp.body) as Map<String, dynamic>;
      final temp = (j['main']?['temp'] as num?)?.toDouble() ?? 0.0;
      final desc = (j['weather'] is List && (j['weather'] as List).isNotEmpty)
          ? ((j['weather'][0]['description']) as String? ?? 'weather')
          : 'weather';
      final w = WeatherNow(
        tempC: temp,
        description: desc,
        timestamp: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
      await CacheService.setJson(_cacheKey(c), w.toJson());
      return w;
    } catch (_) {
      return null;
    }
  }
}
