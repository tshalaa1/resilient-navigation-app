import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/coordinates.dart';
import '../services/location_service_web.dart';
import '../services/routing_service.dart';
import '../ui/error_banner.dart';
import '../ui/map_view.dart';

void runAppIteration() => runApp(const Iteration4App());

class Iteration4App extends StatelessWidget {
  const Iteration4App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Iteration 4 – Routing + Fallback',
      home: const Iteration4Screen(),
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepOrange),
    );
  }
}

class Iteration4Screen extends StatefulWidget {
  const Iteration4Screen({super.key});
  @override
  State<Iteration4Screen> createState() => _Iteration4ScreenState();
}

class _Iteration4ScreenState extends State<Iteration4Screen> {
  final router = RoutingService();
  Coordinates? _me;
  Coordinates? _target;
  List<LatLng> _line = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _line = [];
      _target = null;
    });
    final me = await LocationService.getCurrentLocation();
    setState(() => _me = me);

    // Fixed demo target ~500m away
    final tgt = Coordinates(me.lat + 0.004, me.lon + 0.0035);
    setState(() => _target = tgt);

    final route = await router.route(me, tgt);
    if (route == null) {
      // Fallback: draw straight line (resilient but degraded UX)
      setState(() {
        _error = 'Routing API unavailable. Showing straight-line fallback.';
        _line = [LatLng(me.lat, me.lon), LatLng(tgt.lat, tgt.lon)];
      });
    } else {
      setState(() => _line = route.map((c) => LatLng(c.lat, c.lon)).toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = _me;
    if (me == null)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final markers = <Marker>[
      Marker(
        point: LatLng(me.lat, me.lon),
        width: 42,
        height: 42,
        child: const Icon(
          Icons.person_pin_circle,
          color: Colors.blue,
          size: 36,
        ),
      ),
      if (_target != null)
        Marker(
          point: LatLng(_target!.lat, _target!.lon),
          width: 42,
          height: 42,
          child: const Icon(Icons.flag, color: Colors.green, size: 32),
        ),
    ];
    final polylines = _line.isEmpty
        ? <Polyline>[]
        : [Polyline(points: _line, strokeWidth: 4)];

    return Scaffold(
      appBar: AppBar(title: const Text('Iteration 4 – Routing + Fallback')),
      body: Column(
        children: [
          if (_error != null) ErrorBanner(message: _error!, onRetry: _load),
          Expanded(
            child: MapView(
              center: LatLng(me.lat, me.lon),
              markers: markers,
              polylines: polylines,
            ),
          ),
        ],
      ),
    );
  }
}
