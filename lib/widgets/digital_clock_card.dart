// lib/widgets/digital_clock_card.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';

/// Box-less centred live clock:
///   [ HH:mm:ss ]  [ • ±18m ]
///        Wednesday
///     25 November 2026
/// Updates once per second in isolation so the parent doesn't rebuild.
class DigitalClockCard extends StatefulWidget {
  final String? cityName;
  final String? countryName;
  final double? locationAccuracy;

  const DigitalClockCard({
    super.key,
    this.cityName,
    this.countryName,
    this.locationAccuracy,
  });

  @override
  State<DigitalClockCard> createState() => _DigitalClockCardState();
}

class _DigitalClockCardState extends State<DigitalClockCard> {
  static final DateFormat _timeFmt = DateFormat('HH:mm:ss');
  static final DateFormat _dayFmt = DateFormat('EEEE');
  static final DateFormat _dateFmt = DateFormat('d MMMM yyyy');

  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color _accuracyColor(double acc) {
    if (acc <= 20) return AppTheme.accentGreen;
    if (acc <= 100) return AppTheme.accentGold;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final acc = widget.locationAccuracy;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                _timeFmt.format(_now),
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 56,
                  fontWeight: FontWeight.w200,
                  height: 1.0,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              if (acc != null) ...[
                const SizedBox(width: 10),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _accuracyColor(acc),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '±${acc.round()}m',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _dayFmt.format(_now),
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _dateFmt.format(_now),
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
