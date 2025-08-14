// ==== ADD YOUR API KEYS HERE ====
// Create free keys at: openweathermap.org, opentripmap.io
const String kOpenWeatherApiKey = 'key';
const String kOpenTripMapApiKey = 'key';

// Nominatim requires a descriptive User-Agent per usage policy:
const String kUserAgent =
    'AlisonTshala-ResilienceDemo/1.0 (education use; contact: you@example.com)';

// Fallback position (Cape Town)
const double kFallbackLat = -33.9249;
const double kFallbackLon = 18.4241;

// Cache TTLs (seconds)
const int kWeatherCacheTtl = 900; // 15 minutes
const int kGeocodeCacheTtl = 86400; // 24h
const int kPoiCacheTtl = 86400; // 24h
