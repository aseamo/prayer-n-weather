// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:async';

import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../services/prayer_service.dart';
import '../services/advice_service.dart';
import '../models/weather_model.dart';
import '../models/air_quality_model.dart';
import '../models/prayer_model.dart';
import '../widgets/weather_card.dart';
import '../widgets/prayer_card.dart';
import '../widgets/air_quality_card.dart';
import '../widgets/advice_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  WeatherModel? _weather;
  AirQualityModel? _airQuality;
  PrayerTimesModel? _prayerTimes;
  String _currentTime = '';
  String _currentDate = '';
  bool _loading = true;
  String? _error;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _startClock();
    _loadData();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _startClock() {
    _updateClock();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
  }

  void _updateClock() {
    final now = DateTime.now();
    setState(() {
      _currentTime = DateFormat('HH:mm:ss').format(now);
      _currentDate = DateFormat('EEEE, d MMMM yyyy').format(now);
    });
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final Position position = await LocationService.getCurrentPosition();
      final lat = position.latitude;
      final lon = position.longitude;

      final results = await Future.wait([
        WeatherService.getWeather(lat, lon),
        WeatherService.getAirQuality(lat, lon),
        PrayerService.getPrayerTimes(lat, lon),
      ]);

      setState(() {
        _weather = results[0] as WeatherModel;
        _airQuality = results[1] as AirQualityModel;
        _prayerTimes = results[2] as PrayerTimesModel;
        _loading = false;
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
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: const Color(0xFF64B5F6),
          child: CustomScrollView(
            slivers: [
              _buildAppBar(),
              if (_loading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF64B5F6)),
                  ),
                )
              else if (_error != null)
                SliverFillRemaining(child: _buildError())
              else
                SliverList(
                  delegate: SliverChildListDelegate([
                    _buildClockSection(),
                    if (_weather != null) WeatherCard(weather: _weather!),
                    if (_airQuality != null)
                      AirQualityCard(airQuality: _airQuality!),
                    if (_prayerTimes != null)
                      PrayerCard(prayerTimes: _prayerTimes!),
                    if (_weather != null && _airQuality != null)
                      AdviceSection(
                        advices: AdviceService.getAdvices(_weather!, _airQuality!),
                      ),
                    const SizedBox(height: 24),
                  ]),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: const Color(0xFF0F1A2E),
      floating: true,
      title: Text(
        'Prayer & Weather',
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white70),
          onPressed: _loadData,
        ),
      ],
    );
  }

  Widget _buildClockSection() {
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
          if (_weather != null) ...[
            const SizedBox(height: 8),
            Text(
              '📍 ${_weather!.city}, ${_weather!.country}',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF90CAF9),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadData,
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
    );
  }
}
