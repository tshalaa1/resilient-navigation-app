import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/coordinates.dart';
import '../models/poi.dart';
import '../services/location_service_web.dart';
import '../services/poi_service.dart';
import '../ui/error_banner.dart';
import '../ui/map_view.dart';

void runAppIteration() => runApp(const Iteration5App());

class Iteration5App extends StatelessWidget {
  const Iteration5App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Iteration 5 – POIs + Cache + Tile Fallback',
      home: const Iteration5Screen(),
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
    );
  }
}

class Iteration5Screen extends StatefulWidget {
  const Iteration5Screen({super.key});
  @override
  State<Iteration5Screen> createState() => _Iteration5ScreenState();
}

class _Iteration5ScreenState extends State<Iteration5Screen> {
  final poiSvc = PoiService();
  Coordinates? _coord;
  List<Poi> _pois = [];
  String? _error;
  bool _useFallbackTiles = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _pois = [];
    });
    final c = await LocationService.getCurrentLocation();
    setState(() => _coord = c);

    try {
      final list = await poiSvc.nearby(c);
      setState(() => _pois = list);
      if (list.isEmpty)
        setState(
          () => _error =
              'No POIs found. Showing empty list (offline or rate-limited).',
        );
    } catch (_) {
      setState(
        () => _error =
            'POI API unavailable. Showing offline/fallback list if present.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _coord;
    if (c == null)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final center = LatLng(c.lat, c.lon);

    final markers = <Marker>[
      Marker(
        point: center,
        width: 42,
        height: 42,
        child: const Icon(
          Icons.person_pin_circle,
          size: 36,
          color: Colors.blue,
        ),
      ),
      ..._pois.map(
        (p) => Marker(
          point: LatLng(p.lat, p.lon),
          width: 38,
          height: 38,
          child: Tooltip(
            message: p.name,
            child: const Icon(
              Icons.location_on,
              size: 32,
              color: Colors.deepPurple,
            ),
          ),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Iteration 5 – POIs + Cache + Tile Fallback'),
        actions: [
          IconButton(
            tooltip: _useFallbackTiles
                ? 'Using fallback tiles'
                : 'Use fallback tiles',
            onPressed: () =>
                setState(() => _useFallbackTiles = !_useFallbackTiles),
            icon: Icon(_useFallbackTiles ? Icons.layers_clear : Icons.layers),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_error != null) ErrorBanner(message: _error!, onRetry: _load),
          Expanded(
            child: MapView(
              center: center,
              markers: markers,
              preferFallbackTiles: _useFallbackTiles,
            ),
          ),
          if (_pois.isNotEmpty)
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                itemBuilder: (cxt, i) => Chip(label: Text(_pois[i].name)),
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: _pois.length,
              ),
            ),
        ],
      ),
    );
  }
}
