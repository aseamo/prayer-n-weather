// lib/widgets/advice_card.dart
import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import 'weather_background.dart';

class AdviceSection extends StatelessWidget {
  final List<Map<String, String>> advices;
  const AdviceSection({super.key, required this.advices});

  static IconData _iconFor(String? key) {
    switch (key) {
      case 'air':
        return Icons.air;
      case 'alert':
        return Icons.warning_amber_rounded;
      case 'heat':
        return Icons.local_fire_department_outlined;
      case 'sun':
        return Icons.wb_sunny_outlined;
      case 'cold':
      case 'snow':
        return Icons.ac_unit;
      case 'jacket':
        return Icons.checkroom;
      case 'humidity':
        return Icons.water_drop_outlined;
      case 'wind':
        return Icons.wind_power;
      case 'rain':
        return Icons.umbrella_outlined;
      case 'storm':
        return Icons.thunderstorm_outlined;
      case 'fog':
        return Icons.foggy;
      case 'lungs':
        return Icons.masks_outlined;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (advices.isEmpty) return const SizedBox.shrink();

    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tips_and_updates_outlined,
                  color: AppTheme.textSecondary, size: 14),
              SizedBox(width: 6),
              Text(
                'Health & weather advice',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final advice in advices)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(int.parse(advice['color']!))
                          .withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_iconFor(advice['icon']),
                        color: Colors.white, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          advice['title']!,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          advice['body']!,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
