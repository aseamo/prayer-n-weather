// lib/models/prayer_model.dart
class PrayerTimesModel {
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final String date;
  final String hijriDate;

  PrayerTimesModel({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
    required this.hijriDate,
  });

  factory PrayerTimesModel.fromJson(Map<String, dynamic> json) {
    final timings = json['data']['timings'];
    final dateInfo = json['data']['date'];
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
    );
  }

  static String _cleanTime(String time) {
    // Remove timezone offset if present e.g. "05:30 (WIB)"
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
    return 'Fajr'; // next day
  }
}
