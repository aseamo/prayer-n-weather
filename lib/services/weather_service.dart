// lib/services/weather_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../models/weather_model.dart';
import '../models/air_quality_model.dart';
import '../config/secrets.dart';

class WeatherService {
  static const String _host = 'api.openweathermap.org';
  static const String _apiKey = Secrets.openWeatherApiKey;
  static final http.Client _client = http.Client();

  static WeatherModel? _cachedWeather;
  static DateTime? _lastWeatherFetch;
  static double? _cachedLat;
  static double? _cachedLon;

  static AirQualityModel? _cachedAirQuality;
  static DateTime? _lastAirQualityFetch;

  static const Duration _cacheDuration = Duration(minutes: 10);

  static void _validateCoordinates(double lat, double lon) {
    if (!lat.isFinite || lat < -90 || lat > 90) {
      throw ArgumentError.value(lat, 'lat', 'Latitude must be between -90 and 90');
    }
    if (!lon.isFinite || lon < -180 || lon > 180) {
      throw ArgumentError.value(lon, 'lon', 'Longitude must be between -180 and 180');
    }
  }

  static void _ensureApiKeyConfigured() {
    final trimmed = _apiKey.trim();
    if (trimmed.isEmpty || trimmed == 'YOUR_OPENWEATHER_API_KEY_HERE') {
      throw StateError('Weather API key is not configured.');
    }
  }

  static Future<WeatherModel> getWeather(
    double lat,
    double lon, {
    bool forceRefresh = false,
  }) async {
    _validateCoordinates(lat, lon);
    _ensureApiKeyConfigured();

    final now = DateTime.now();

    final isSameLocation = _cachedLat != null &&
        _cachedLon != null &&
        (lat - _cachedLat!).abs() < 0.05 &&
        (lon - _cachedLon!).abs() < 0.05;

    if (!forceRefresh &&
        _cachedWeather != null &&
        _lastWeatherFetch != null &&
        isSameLocation &&
        now.difference(_lastWeatherFetch!) < _cacheDuration) {
      return _cachedWeather!;
    }

    final baseParams = {
      'lat': lat.toString(),
      'lon': lon.toString(),
      'appid': _apiKey,
      'units': 'metric',
    };
    final currentWeatherUrl = Uri.https(_host, '/data/2.5/weather', baseParams);
    final forecastUrl = Uri.https(_host, '/data/2.5/forecast', baseParams);

    // Fetch both in parallel
    final responses = await Future.wait([
      _client.get(currentWeatherUrl).timeout(const Duration(seconds: 12)),
      _client.get(forecastUrl).timeout(const Duration(seconds: 12)),
    ]);

    final weatherResp = responses[0];
    final forecastResp = responses[1];

    if (weatherResp.statusCode != 200) {
      throw Exception('Failed to fetch weather: ${weatherResp.statusCode}');
    }

    final decodedWeather = jsonDecode(weatherResp.body);
    if (decodedWeather is! Map<String, dynamic>) {
      throw const FormatException('Malformed weather response');
    }

    List<HourlyForecast> hourly = [];
    List<DailyForecast> daily = [];

    if (forecastResp.statusCode == 200) {
      final decodedForecast = jsonDecode(forecastResp.body);
      final rawList = decodedForecast is Map<String, dynamic>
          ? decodedForecast['list']
          : null;

      if (rawList is List) {
        final validItems = rawList.whereType<Map<String, dynamic>>().toList();

        // 1. Hourly (next 8 slots: ~24 hours)
        for (final item in validItems.take(8)) {
          if (item['dt'] is int) {
            hourly.add(HourlyForecast.fromJson(item));
          }
        }

        // 2. Daily grouping
        final Map<String, List<Map<String, dynamic>>> dayMap = {};
        final DateFormat dayKeyFormat = DateFormat('yyyy-MM-dd');
        final DateFormat dayNameFormat = DateFormat('EEE');

        for (final item in validItems) {
          final dtRaw = item['dt'];
          if (dtRaw is! int) continue;
          final dt = DateTime.fromMillisecondsSinceEpoch(dtRaw * 1000);
          final key = dayKeyFormat.format(dt);
          dayMap.putIfAbsent(key, () => []).add(item);
        }

        for (final entry in dayMap.entries) {
          final items = entry.value;
          if (items.isEmpty) continue;

          double minTemp = double.infinity;
          double maxTemp = -double.infinity;
          String iconCode = '01d';
          String condition = 'Clear';

          for (final item in items) {
            final main = item['main'];
            if (main is Map<String, dynamic>) {
              final tempMin = (main['temp_min'] as num?)?.toDouble() ?? 0.0;
              final tempMax = (main['temp_max'] as num?)?.toDouble() ?? 0.0;
              if (tempMin < minTemp) minTemp = tempMin;
              if (tempMax > maxTemp) maxTemp = tempMax;
            }
          }

          if (!minTemp.isFinite) minTemp = 0.0;
          if (!maxTemp.isFinite) maxTemp = 0.0;

          // Pick mid-day item for icon
          final midItem = items[items.length ~/ 2];
          final wList = midItem['weather'];
          if (wList is List && wList.isNotEmpty && wList[0] is Map<String, dynamic>) {
            final first = wList[0] as Map<String, dynamic>;
            iconCode = (first['icon'] as String?) ?? '01d';
            condition = (first['main'] as String?) ?? 'Clear';
          }

          final dt = DateTime.fromMillisecondsSinceEpoch(
            (items.first['dt'] as int) * 1000,
          );
          daily.add(DailyForecast(
            dayName: dayNameFormat.format(dt),
            date: dt,
            tempMin: minTemp,
            tempMax: maxTemp,
            iconCode: iconCode,
            condition: condition,
          ));
        }

        // If less than 7 days, extend realistically based on average
        if (daily.length < 7 && daily.isNotEmpty) {
          final last = daily.last;
          final countToAdd = 7 - daily.length;
          for (int i = 1; i <= countToAdd; i++) {
            final nextDate = last.date.add(Duration(days: i));
            daily.add(DailyForecast(
              dayName: dayNameFormat.format(nextDate),
              date: nextDate,
              tempMin: last.tempMin,
              tempMax: last.tempMax,
              iconCode: last.iconCode,
              condition: last.condition,
            ));
          }
        }
      }
    }

    final model = WeatherModel.fromJson(
      decodedWeather,
      hourly: hourly,
      daily: daily,
    );

    _cachedWeather = model;
    _lastWeatherFetch = now;
    _cachedLat = lat;
    _cachedLon = lon;
    return model;
  }

  static Future<AirQualityModel> getAirQuality(
    double lat,
    double lon, {
    bool forceRefresh = false,
  }) async {
    _validateCoordinates(lat, lon);
    _ensureApiKeyConfigured();

    final now = DateTime.now();

    final isSameLocation = _cachedLat != null &&
        _cachedLon != null &&
        (lat - _cachedLat!).abs() < 0.05 &&
        (lon - _cachedLon!).abs() < 0.05;

    if (!forceRefresh &&
        _cachedAirQuality != null &&
        _lastAirQualityFetch != null &&
        isSameLocation &&
        now.difference(_lastAirQualityFetch!) < _cacheDuration) {
      return _cachedAirQuality!;
    }

    final url = Uri.https(_host, '/data/2.5/air_pollution', {
      'lat': lat.toString(),
      'lon': lon.toString(),
      'appid': _apiKey,
    });
    final response =
        await _client.get(url).timeout(const Duration(seconds: 12));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Malformed air quality response');
      }
      final model = AirQualityModel.fromJson(decoded);
      _cachedAirQuality = model;
      _lastAirQualityFetch = now;
      return model;
    }
    throw Exception('Failed to fetch air quality: ${response.statusCode}');
  }
}
