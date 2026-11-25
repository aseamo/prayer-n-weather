// lib/widgets/weather_icon.dart
// Maps OpenWeatherMap icon codes to built-in Material icons
// (no network images, no emojis).
import 'package:flutter/material.dart';

IconData weatherIconFor(String code) {
  final night = code.endsWith('n');
  final group = code.length >= 2 ? code.substring(0, 2) : '02';
  switch (group) {
    case '01':
      return night ? Icons.nightlight_round : Icons.wb_sunny;
    case '02':
      return night ? Icons.nights_stay : Icons.wb_cloudy;
    case '03':
    case '04':
      return Icons.cloud;
    case '09':
    case '10':
      return Icons.grain;
    case '11':
      return Icons.thunderstorm;
    case '13':
      return Icons.ac_unit;
    case '50':
      return Icons.foggy;
    default:
      return Icons.wb_cloudy;
  }
}

Color weatherIconColor(String code) {
  if (code.startsWith('01') && code.endsWith('d')) {
    return const Color(0xFFFFD54F);
  }
  return Colors.white;
}
