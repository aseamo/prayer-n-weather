// lib/services/prayer_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prayer_model.dart';

class PrayerService {
  static const String _host = 'api.aladhan.com';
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
        return 17; // Jabatan Kemajuan Islam Malaysia (JAKIM)
      case 'SG':
      case 'SGP':
        return 11; // Majlis Ugama Islam Singapura (MUIS)
      case 'ID':
      case 'IDN':
        return 20; // Kementerian Agama RI (Kemenag)
      case 'SA':
      case 'SAU':
        return 4; // Umm Al-Qura (Saudi Arabia)
      case 'AE':
      case 'ARE':
      case 'QA':
      case 'QAT':
      case 'KW':
      case 'KWT':
      case 'OM':
      case 'OMN':
      case 'BH':
      case 'BHR':
        return 8; // Gulf Region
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
    if (!lat.isFinite || lat < -90 || lat > 90) {
      throw ArgumentError.value(lat, 'lat', 'Latitude must be between -90 and 90');
    }
    if (!lon.isFinite || lon < -180 || lon > 180) {
      throw ArgumentError.value(lon, 'lon', 'Longitude must be between -180 and 180');
    }

    final now = DateTime.now();
    final date =
        '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';

    var savedMethod = await getSavedMethod();

    // Migrate any legacy bug where Malaysia was mistakenly saved as 11 (MUIS Singapore)
    final cleanCountry = countryCode?.toUpperCase().trim() ?? '';
    if ((cleanCountry == 'MY' || cleanCountry == 'MYS') && savedMethod == 11) {
      await saveMethod(17);
      savedMethod = 17;
    }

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

    final Uri url;
    String? customDisplayName;

    if (method == 17) {
      // Official JAKIM Malaysia Standard:
      // In 2019/2020, JAKIM officially updated the Subuh (Fajr) parameter to 18° (formerly 20°).
      // At 18° + official Malaysian ihtiyat (+2 min Fajr, +3 min Dhuhr, +1 min Asr, +2 min Maghrib, +1 min Isha),
      // this matches official JAKIM e-Solat timings to the minute.
      url = Uri.https(_host, '/v1/timings/$date', {
        'latitude': lat.toString(),
        'longitude': lon.toString(),
        'method': '99',
        'methodSettings': '18,null,18',
        'tune': '0,2,0,3,1,0,2,1,0',
        'school': school.toString(),
      });
      customDisplayName = 'Jabatan Kemajuan Islam Malaysia (JAKIM)';
    } else if (method == 11) {
      url = Uri.https(_host, '/v1/timings/$date', {
        'latitude': lat.toString(),
        'longitude': lon.toString(),
        'method': '11',
        'school': school.toString(),
      });
      customDisplayName = 'Majlis Ugama Islam Singapura (MUIS)';
    } else {
      url = Uri.https(_host, '/v1/timings/$date', {
        'latitude': lat.toString(),
        'longitude': lon.toString(),
        'method': method.toString(),
        'school': school.toString(),
      });
    }

    final response =
        await _client.get(url).timeout(const Duration(seconds: 12));
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Malformed prayer times response');
      }
      final model = PrayerTimesModel.fromJson(
        decoded,
        customMethodName: customDisplayName,
      );
      _memoryCache[cacheKey] = model;
      return model;
    }
    throw Exception('Failed to fetch prayer times: ${response.statusCode}');
  }
}
