import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/constants.dart';
import '../ui/map_view.dart';

void runAppIteration() => runApp(const Iteration0App());

class Iteration0App extends StatelessWidget {
  const Iteration0App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Iteration 0 – Baseline',
      home: const Iteration0Screen(),
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
    );
  }
}

class Iteration0Screen extends StatelessWidget {
  const Iteration0Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final center = LatLng(kFallbackLat, kFallbackLon);
    final markers = [
      Marker(
        point: center,
        width: 40,
        height: 40,
        child: const Icon(Icons.location_pin, size: 36, color: Colors.red),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Iteration 0 – Baseline Map')),
      body: MapView(center: center, zoom: 15, markers: markers),
    );
  }
}
