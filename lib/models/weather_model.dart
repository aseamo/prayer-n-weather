// lib/models/weather_model.dart

class HourlyForecast {
  final DateTime time;
  final double temp;
  final double pop; // 0.0 - 1.0
  final double windSpeedKph;
  final String iconCode;
  final String condition;

  HourlyForecast({
    required this.time,
    required this.temp,
    required this.pop,
    required this.windSpeedKph,
    required this.iconCode,
    required this.condition,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    final weatherList = json['weather'] as List?;
    final firstWeather = (weatherList != null && weatherList.isNotEmpty)
        ? weatherList[0] as Map<String, dynamic>
        : <String, dynamic>{};

    final windObj = json['wind'] as Map<String, dynamic>? ?? {};
    final windMps = (windObj['speed'] as num?)?.toDouble() ?? 0.0;

    return HourlyForecast(
      time: DateTime.fromMillisecondsSinceEpoch((json['dt'] as int) * 1000),
      temp: (json['main']?['temp'] as num?)?.toDouble() ?? 0.0,
      pop: (json['pop'] as num?)?.toDouble() ?? 0.0,
      windSpeedKph: (windMps * 3.6),
      iconCode: firstWeather['icon'] ?? '01d',
      condition: firstWeather['main'] ?? '',
    );
  }
}

class DailyForecast {
  final String dayName;
  final DateTime date;
  final double tempMin;
  final double tempMax;
  final String iconCode;
  final String condition;

  DailyForecast({
    required this.dayName,
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.iconCode,
    required this.condition,
  });
}

class WeatherModel {
  final String city;
  final String country;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed; // m/s
  final double windSpeedKph; // km/h
  final double precipitationPop; // 0 - 100%
  final String description;
  final String iconCode;
  final int sunrise;
  final int sunset;
  final double lat;
  final double lon;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  WeatherModel({
    required this.city,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
    required this.windSpeedKph,
    required this.precipitationPop,
    required this.description,
    required this.iconCode,
    required this.sunrise,
    required this.sunset,
    required this.lat,
    required this.lon,
    this.hourly = const [],
    this.daily = const [],
  });

  factory WeatherModel.fromJson(
    Map<String, dynamic> json, {
    List<HourlyForecast> hourly = const [],
    List<DailyForecast> daily = const [],
  }) {
    final windMps = (json['wind']?['speed'] as num?)?.toDouble() ?? 0.0;
    final pop = hourly.isNotEmpty ? hourly.first.pop * 100 : 0.0;

    return WeatherModel(
      city: json['name'] ?? 'Unknown',
      country: json['sys']?['country'] ?? '',
      temperature: (json['main']?['temp'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (json['main']?['feels_like'] as num?)?.toDouble() ?? 0.0,
      tempMin: (json['main']?['temp_min'] as num?)?.toDouble() ?? 0.0,
      tempMax: (json['main']?['temp_max'] as num?)?.toDouble() ?? 0.0,
      humidity: json['main']?['humidity'] as int? ?? 0,
      windSpeed: windMps,
      windSpeedKph: windMps * 3.6,
      precipitationPop: pop,
      description: (json['weather'] as List?)?[0]?['description'] ?? '',
      iconCode: (json['weather'] as List?)?[0]?['icon'] ?? '01d',
      sunrise: json['sys']?['sunrise'] as int? ?? 0,
      sunset: json['sys']?['sunset'] as int? ?? 0,
      lat: (json['coord']?['lat'] as num?)?.toDouble() ?? 0.0,
      lon: (json['coord']?['lon'] as num?)?.toDouble() ?? 0.0,
      hourly: hourly,
      daily: daily,
    );
  }

  WeatherModel copyWith({
    List<HourlyForecast>? hourly,
    List<DailyForecast>? daily,
  }) {
    return WeatherModel(
      city: city,
      country: country,
      temperature: temperature,
      feelsLike: feelsLike,
      tempMin: tempMin,
      tempMax: tempMax,
      humidity: humidity,
      windSpeed: windSpeed,
      windSpeedKph: windSpeedKph,
      precipitationPop: hourly != null && hourly.isNotEmpty
          ? hourly.first.pop * 100
          : precipitationPop,
      description: description,
      iconCode: iconCode,
      sunrise: sunrise,
      sunset: sunset,
      lat: lat,
      lon: lon,
      hourly: hourly ?? this.hourly,
      daily: daily ?? this.daily,
    );
  }
}
