class Poi {
  final String name;
  final double lat;
  final double lon;
  Poi({required this.name, required this.lat, required this.lon});

  Map<String, dynamic> toJson() => {'name': name, 'lat': lat, 'lon': lon};
  factory Poi.fromJson(Map<String, dynamic> j) => Poi(
    name: j['name'],
    lat: (j['lat'] as num).toDouble(),
    lon: (j['lon'] as num).toDouble(),
  );
}
