// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../services/prayer_service.dart';
import '../services/advice_service.dart';
import '../services/notification_service.dart';
import '../models/weather_model.dart';
import '../models/air_quality_model.dart';
import '../models/prayer_model.dart';
import '../widgets/weather_card.dart';
import '../widgets/prayer_card.dart';
import '../widgets/air_quality_card.dart';
import '../widgets/advice_card.dart';
import '../widgets/digital_clock_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  WeatherModel? _weather;
  AirQualityModel? _airQuality;
  PrayerTimesModel? _prayerTimes;
  bool _loading = true;
  String? _error;
  double? _locationAccuracy; // metres

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final Position position = await LocationService.getCurrentPosition();
      final lat = position.latitude;
      final lon = position.longitude;

      setState(() => _locationAccuracy = position.accuracy);

      final locationDetails =
          await LocationService.getLocationDetails(lat, lon);

      final results = await Future.wait([
        WeatherService.getWeather(lat, lon, forceRefresh: forceRefresh),
        WeatherService.getAirQuality(lat, lon, forceRefresh: forceRefresh),
        PrayerService.getPrayerTimes(
          lat,
          lon,
          countryCode: locationDetails.countryCode,
          forceRefresh: forceRefresh,
        ),
      ]);

      final prayerTimes = results[2] as PrayerTimesModel;

      if (!mounted) return;
      setState(() {
        _weather = results[0] as WeatherModel;
        _airQuality = results[1] as AirQualityModel;
        _prayerTimes = prayerTimes;
        _loading = false;
      });

      // Schedule daily Adzan alerts in the background
      unawaited(NotificationService().schedulePrayerNotifications(prayerTimes));
    } catch (e) {
      if (!mounted) return;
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
          onRefresh: () => _loadData(forceRefresh: true),
          color: const Color(0xFF64B5F6),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              _buildAppBar(),
              if (_loading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF64B5F6)),
                  ),
                )
              else if (_error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildError(),
                )
              else
                SliverList(
                  delegate: SliverChildListDelegate([
                    DigitalClockCard(
                      cityName: _weather?.city,
                      countryName: _weather?.country,
                      locationAccuracy: _locationAccuracy,
                    ),
                    if (_weather != null) WeatherCard(weather: _weather!),
                    if (_airQuality != null)
                      AirQualityCard(airQuality: _airQuality!),
                    if (_prayerTimes != null)
                      PrayerCard(
                        prayerTimes: _prayerTimes!,
                        onRefresh: _loadData,
                      ),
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
          onPressed: () => _loadData(forceRefresh: true),
        ),
      ],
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
