import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/coordinates.dart';
import '../services/geocode_service.dart';
import '../services/location_service_web.dart';
import '../ui/error_banner.dart';
import '../ui/map_view.dart';

void runAppIteration() => runApp(const Iteration3App());

class Iteration3App extends StatelessWidget {
  const Iteration3App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Iteration 3 – Reverse Geocoding + Cache',
      home: const Iteration3Screen(),
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
    );
  }
}

class Iteration3Screen extends StatefulWidget {
  const Iteration3Screen({super.key});
  @override
  State<Iteration3Screen> createState() => _Iteration3ScreenState();
}

class _Iteration3ScreenState extends State<Iteration3Screen> {
  final geocoder = GeocodeService();
  Coordinates? _coord;
  String? _place;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _place = null;
    });
    final c = await LocationService.getCurrentLocation();
    setState(() => _coord = c);
    final name = await geocoder.reverse(c);
    if (name == null) {
      setState(
        () => _error =
            'Geocoding failed (Nominatim). Cached value may be used if present.',
      );
    } else {
      setState(() => _place = name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _coord;
    if (c == null)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final ll = LatLng(c.lat, c.lon);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Iteration 3 – Reverse Geocoding + Cache'),
      ),
      body: Column(
        children: [
          if (_error != null) ErrorBanner(message: _error!, onRetry: _load),
          if (_place != null)
            Material(
              color: Colors.indigo.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.place),
                    const SizedBox(width: 8),
                    Expanded(child: Text('You are near: $_place')),
                  ],
                ),
              ),
            ),
          Expanded(
            child: MapView(
              center: ll,
              markers: [
                Marker(
                  point: ll,
                  width: 42,
                  height: 42,
                  child: const Icon(Icons.my_location, size: 36),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
