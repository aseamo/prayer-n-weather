// lib/screens/qibla_screen.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../config/app_theme.dart';
import '../services/location_service.dart';
import '../services/qibla_service.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen>
    with AutomaticKeepAliveClientMixin {
  String _cityName = 'Detecting location...';
  double _qiblaBearing = 0.0;
  double _distanceToKaaba = 0.0;
  double? _deviceHeading = 0.0;
  bool _loading = true;
  String? _error;
  StreamSubscription<CompassEvent>? _compassSubscription;

  @override
  bool get wantKeepAlive => true;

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

  Future<void> _initLocationAndCompass({bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final pos =
          await LocationService.getCurrentPosition(forceRefresh: forceRefresh);
      final details = await LocationService.getLocationDetails(
        pos.latitude,
        pos.longitude,
        forceRefresh: forceRefresh,
      );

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
      if (!mounted) return;
      final errStr = e.toString().toLowerCase();
      String userMessage =
          'Unable to determine Qibla direction. Please check GPS and try again.';
      if (errStr.contains('disabled')) {
        userMessage = 'Location services are disabled. Please enable GPS.';
      } else if (errStr.contains('permission') || errStr.contains('denied')) {
        userMessage =
            'Location permission is required to determine Qibla direction.';
      } else if (errStr.contains('timeout')) {
        userMessage = 'Location request timed out. Please tap Try Again.';
      }
      setState(() {
        _error = userMessage;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppTheme.bgPrimary,
        elevation: 0,
        title: const Text(
          'Qibla Direction',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.textSecondary),
            onPressed: () => _initLocationAndCompass(forceRefresh: true),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.accentBlue),
              )
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.explore_off,
                              size: 56, color: Colors.redAccent),
                          const SizedBox(height: 16),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () =>
                                _initLocationAndCompass(forceRefresh: true),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Try Again'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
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
              color: AppTheme.bgSecondary,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isAligned ? AppTheme.accentGold : AppTheme.cardBorder,
                width: isAligned ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _cityName,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_qiblaBearing.round()}° ${QiblaService.getCardinalDirection(_qiblaBearing)}',
                      style: const TextStyle(
                        color: AppTheme.accentGold,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'Qibla Bearing',
                      style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                Container(
                  height: 48,
                  width: 1,
                  color: AppTheme.cardBorder,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Distance',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_distanceToKaaba.round()} km',
                      style: const TextStyle(
                        color: AppTheme.accentBlue,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'To Holy Kaaba',
                      style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Alignment status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isAligned
                  ? AppTheme.accentGold.withValues(alpha: 0.15)
                  : AppTheme.pillBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isAligned ? AppTheme.accentGold : AppTheme.cardBorderLight,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isAligned ? Icons.check_circle : Icons.explore,
                  size: 18,
                  color: isAligned ? AppTheme.accentGold : AppTheme.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  isAligned
                      ? 'You are facing the Qibla!'
                      : 'Rotate until the Qibla marker points up',
                  style: TextStyle(
                    color: isAligned ? AppTheme.accentGold : AppTheme.textSecondary,
                    fontWeight: isAligned ? FontWeight.w700 : FontWeight.normal,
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
                            color: AppTheme.accentGold,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.accentGold.withValues(alpha: 0.5),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.mosque,
                              color: Colors.black87, size: 22),
                        ),
                        Container(
                          width: 3.5,
                          height: 76,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppTheme.accentGold, Colors.transparent],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 66), // offset
                      ],
                    ),
                  ),

                  // Center Pin
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.6),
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

          const Text(
            'Keep your phone horizontal on a flat surface away from magnets for best precision.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textMuted,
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
      ..color = AppTheme.bgSecondary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // Outer border
    final borderPaint = Paint()
      ..color = AppTheme.cardBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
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
            : (isCardinal ? AppTheme.textSecondary : AppTheme.cardBorderLight)
        ..strokeWidth = isCardinal ? 2.5 : 1.2;

      canvas.drawLine(p1, p2, tickPaint);
    }

    labels.forEach((text, deg) {
      final rad = (deg - 90) * (math.pi / 180.0);
      final textSpan = TextSpan(
        text: text,
        style: TextStyle(
          color: text == 'N' ? Colors.redAccent : AppTheme.textPrimary,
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
