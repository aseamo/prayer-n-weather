// lib/models/air_quality_model.dart
class AirQualityModel {
  final int aqi; // 1=Good, 2=Fair, 3=Moderate, 4=Poor, 5=Very Poor
  final double co;
  final double no;
  final double no2;
  final double o3;
  final double so2;
  final double pm2_5;
  final double pm10;
  final double nh3;

  AirQualityModel({
    required this.aqi,
    required this.co,
    required this.no,
    required this.no2,
    required this.o3,
    required this.so2,
    required this.pm2_5,
    required this.pm10,
    required this.nh3,
  });

  factory AirQualityModel.fromJson(Map<String, dynamic> json) {
    final list = json['list'];
    if (list is! List || list.isEmpty || list[0] is! Map<String, dynamic>) {
      throw const FormatException('Malformed air quality response');
    }
    final first = list[0] as Map<String, dynamic>;
    final main = first['main'];
    final components = first['components'];
    if (main is! Map<String, dynamic> || components is! Map<String, dynamic>) {
      throw const FormatException('Malformed air quality response');
    }

    return AirQualityModel(
      aqi: (main['aqi'] as num?)?.toInt() ?? 0,
      co: (components['co'] as num?)?.toDouble() ?? 0.0,
      no: (components['no'] as num?)?.toDouble() ?? 0.0,
      no2: (components['no2'] as num?)?.toDouble() ?? 0.0,
      o3: (components['o3'] as num?)?.toDouble() ?? 0.0,
      so2: (components['so2'] as num?)?.toDouble() ?? 0.0,
      pm2_5: (components['pm2_5'] as num?)?.toDouble() ?? 0.0,
      pm10: (components['pm10'] as num?)?.toDouble() ?? 0.0,
      nh3: (components['nh3'] as num?)?.toDouble() ?? 0.0,
    );
  }

  String get aqiLabel {
    switch (aqi) {
      case 1: return 'Good';
      case 2: return 'Fair';
      case 3: return 'Moderate';
      case 4: return 'Poor';
      case 5: return 'Very Poor';
      default: return 'Unknown';
    }
  }
}
