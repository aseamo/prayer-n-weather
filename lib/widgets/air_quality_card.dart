// lib/widgets/air_quality_card.dart
import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/air_quality_model.dart';

class AirQualityCard extends StatelessWidget {
  final AirQualityModel airQuality;
  const AirQualityCard({super.key, required this.airQuality});

  Color get _aqiColor {
    switch (airQuality.aqi) {
      case 1:
        return const Color(0xFF4CAF50);
      case 2:
        return const Color(0xFF8BC34A);
      case 3:
        return const Color(0xFFFFC107);
      case 4:
        return const Color(0xFFFF9800);
      case 5:
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.air, color: AppTheme.textSecondary, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Air Quality',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _aqiColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _aqiColor.withValues(alpha: 0.5)),
                ),
                child: Text(
                  '${airQuality.aqiEmoji} ${airQuality.aqiLabel}',
                  style: TextStyle(
                    color: _aqiColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _pollutant('PM2.5', '${airQuality.pm2_5.toStringAsFixed(1)} µg/m³'),
              _pollutant('PM10', '${airQuality.pm10.toStringAsFixed(1)} µg/m³'),
              _pollutant('O₃', '${airQuality.o3.toStringAsFixed(1)} µg/m³'),
              _pollutant('NO₂', '${airQuality.no2.toStringAsFixed(1)} µg/m³'),
              _pollutant('SO₂', '${airQuality.so2.toStringAsFixed(1)} µg/m³'),
              _pollutant('CO', '${airQuality.co.toStringAsFixed(0)} µg/m³'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pollutant(String name, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.pillBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.cardBorderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
