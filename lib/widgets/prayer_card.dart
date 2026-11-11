// lib/widgets/prayer_card.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prayer_model.dart';
import '../services/notification_service.dart';
import '../services/prayer_service.dart';

class PrayerCard extends StatefulWidget {
  final PrayerTimesModel prayerTimes;
  final VoidCallback onRefresh;

  const PrayerCard({
    super.key,
    required this.prayerTimes,
    required this.onRefresh,
  });

  @override
  State<PrayerCard> createState() => _PrayerCardState();
}

class _PrayerCardState extends State<PrayerCard> {
  final NotificationService _notificationService = NotificationService();
  bool _isPlaying = false;
  Map<String, bool> _prayerAlerts = {
    'Fajr': true,
    'Dhuhr': true,
    'Asr': true,
    'Maghrib': true,
    'Isha': true,
  };

  @override
  void initState() {
    super.initState();
    _loadAlertPreferences();
  }

  Future<void> _loadAlertPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _prayerAlerts = {
          'Fajr': prefs.getBool('notify_Fajr') ?? true,
          'Dhuhr': prefs.getBool('notify_Dhuhr') ?? true,
          'Asr': prefs.getBool('notify_Asr') ?? true,
          'Maghrib': prefs.getBool('notify_Maghrib') ?? true,
          'Isha': prefs.getBool('notify_Isha') ?? true,
        };
      });
    }
  }

  Future<void> _toggleAlert(String prayerName) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = !(_prayerAlerts[prayerName] ?? true);
    await prefs.setBool('notify_$prayerName', updated);
    setState(() {
      _prayerAlerts[prayerName] = updated;
    });

    // Re-schedule notifications with updated prefs
    await _notificationService.schedulePrayerNotifications(widget.prayerTimes);
  }

  void _showMethodSelector() async {
    final currentMethodId = await PrayerService.getSavedMethod();
    final currentSchoolId = await PrayerService.getSavedSchool();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF132038),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Calculation Method',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white60),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                'Choose your local Islamic council or authority for exact timings:',
                style: GoogleFonts.poppins(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: PrayerTimesModel.availableMethods.length,
                  itemBuilder: (ctx, i) {
                    final m = PrayerTimesModel.availableMethods[i];
                    final isSelected = currentMethodId == m.id;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        m.name,
                        style: GoogleFonts.poppins(
                          color: isSelected
                              ? const Color(0xFFFFD54F)
                              : Colors.white,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        m.region,
                        style: GoogleFonts.poppins(
                          color: Colors.white38,
                          fontSize: 11,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle,
                              color: Color(0xFFFFD54F))
                          : null,
                      onTap: () async {
                        await PrayerService.saveMethod(m.id);
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          widget.onRefresh();
                        }
                      },
                    );
                  },
                ),
              ),
              const Divider(color: Colors.white12),
              const SizedBox(height: 8),
              Text(
                'Asr Juristic Method',
                style: GoogleFonts.poppins(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: currentSchoolId == 0
                            ? const Color(0xFF1565C0).withValues(alpha: 0.4)
                            : Colors.transparent,
                        side: BorderSide(
                          color: currentSchoolId == 0
                              ? const Color(0xFF64B5F6)
                              : Colors.white24,
                        ),
                      ),
                      onPressed: () async {
                        await PrayerService.saveSchool(0);
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          widget.onRefresh();
                        }
                      },
                      child: Text(
                        'Shafi\'i / Standard',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: currentSchoolId == 1
                            ? const Color(0xFF1565C0).withValues(alpha: 0.4)
                            : Colors.transparent,
                        side: BorderSide(
                          color: currentSchoolId == 1
                              ? const Color(0xFF64B5F6)
                              : Colors.white24,
                        ),
                      ),
                      onPressed: () async {
                        await PrayerService.saveSchool(1);
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          widget.onRefresh();
                        }
                      },
                      child: Text(
                        'Hanafi',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nextPrayer = widget.prayerTimes.nextPrayer;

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
          // Header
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
              Text(
                widget.prayerTimes.hijriDate,
                style: GoogleFonts.poppins(
                  color: const Color(0xFFFFD54F),
                  fontSize: 11,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Method tuning badge
          GestureDetector(
            onTap: _showMethodSelector,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1A2E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tune, color: Color(0xFF64B5F6), size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Method: ${widget.prayerTimes.methodName}',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    'Change',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF64B5F6),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Prayer rows
          ...widget.prayerTimes.allPrayers.map((prayer) {
            final name = prayer['name']!;
            final key = prayer['key'] ?? name;
            final isNext = name == nextPrayer;
            final isNonSalah = name == 'Syuruk' || name == 'Imsak' || name == 'Sunrise';
            final alertActive = _prayerAlerts[key] ?? true;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
                  Text(prayer['icon']!, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Text(
                    name,
                    style: GoogleFonts.poppins(
                      color: isNext ? Colors.white : Colors.white70,
                      fontWeight: isNext ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 14,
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
                  if (!isNonSalah) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        alertActive
                            ? Icons.notifications_active
                            : Icons.notifications_off_outlined,
                        size: 18,
                        color: alertActive
                            ? const Color(0xFFFFD54F)
                            : Colors.white24,
                      ),
                      onPressed: () => _toggleAlert(key),
                    ),
                  ],
                ],
              ),
            );
          }),

          const SizedBox(height: 12),

          // Adzan Sound test bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F1A2E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                const Icon(Icons.volume_up, color: Color(0xFFFFD54F), size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Adzan by Mishary Al-Afasy',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _isPlaying ? 'Playing Adzan...' : 'Tap to test sound & alert',
                        style: GoogleFonts.poppins(
                          color: Colors.white38,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    setState(() => _isPlaying = !_isPlaying);
                    await _notificationService.playAdzanPreview();
                    setState(() {
                      _isPlaying = _notificationService.isPlayingAdzan;
                    });
                  },
                  icon: Icon(
                    _isPlaying ? Icons.stop : Icons.play_arrow,
                    size: 16,
                    color: const Color(0xFFFFD54F),
                  ),
                  label: Text(
                    _isPlaying ? 'Stop' : 'Play',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFFFD54F),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Send Test Notification',
                  icon: const Icon(Icons.notifications_active,
                      color: Color(0xFF64B5F6), size: 18),
                  onPressed: () async {
                    await _notificationService.requestPermissions();
                    await _notificationService.showTestNotification(
                      title: 'Prayer Alert: ${widget.prayerTimes.nextPrayer ?? 'Prayer'}',
                      body: 'Allahu Akbar — It is time for prayer. Adzan alert working properly!',
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Test Adzan notification sent! Check your notification bar.'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
