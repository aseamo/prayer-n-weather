// lib/widgets/prayer_card.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_theme.dart';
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

  IconData _prayerIcon(String key) {
    switch (key) {
      case 'Imsak':
        return Icons.hourglass_bottom;
      case 'Fajr':
        return Icons.dark_mode_outlined;
      case 'Sunrise':
        return Icons.wb_twilight;
      case 'Dhuhr':
        return Icons.wb_sunny_outlined;
      case 'Asr':
        return Icons.wb_cloudy_outlined;
      case 'Maghrib':
        return Icons.nights_stay_outlined;
      case 'Isha':
        return Icons.bedtime_outlined;
      default:
        return Icons.access_time;
    }
  }

  void _showMethodSelector() async {
    final currentMethodId = await PrayerService.getSavedMethod();
    final currentSchoolId = await PrayerService.getSavedSchool();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.sheetBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppTheme.cardBorder),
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
                  const Text(
                    'Calculation Method',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Text(
                'Choose your local Islamic council or authority for exact timings:',
                style: TextStyle(
                  color: AppTheme.textSecondary,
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
                        style: TextStyle(
                          color: isSelected
                              ? AppTheme.accentGold
                              : AppTheme.textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        m.region,
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle,
                              color: AppTheme.accentGold)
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
              const Divider(color: AppTheme.cardBorder),
              const SizedBox(height: 8),
              const Text(
                'Asr Juristic Method',
                style: TextStyle(
                  color: AppTheme.textSecondary,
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
                            ? AppTheme.pillActive
                            : Colors.transparent,
                        side: BorderSide(
                          color: currentSchoolId == 0
                              ? AppTheme.accentBlue
                              : AppTheme.cardBorder,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        await PrayerService.saveSchool(0);
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          widget.onRefresh();
                        }
                      },
                      child: const Text(
                        'Shafi\'i / Standard',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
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
                            ? AppTheme.pillActive
                            : Colors.transparent,
                        side: BorderSide(
                          color: currentSchoolId == 1
                              ? AppTheme.accentBlue
                              : AppTheme.cardBorder,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        await PrayerService.saveSchool(1);
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          widget.onRefresh();
                        }
                      },
                      child: const Text(
                        'Hanafi',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.mosque, color: AppTheme.textPrimary, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Prayer Times',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                widget.prayerTimes.hijriDate,
                style: const TextStyle(
                  color: AppTheme.accentGold,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Method tuning badge
          GestureDetector(
            onTap: _showMethodSelector,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.pillBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.cardBorderLight),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tune, color: AppTheme.accentBlue, size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Method: ${widget.prayerTimes.methodName}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Text(
                    'Change',
                    style: TextStyle(
                      color: AppTheme.accentBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Prayer rows
          ...widget.prayerTimes.allPrayers.map((prayer) {
            final name = prayer['name']!;
            final key = prayer['key'] ?? name;
            final isNext = name == nextPrayer;
            final isNonSalah =
                name == 'Syuruk' || name == 'Imsak' || name == 'Sunrise';
            final alertActive = _prayerAlerts[key] ?? true;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: isNext ? AppTheme.cardBgSelected : AppTheme.pillBg,
                borderRadius: BorderRadius.circular(12),
                border: isNext
                    ? Border.all(color: const Color(0x66FFFFFF), width: 1.2)
                    : Border.all(color: AppTheme.cardBorder, width: 0.5),
              ),
              child: Row(
                children: [
                  Icon(
                    _prayerIcon(key),
                    size: 18,
                    color: isNext ? AppTheme.accentGold : AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    name,
                    style: TextStyle(
                      color: isNext ? AppTheme.textPrimary : AppTheme.textSecondary,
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
                        color: AppTheme.accentBlue.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: AppTheme.accentBlue.withValues(alpha: 0.6)),
                      ),
                      child: const Text(
                        'Next',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    prayer['time']!,
                    style: GoogleFonts.inter(
                      color: isNext ? AppTheme.accentGold : AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  if (!isNonSalah) ...[
                    const SizedBox(width: 10),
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
                            ? AppTheme.accentGold
                            : AppTheme.textMuted,
                      ),
                      onPressed: () => _toggleAlert(key),
                    ),
                  ],
                ],
              ),
            );
          }),

          const SizedBox(height: 10),

          // Adzan Sound test bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.pillBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.cardBorderLight),
            ),
            child: Row(
              children: [
                const Icon(Icons.volume_up, color: AppTheme.accentGold, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Adzan by Mishary Al-Afasy',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _isPlaying ? 'Playing Adzan...' : 'Tap to test sound & alert',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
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
                    color: AppTheme.accentGold,
                  ),
                  label: Text(
                    _isPlaying ? 'Stop' : 'Play',
                    style: const TextStyle(
                      color: AppTheme.accentGold,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Send Test Notification',
                  icon: const Icon(Icons.notifications_active,
                      color: AppTheme.accentBlue, size: 18),
                  onPressed: () async {
                    await _notificationService.requestPermissions();
                    await _notificationService.showTestNotification(
                      title:
                          'Prayer Alert: ${widget.prayerTimes.nextPrayer ?? 'Prayer'}',
                      body:
                          'Allahu Akbar — It is time for prayer. Adzan alert working properly!',
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Test Adzan notification sent! Check your notification bar.'),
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
