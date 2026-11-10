// lib/services/weather_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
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

    final url = Uri.parse(
      '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
    );
    final response =
        await _client.get(url).timeout(const Duration(seconds: 12));

    if (response.statusCode == 200) {
      final model = WeatherModel.fromJson(jsonDecode(response.body));
      _cachedWeather = model;
      _lastWeatherFetch = now;
      _cachedLat = lat;
      _cachedLon = lon;
      return model;
    }
    throw Exception('Failed to fetch weather: ${response.statusCode}');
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
      'https://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$_apiKey',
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
