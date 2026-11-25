// lib/widgets/air_quality_card.dart
import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/air_quality_model.dart';
import 'weather_background.dart';

class AirQualityCard extends StatelessWidget {
  final AirQualityModel airQuality;
  const AirQualityCard({super.key, required this.airQuality});

  Color get _aqiColor {
    switch (airQuality.aqi) {
      case 1:
        return AppTheme.accentGreen;
      case 2:
        return const Color(0xFFC6FF00);
      case 3:
        return AppTheme.accentGold;
      case 4:
        return AppTheme.accentOrange;
      case 5:
        return const Color(0xFFFF5252);
      default:
        return Colors.white54;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.air, color: AppTheme.textSecondary, size: 14),
              const SizedBox(width: 6),
              const Text(
                'Air quality',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: _aqiColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                airQuality.aqiLabel,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${airQuality.aqi}',
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 40,
              fontWeight: FontWeight.w200,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _pollutant('PM2.5', airQuality.pm2_5.toStringAsFixed(1)),
              _pollutant('PM10', airQuality.pm10.toStringAsFixed(1)),
              _pollutant('O₃', airQuality.o3.toStringAsFixed(1)),
              _pollutant('NO₂', airQuality.no2.toStringAsFixed(1)),
              _pollutant('SO₂', airQuality.so2.toStringAsFixed(1)),
              _pollutant('CO', airQuality.co.toStringAsFixed(0)),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Values in µg/m³',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _pollutant(String name, String value) {
    return Container(
      width: 92,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.pillBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
