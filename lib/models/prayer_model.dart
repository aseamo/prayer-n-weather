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
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Malformed prayer times response');
    }
    final timings = data['timings'];
    final dateInfo = data['date'];
    final meta = data['meta'];
    if (timings is! Map<String, dynamic> || dateInfo is! Map<String, dynamic>) {
      throw const FormatException('Malformed prayer times response');
    }

    final hijri = dateInfo['hijri'];
    final hijriMonth = hijri is Map<String, dynamic> ? hijri['month'] : null;
    if (hijri is! Map<String, dynamic> || hijriMonth is! Map<String, dynamic>) {
      throw const FormatException('Malformed prayer times response');
    }

    final fajr = timings['Fajr'];
    final sunrise = timings['Sunrise'];
    final dhuhr = timings['Dhuhr'];
    final asr = timings['Asr'];
    final maghrib = timings['Maghrib'];
    final isha = timings['Isha'];
    if (fajr is! String ||
        sunrise is! String ||
        dhuhr is! String ||
        asr is! String ||
        maghrib is! String ||
        isha is! String) {
      throw const FormatException('Malformed prayer times response');
    }

    final methodObj = meta is Map<String, dynamic> ? meta['method'] : null;
    final String rawMethodName = customMethodName ??
        ((methodObj is Map<String, dynamic> ? methodObj['name'] as String? : null) ??
            'Custom');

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
      imsak: _cleanTime((timings['Imsak'] as String?) ?? '05:30'),
      fajr: _cleanTime(fajr),
      sunrise: _cleanTime(sunrise),
      dhuhr: _cleanTime(dhuhr),
      asr: _cleanTime(asr),
      maghrib: _cleanTime(maghrib),
      isha: _cleanTime(isha),
      date: (dateInfo['readable'] as String?) ?? '',
      hijriDate:
          '${hijri['day'] ?? ''} ${hijriMonth['en'] ?? ''} ${hijri['year'] ?? ''} AH',
      methodName: cleanMethodName,
    );
  }

  static String _cleanTime(String time) {
    return time.split(' ')[0];
  }

  List<Map<String, String>> get allPrayers => [
        {'name': 'Imsak', 'time': imsak, 'key': 'Imsak'},
        {'name': 'Subuh', 'time': fajr, 'key': 'Fajr'},
        {'name': 'Syuruk', 'time': sunrise, 'key': 'Sunrise'},
        {'name': 'Zohor', 'time': dhuhr, 'key': 'Dhuhr'},
        {'name': 'Asar', 'time': asr, 'key': 'Asr'},
        {'name': 'Maghrib', 'time': maghrib, 'key': 'Maghrib'},
        {'name': 'Isyak', 'time': isha, 'key': 'Isha'},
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
