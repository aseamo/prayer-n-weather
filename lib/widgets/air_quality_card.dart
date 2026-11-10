// lib/widgets/air_quality_card.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/air_quality_model.dart';

class AirQualityCard extends StatelessWidget {
  final AirQualityModel airQuality;
  const AirQualityCard({super.key, required this.airQuality});

  Color get _aqiColor {
    switch (airQuality.aqi) {
      case 1: return const Color(0xFF4CAF50);
      case 2: return const Color(0xFF8BC34A);
      case 3: return const Color(0xFFFFC107);
      case 4: return const Color(0xFFFF5722);
      case 5: return const Color(0xFFF44336);
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2744),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.air, color: Colors.white70),
              const SizedBox(width: 8),
              Text(
                'Air Quality',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _aqiColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _aqiColor),
                ),
                child: Text(
                  '${airQuality.aqiEmoji} ${airQuality.aqiLabel}',
                  style: GoogleFonts.poppins(
                    color: _aqiColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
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
        color: const Color(0xFF0F1A2E),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            name,
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
