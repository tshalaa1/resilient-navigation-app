class Coordinates {
  final double lat;
  final double lon;
  const Coordinates(this.lat, this.lon);

  Map<String, dynamic> toJson() => {'lat': lat, 'lon': lon};
  factory Coordinates.fromJson(Map<String, dynamic> j) =>
      Coordinates((j['lat'] as num).toDouble(), (j['lon'] as num).toDouble());
}
