class WeatherNow {
  final double tempC;
  final String description;
  final int timestamp;
  WeatherNow({
    required this.tempC,
    required this.description,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'tempC': tempC,
    'description': description,
    'timestamp': timestamp,
  };

  factory WeatherNow.fromJson(Map<String, dynamic> j) => WeatherNow(
    tempC: (j['tempC'] as num).toDouble(),
    description: j['description'] as String,
    timestamp: j['timestamp'] as int,
  );
}
