// lib/models/prayer_model.dart
class CalculationMethod {
  final int id;
  final String name;
  final String region;
  const CalculationMethod(this.id, this.name, this.region);
}

class PrayerTimesModel {
  final String imsak;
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
    CalculationMethod(17, 'JAKIM', 'Jabatan Kemajuan Islam Malaysia'),
    CalculationMethod(11, 'MUIS', 'Majlis Ugama Islam Singapura'),
    CalculationMethod(20, 'Kemenag', 'Kementerian Agama Republik Indonesia'),
    CalculationMethod(4, 'Umm Al-Qura', 'Makkah, Saudi Arabia'),
    CalculationMethod(8, 'Gulf Region', 'UAE, Qatar, Kuwait, Oman, Bahrain'),
    CalculationMethod(3, 'Muslim World League (MWL)', 'Global / Europe'),
    CalculationMethod(5, 'Egyptian General Authority', 'Egypt & Middle East'),
    CalculationMethod(1, 'Univ. Islamic Sciences Karachi', 'Pakistan, India, BD'),
    CalculationMethod(2, 'ISNA', 'North America (US & Canada)'),
    CalculationMethod(13, 'Diyanet', 'Turkey'),
  ];

  PrayerTimesModel({
    required this.imsak,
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

  factory PrayerTimesModel.fromJson(
    Map<String, dynamic> json, {
    String? customMethodName,
  }) {
    final timings = json['data']['timings'];
    final dateInfo = json['data']['date'];
    final meta = json['data']['meta'];
    final String rawMethodName =
        customMethodName ?? (meta?['method']?['name'] ?? 'Custom');

    // Normalise method display name
    String cleanMethodName = rawMethodName;
    if (rawMethodName.contains('Jabatan Kemajuan Islam') ||
        rawMethodName.contains('JAKIM')) {
      cleanMethodName = 'Jabatan Kemajuan Islam Malaysia (JAKIM)';
    } else if (rawMethodName.contains('Singapura') ||
        rawMethodName.contains('MUIS')) {
      cleanMethodName = 'Majlis Ugama Islam Singapura (MUIS)';
    }

    return PrayerTimesModel(
      imsak: _cleanTime(timings['Imsak'] ?? '05:30'),
      fajr: _cleanTime(timings['Fajr']),
      sunrise: _cleanTime(timings['Sunrise']),
      dhuhr: _cleanTime(timings['Dhuhr']),
      asr: _cleanTime(timings['Asr']),
      maghrib: _cleanTime(timings['Maghrib']),
      isha: _cleanTime(timings['Isha']),
      date: dateInfo['readable'] ?? '',
      hijriDate:
          '${dateInfo['hijri']['day']} ${dateInfo['hijri']['month']['en']} ${dateInfo['hijri']['year']} AH',
      methodName: cleanMethodName,
    );
  }

  static String _cleanTime(String time) {
    return time.split(' ')[0];
  }

  List<Map<String, String>> get allPrayers => [
        {'name': 'Imsak', 'time': imsak, 'icon': '⏳', 'key': 'Imsak'},
        {'name': 'Subuh', 'time': fajr, 'icon': '🌙', 'key': 'Fajr'},
        {'name': 'Syuruk', 'time': sunrise, 'icon': '🌅', 'key': 'Sunrise'},
        {'name': 'Zohor', 'time': dhuhr, 'icon': '☀️', 'key': 'Dhuhr'},
        {'name': 'Asar', 'time': asr, 'icon': '🌤️', 'key': 'Asr'},
        {'name': 'Maghrib', 'time': maghrib, 'icon': '🌇', 'key': 'Maghrib'},
        {'name': 'Isyak', 'time': isha, 'icon': '🌃', 'key': 'Isha'},
      ];

  String? get nextPrayer {
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;

    for (final prayer in allPrayers) {
      // Don't show Imsak or Syuruk as the "Next" prayer label if we want the next obligatory Salah,
      // but showing them is helpful. Let's find the next prayer event
      final parts = prayer['time']!.split(':');
      if (parts.length >= 2) {
        final prayerMinutes =
            int.parse(parts[0]) * 60 + int.parse(parts[1]);
        if (prayerMinutes > currentMinutes) {
          return prayer['name'];
        }
      }
    }
    return 'Subuh';
  }
}
