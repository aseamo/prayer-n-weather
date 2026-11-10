// lib/screens/qibla_screen.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/location_service.dart';
import '../services/qibla_service.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  String _cityName = 'Detecting location...';
  double _qiblaBearing = 0.0;
  double _distanceToKaaba = 0.0;
  double? _deviceHeading = 0.0;
  bool _loading = true;
  String? _error;
  StreamSubscription<CompassEvent>? _compassSubscription;

  @override
  void initState() {
    super.initState();
    _initLocationAndCompass();
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initLocationAndCompass() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final pos = await LocationService.getCurrentPosition();
      final details =
          await LocationService.getLocationDetails(pos.latitude, pos.longitude);

      final bearing =
          QiblaService.calculateQiblaBearing(pos.latitude, pos.longitude);
      final dist =
          QiblaService.calculateDistanceToKaaba(pos.latitude, pos.longitude);

      if (!mounted) return;
      setState(() {
        _cityName = details.cityName;
        _qiblaBearing = bearing;
        _distanceToKaaba = dist;
        _loading = false;
      });

      // Start listening to device compass with deadband filter to prevent jitter
      _compassSubscription?.cancel();
      _compassSubscription = FlutterCompass.events?.listen((event) {
        if (mounted && event.heading != null) {
          final newHeading = event.heading!;
          final current = _deviceHeading ?? 0.0;
          // Only update if difference >= 0.5 degrees (saves battery & CPU)
          if ((newHeading - current).abs() >= 0.5) {
            setState(() {
              _deviceHeading = newHeading;
            });
          }
        }
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1A2E),
        elevation: 0,
        title: Text(
          'Qibla Direction',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _initLocationAndCompass,
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF64B5F6)),
              )
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.explore_off,
                              size: 64, color: Colors.redAccent),
                          const SizedBox(height: 16),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _initLocationAndCompass,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1565C0),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : _buildCompassContent(),
      ),
    );
  }

  Widget _buildCompassContent() {
    final double heading = _deviceHeading ?? 0.0;
    // Relative angle between device heading and Qibla
    final double diff = (_qiblaBearing - heading + 360) % 360;
    final bool isAligned = diff <= 5 || diff >= 355;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Info Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A2744), Color(0xFF152238)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isAligned
                    ? const Color(0xFFFFD54F)
                    : const Color(0xFF1E3A5F),
                width: isAligned ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📍 $_cityName',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_qiblaBearing.round()}° ${QiblaService.getCardinalDirection(_qiblaBearing)}',
                      style: GoogleFonts.orbitron(
                        color: const Color(0xFFFFD54F),
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Qibla Bearing',
                      style: GoogleFonts.poppins(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                Container(
                  height: 50,
                  width: 1,
                  color: Colors.white12,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '🕋 Distance',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_distanceToKaaba.round()} km',
                      style: GoogleFonts.orbitron(
                        color: const Color(0xFF64B5F6),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'To Holy Kaaba',
                      style: GoogleFonts.poppins(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Alignment status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isAligned
                  ? const Color(0xFFFFD54F).withValues(alpha: 0.2)
                  : const Color(0xFF1A2744),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isAligned ? const Color(0xFFFFD54F) : Colors.white12,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isAligned ? '🕋' : '🧭',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 8),
                Text(
                  isAligned
                      ? 'You are facing the Qibla!'
                      : 'Rotate phone until needle aligns with 🕋',
                  style: GoogleFonts.poppins(
                    color: isAligned ? const Color(0xFFFFD54F) : Colors.white70,
                    fontWeight: isAligned ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Compass Dial with RepaintBoundary for GPU raster caching
          RepaintBoundary(
            child: SizedBox(
              width: 290,
              height: 290,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Rotating Dial (rotates with negative device heading)
                  Transform.rotate(
                    angle: (-(heading) * (math.pi / 180.0)),
                    child: CustomPaint(
                      size: const Size(280, 280),
                      painter: _CompassDialPainter(),
                    ),
                  ),

                  // Qibla Indicator Arrow (rotates to (Qibla - Heading))
                  Transform.rotate(
                    angle: ((_qiblaBearing - heading) * (math.pi / 180.0)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD54F),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFFD54F).withValues(alpha: 0.6),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Text('🕋', style: TextStyle(fontSize: 22)),
                        ),
                        Container(
                          width: 4,
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFD54F), Colors.transparent],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 70), // offset
                      ],
                    ),
                  ),

                  // Center Pin
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Keep your phone horizontal on a flat surface away from magnets for best precision.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white38,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompassDialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = const Color(0xFF132038)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // Outer border
    final borderPaint = Paint()
      ..color = const Color(0xFF1E3A5F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius - 2, borderPaint);

    // Cardinal directions
    const labels = {'N': 0, 'E': 90, 'S': 180, 'W': 270};

    for (int deg = 0; deg < 360; deg += 30) {
      final rad = (deg - 90) * (math.pi / 180.0);
      final isCardinal = deg % 90 == 0;
      final tickLength = isCardinal ? 14.0 : 8.0;

      final p1 = Offset(
        center.dx + (radius - 10) * math.cos(rad),
        center.dy + (radius - 10) * math.sin(rad),
      );
      final p2 = Offset(
        center.dx + (radius - 10 - tickLength) * math.cos(rad),
        center.dy + (radius - 10 - tickLength) * math.sin(rad),
      );

      final tickPaint = Paint()
        ..color = deg == 0
            ? Colors.redAccent
            : (isCardinal ? Colors.white70 : Colors.white24)
        ..strokeWidth = isCardinal ? 2.5 : 1.2;

      canvas.drawLine(p1, p2, tickPaint);
    }

    labels.forEach((text, deg) {
      final rad = (deg - 90) * (math.pi / 180.0);
      final textSpan = TextSpan(
        text: text,
        style: TextStyle(
          color: text == 'N' ? Colors.redAccent : Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      final pos = Offset(
        center.dx + (radius - 36) * math.cos(rad) - textPainter.width / 2,
        center.dy + (radius - 36) * math.sin(rad) - textPainter.height / 2,
      );
      textPainter.paint(canvas, pos);
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
