import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapView extends StatelessWidget {
  final LatLng center;
  final double zoom;
  final List<Marker> markers;
  final List<Polyline> polylines;
  final bool preferFallbackTiles;

  const MapView({
    super.key,
    required this.center,
    this.zoom = 15,
    this.markers = const [],
    this.polylines = const [],
    this.preferFallbackTiles = false,
  });

  @override
  Widget build(BuildContext context) {
    final tileUrlPrimary = "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png";
    final tileUrlFallback =
        "https://tile.openstreetmap.org/{z}/{x}/{y}.png"; // no subdomains

    return FlutterMap(
      options: MapOptions(initialCenter: center, initialZoom: zoom),
      children: [
        TileLayer(
          urlTemplate: preferFallbackTiles ? tileUrlFallback : tileUrlPrimary,
          subdomains: preferFallbackTiles ? const [] : const ['a', 'b', 'c'],
          tileProvider: NetworkTileProvider(),
          // If primary fails in your network, toggle preferFallbackTiles=true
        ),
        if (polylines.isNotEmpty) PolylineLayer(polylines: polylines),
        if (markers.isNotEmpty) MarkerLayer(markers: markers),
      ],
    );
  }
}
