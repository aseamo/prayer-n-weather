// lib/widgets/digital_clock_card.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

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
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A237E), Color(0xFF283593)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A237E).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            _currentTime,
            style: GoogleFonts.orbitron(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _currentDate,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          if (widget.cityName != null) ...[
            const SizedBox(height: 8),
            Text(
              '📍 ${widget.cityName}${widget.countryName != null ? ', ${widget.countryName}' : ''}',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF90CAF9),
              ),
            ),
          ],
          if (widget.locationAccuracy != null) ...[
            const SizedBox(height: 4),
            Text(
              widget.locationAccuracy! <= 20
                  ? '🎯 High accuracy (±${widget.locationAccuracy!.round()}m)'
                  : widget.locationAccuracy! <= 100
                      ? '📡 Moderate accuracy (±${widget.locationAccuracy!.round()}m)'
                      : '⚠️ Low accuracy (±${widget.locationAccuracy!.round()}m) — try outdoors',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: widget.locationAccuracy! <= 20
                    ? const Color(0xFF81C784)
                    : widget.locationAccuracy! <= 100
                        ? const Color(0xFFFFD54F)
                        : const Color(0xFFEF9A9A),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
