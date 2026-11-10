// lib/services/prayer_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prayer_model.dart';

class PrayerService {
  static const String _baseUrl = 'https://api.aladhan.com/v1';

  static Future<PrayerTimesModel> getPrayerTimes(
    double lat,
    double lon,
  ) async {
    final now = DateTime.now();
    final date = '${now.day}-${now.month}-${now.year}';
    final url = Uri.parse(
      '$_baseUrl/timings/$date?latitude=$lat&longitude=$lon&method=2',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return PrayerTimesModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch prayer times: ${response.statusCode}');
  }
}
