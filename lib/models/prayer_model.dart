// lib/models/prayer_model.dart
class CalculationMethod {
  final int id;
  final String name;
  final String region;
  const CalculationMethod(this.id, this.name, this.region);
}

class PrayerTimesModel {
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final String date;
  final String hijriDate;
  final String methodName;

  static const List<CalculationMethod> availableMethods = [
    CalculationMethod(11, 'JAKIM', 'Malaysia'),
    CalculationMethod(20, 'Kemenag', 'Indonesia'),
    CalculationMethod(8, 'MUIS', 'Singapore & Gulf'),
    CalculationMethod(4, 'Umm Al-Qura', 'Makkah / Saudi Arabia'),
    CalculationMethod(3, 'Muslim World League (MWL)', 'Global / Europe'),
    CalculationMethod(5, 'Egyptian General Authority', 'Egypt & Middle East'),
    CalculationMethod(1, 'Univ. Islamic Sciences Karachi', 'Pakistan, India, BD'),
    CalculationMethod(2, 'ISNA', 'North America'),
    CalculationMethod(13, 'Diyanet', 'Turkey'),
  ];

  PrayerTimesModel({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
    required this.hijriDate,
    this.methodName = 'Auto (Detected)',
  });

  factory PrayerTimesModel.fromJson(Map<String, dynamic> json) {
    final timings = json['data']['timings'];
    final dateInfo = json['data']['date'];
    final meta = json['data']['meta'];
    final methodInfo = meta?['method']?['name'] ?? 'Custom';

    return PrayerTimesModel(
      fajr: _cleanTime(timings['Fajr']),
      sunrise: _cleanTime(timings['Sunrise']),
      dhuhr: _cleanTime(timings['Dhuhr']),
      asr: _cleanTime(timings['Asr']),
      maghrib: _cleanTime(timings['Maghrib']),
      isha: _cleanTime(timings['Isha']),
      date: dateInfo['readable'] ?? '',
      hijriDate:
          '${dateInfo['hijri']['day']} ${dateInfo['hijri']['month']['en']} ${dateInfo['hijri']['year']} AH',
      methodName: methodInfo,
    );
  }

  static String _cleanTime(String time) {
    return time.split(' ')[0];
  }

  List<Map<String, String>> get allPrayers => [
        {'name': 'Fajr', 'time': fajr, 'icon': '🌙'},
        {'name': 'Sunrise', 'time': sunrise, 'icon': '🌅'},
        {'name': 'Dhuhr', 'time': dhuhr, 'icon': '☀️'},
        {'name': 'Asr', 'time': asr, 'icon': '🌤️'},
        {'name': 'Maghrib', 'time': maghrib, 'icon': '🌇'},
        {'name': 'Isha', 'time': isha, 'icon': '🌃'},
      ];

  String? get nextPrayer {
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;

    for (final prayer in allPrayers) {
      final parts = prayer['time']!.split(':');
      if (parts.length >= 2) {
        final prayerMinutes =
            int.parse(parts[0]) * 60 + int.parse(parts[1]);
        if (prayerMinutes > currentMinutes) {
          return prayer['name'];
        }
      }
    }
    return 'Fajr';
  }
}
