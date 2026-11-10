// lib/services/prayer_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prayer_model.dart';

class PrayerService {
  static const String _baseUrl = 'https://api.aladhan.com/v1';
  static const String _prefMethodKey = 'prayer_calculation_method';
  static const String _prefSchoolKey = 'prayer_juristic_school';

  static final Map<String, PrayerTimesModel> _memoryCache = {};
  static final http.Client _client = http.Client();

  static void clearCache() {
    _memoryCache.clear();
  }

  static int autoDetectMethod(String countryCode) {
    switch (countryCode.toUpperCase().trim()) {
      case 'MY':
      case 'MYS':
        return 11; // JAKIM (Malaysia)
      case 'ID':
      case 'IDN':
        return 20; // Kemenag (Indonesia)
      case 'SG':
      case 'SGP':
        return 8; // MUIS (Singapore)
      case 'SA':
      case 'SAU':
        return 4; // Umm Al-Qura (Saudi Arabia)
      case 'EG':
      case 'EGY':
        return 5; // Egyptian General Authority
      case 'TR':
      case 'TUR':
        return 13; // Diyanet (Turkey)
      case 'PK':
      case 'PAK':
      case 'IN':
      case 'IND':
      case 'BD':
      case 'BGD':
        return 1; // Karachi
      case 'US':
      case 'USA':
      case 'CA':
      case 'CAN':
        return 2; // ISNA (North America)
      default:
        return 3; // Muslim World League (MWL)
    }
  }

  static Future<int?> getSavedMethod() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_prefMethodKey);
  }

  static Future<void> saveMethod(int methodId) async {
    clearCache();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefMethodKey, methodId);
  }

  static Future<int> getSavedSchool() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_prefSchoolKey) ?? 0; // 0 = Shafi'i/Standard, 1 = Hanafi
  }

  static Future<void> saveSchool(int schoolId) async {
    clearCache();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefSchoolKey, schoolId);
  }

  static Future<PrayerTimesModel> getPrayerTimes(
    double lat,
    double lon, {
    String? countryCode,
    int? customMethod,
    int? customSchool,
    bool forceRefresh = false,
  }) async {
    final now = DateTime.now();
    final date =
        '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';

    final savedMethod = await getSavedMethod();
    final int method = customMethod ??
        savedMethod ??
        (countryCode != null ? autoDetectMethod(countryCode) : 3);

    final savedSchool = await getSavedSchool();
    final int school = customSchool ?? savedSchool;

    final cacheKey =
        '${date}_${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}_m${method}_s$school';

    if (!forceRefresh && _memoryCache.containsKey(cacheKey)) {
      return _memoryCache[cacheKey]!;
    }

    final url = Uri.parse(
      '$_baseUrl/timings/$date?latitude=$lat&longitude=$lon&method=$method&school=$school',
    );

    final response = await _client.get(url).timeout(const Duration(seconds: 12));
    if (response.statusCode == 200) {
      final model = PrayerTimesModel.fromJson(jsonDecode(response.body));
      _memoryCache[cacheKey] = model;
      return model;
    }
    throw Exception('Failed to fetch prayer times: ${response.statusCode}');
  }
}
