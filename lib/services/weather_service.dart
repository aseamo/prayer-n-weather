// lib/services/weather_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../models/air_quality_model.dart';
import '../config/secrets.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String _apiKey = Secrets.openWeatherApiKey;

  static Future<WeatherModel> getWeather(double lat, double lon) async {
    final url = Uri.parse(
      '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return WeatherModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch weather: ${response.statusCode}');
  }

  static Future<AirQualityModel> getAirQuality(double lat, double lon) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$_apiKey',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return AirQualityModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch air quality: ${response.statusCode}');
  }

  static String getWeatherIconUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  }
}
