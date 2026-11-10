// lib/widgets/prayer_card.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/prayer_model.dart';

class PrayerCard extends StatelessWidget {
  final PrayerTimesModel prayerTimes;
  const PrayerCard({super.key, required this.prayerTimes});

  @override
  Widget build(BuildContext context) {
    final nextPrayer = prayerTimes.nextPrayer;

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
              const Text('🕌', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                'Prayer Times',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    prayerTimes.hijriDate,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFFFD54F),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...prayerTimes.allPrayers.map((prayer) {
            final isNext = prayer['name'] == nextPrayer;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isNext
                    ? const Color(0xFF1565C0).withValues(alpha: 0.4)
                    : const Color(0xFF0F1A2E),
                borderRadius: BorderRadius.circular(12),
                border: isNext
                    ? Border.all(color: const Color(0xFF64B5F6))
                    : null,
              ),
              child: Row(
                children: [
                  Text(prayer['icon']!, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Text(
                    prayer['name']!,
                    style: GoogleFonts.poppins(
                      color: isNext ? Colors.white : Colors.white70,
                      fontWeight: isNext ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 15,
                    ),
                  ),
                  if (isNext)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1565C0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Next',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    prayer['time']!,
                    style: GoogleFonts.orbitron(
                      color: isNext
                          ? const Color(0xFF64B5F6)
                          : Colors.white54,
                      fontSize: 15,
                      fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
