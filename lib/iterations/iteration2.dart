import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/coordinates.dart';
import '../models/weather.dart';
import '../services/location_service_web.dart';
import '../services/weather_service.dart';
import '../ui/error_banner.dart';
import '../ui/map_view.dart';

void runAppIteration() => runApp(const Iteration2App());

class Iteration2App extends StatelessWidget {
  const Iteration2App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Iteration 2 – Weather (Cache + Fallback)',
      home: const Iteration2Screen(),
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
    );
  }
}

class Iteration2Screen extends StatefulWidget {
  const Iteration2Screen({super.key});
  @override
  State<Iteration2Screen> createState() => _Iteration2ScreenState();
}

class _Iteration2ScreenState extends State<Iteration2Screen> {
  final weather = WeatherService();
  Coordinates? _coord;
  WeatherNow? _wx;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _wx = null;
    });
    final c = await LocationService.getCurrentLocation();
    setState(() => _coord = c);
    final w = await weather.getWeather(c);
    if (w == null) {
      setState(
        () => _error =
            'Weather API unavailable. Showing map without weather (cached if available).',
      );
    } else {
      setState(() => _wx = w);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _coord;
    if (c == null)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final latLng = LatLng(c.lat, c.lon);
    final marker = Marker(
      point: latLng,
      width: 44,
      height: 44,
      child: const Icon(Icons.location_pin, size: 40, color: Colors.red),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Iteration 2 – Weather (Cache + Fallback)'),
      ),
      body: Column(
        children: [
          if (_error != null) ErrorBanner(message: _error!, onRetry: _load),
          if (_wx != null)
            Material(
              color: Colors.teal.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_queue),
                    const SizedBox(width: 8),
                    Text(
                      'Weather: ${_wx!.tempC.toStringAsFixed(1)}°C, ${_wx!.description}',
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: MapView(center: latLng, markers: [marker]),
          ),
        ],
      ),
    );
  }
}
