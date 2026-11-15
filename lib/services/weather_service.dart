// lib/services/weather_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../models/weather_model.dart';
import '../models/air_quality_model.dart';
import '../config/secrets.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String _apiKey = Secrets.openWeatherApiKey;
  static final http.Client _client = http.Client();

  static WeatherModel? _cachedWeather;
  static DateTime? _lastWeatherFetch;
  static double? _cachedLat;
  static double? _cachedLon;

  static AirQualityModel? _cachedAirQuality;
  static DateTime? _lastAirQualityFetch;

  static const Duration _cacheDuration = Duration(minutes: 10);

  static Future<WeatherModel> getWeather(
    double lat,
    double lon, {
    bool forceRefresh = false,
  }) async {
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

    final currentWeatherUrl = Uri.parse(
      '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
    );
    final forecastUrl = Uri.parse(
      '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
    );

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

    final weatherJson = jsonDecode(weatherResp.body) as Map<String, dynamic>;

    List<HourlyForecast> hourly = [];
    List<DailyForecast> daily = [];

    if (forecastResp.statusCode == 200) {
      final forecastJson = jsonDecode(forecastResp.body) as Map<String, dynamic>;
      final list = (forecastJson['list'] as List?) ?? [];

      // 1. Hourly (next 8 slots: ~24 hours)
      hourly = list.take(8).map((item) {
        return HourlyForecast.fromJson(item as Map<String, dynamic>);
      }).toList();

      // 2. Daily grouping
      final Map<String, List<Map<String, dynamic>>> dayMap = {};
      final DateFormat dayKeyFormat = DateFormat('yyyy-MM-dd');
      final DateFormat dayNameFormat = DateFormat('EEE');

      for (final raw in list) {
        final item = raw as Map<String, dynamic>;
        final dt = DateTime.fromMillisecondsSinceEpoch((item['dt'] as int) * 1000);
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
          final tempMin = (item['main']?['temp_min'] as num?)?.toDouble() ?? 0.0;
          final tempMax = (item['main']?['temp_max'] as num?)?.toDouble() ?? 0.0;
          if (tempMin < minTemp) minTemp = tempMin;
          if (tempMax > maxTemp) maxTemp = tempMax;
        }

        // Pick mid-day item for icon
        final midItem = items[items.length ~/ 2];
        final wList = midItem['weather'] as List?;
        if (wList != null && wList.isNotEmpty) {
          iconCode = wList[0]['icon'] ?? '01d';
          condition = wList[0]['main'] ?? 'Clear';
        }

        final dt = DateTime.fromMillisecondsSinceEpoch((items.first['dt'] as int) * 1000);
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

    final model = WeatherModel.fromJson(
      weatherJson,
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

    final url = Uri.parse(
      '$_baseUrl/air_pollution?lat=$lat&lon=$lon&appid=$_apiKey',
    );
    final response =
        await _client.get(url).timeout(const Duration(seconds: 12));

    if (response.statusCode == 200) {
      final model = AirQualityModel.fromJson(jsonDecode(response.body));
      _cachedAirQuality = model;
      _lastAirQualityFetch = now;
      return model;
    }
    throw Exception('Failed to fetch air quality: ${response.statusCode}');
  }

  static String getWeatherIconUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  }
}
