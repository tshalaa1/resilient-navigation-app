import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/coordinates.dart';
import '../services/constants.dart';
import '../services/location_service_web.dart';
import '../ui/error_banner.dart';
import '../ui/map_view.dart';

void runAppIteration() => runApp(const Iteration1App());

class Iteration1App extends StatelessWidget {
  const Iteration1App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Iteration 1 – Resilient Geolocation',
      home: const Iteration1Screen(),
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
    );
  }
}

class Iteration1Screen extends StatefulWidget {
  const Iteration1Screen({super.key});
  @override
  State<Iteration1Screen> createState() => _Iteration1ScreenState();
}

class _Iteration1ScreenState extends State<Iteration1Screen> {
  Coordinates? _coord;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final c = await LocationService.getCurrentLocation(retries: 2);
      setState(() => _coord = c);
    } catch (e) {
      setState(() => _error = 'Could not get location. Using fallback.');
      setState(() => _coord = const Coordinates(kFallbackLat, kFallbackLon));
    }
  }

  @override
  Widget build(BuildContext context) {
    final coord = _coord;
    return Scaffold(
      appBar: AppBar(title: const Text('Iteration 1 – Resilient Geolocation')),
      body: coord == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_error != null)
                  ErrorBanner(message: _error!, onRetry: _load),
                Expanded(
                  child: MapView(
                    center: LatLng(coord.lat, coord.lon),
                    markers: [
                      Marker(
                        point: LatLng(coord.lat, coord.lon),
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.person_pin_circle,
                          size: 36,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
