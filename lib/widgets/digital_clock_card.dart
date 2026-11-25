// lib/widgets/digital_clock_card.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';

/// An isolated digital clock widget that updates every second without
/// causing the parent screen or surrounding cards to rebuild.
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
  String _currentTime = '';
  String _currentDate = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentTime = DateFormat('HH:mm:ss').format(now);
    _currentDate = DateFormat('EEEE, d MMMM yyyy').format(now);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    final newTime = DateFormat('HH:mm:ss').format(now);
    final newDate = DateFormat('EEEE, d MMMM yyyy').format(now);

    if (mounted && (_currentTime != newTime || _currentDate != newDate)) {
      setState(() {
        _currentTime = newTime;
        _currentDate = newDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _currentTime,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 32,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _currentDate,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          if (widget.locationAccuracy != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.pillBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.cardBorderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.locationAccuracy! <= 20
                          ? AppTheme.accentGreen
                          : widget.locationAccuracy! <= 100
                              ? AppTheme.accentGold
                              : Colors.redAccent,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'GPS ±${widget.locationAccuracy!.round()}m',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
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
