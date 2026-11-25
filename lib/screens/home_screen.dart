// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

import '../config/app_theme.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../services/prayer_service.dart';
import '../services/advice_service.dart';
import '../services/notification_service.dart';
import '../models/weather_model.dart';
import '../models/air_quality_model.dart';
import '../models/prayer_model.dart';
import '../widgets/weather_card.dart';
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
        _loading = false;
      });
      // Drive the shared sky gradient for every tab
      AppTheme.condition.value = (results[0] as WeatherModel).iconCode;

      // Prompt for notifications on launch and schedule daily Adzan alerts
      await NotificationService().requestPermissions();
      unawaited(NotificationService().schedulePrayerNotifications(prayerTimes));
    } catch (e) {
      if (!mounted) return;
      String userMessage =
          'Unable to load data. Please check your internet connection and GPS.';
      final errStr = e.toString().toLowerCase();
      if (errStr.contains('permission') || errStr.contains('denied')) {
        userMessage =
            'Location permission is required to detect local prayer times and weather.';
      } else if (errStr.contains('timeout')) {
        userMessage = 'Network connection timed out. Please tap Try Again.';
      } else if (errStr.contains('socket') || errStr.contains('network')) {
        userMessage =
            'No internet connection detected. Please verify your connection.';
      }
      setState(() {
        _error = userMessage;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _loadData(forceRefresh: true),
          color: AppTheme.accentBlue,
          backgroundColor: AppTheme.bgSecondary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              _buildAppBar(),
              if (_loading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: AppTheme.accentBlue),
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
                    // Live Location Clock placed prominently above weather
                    DigitalClockCard(
                      cityName: _weather?.city,
                      countryName: _weather?.country,
                      locationAccuracy: _locationAccuracy,
                    ),
                    if (_weather != null)
                      WeatherCard(weather: _weather!, airQuality: _airQuality),
                    if (_airQuality != null)
                      AirQualityCard(airQuality: _airQuality!),
                    if (_weather != null && _airQuality != null)
                      AdviceSection(
                        advices:
                            AdviceService.getAdvices(_weather!, _airQuality!),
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
      backgroundColor: AppTheme.bgPrimary,
      floating: false,
      elevation: 0,
      title: const Text(
        'Weather & Air Quality',
        style: TextStyle(
          color: AppTheme.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 18,
          letterSpacing: -0.2,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: AppTheme.textSecondary),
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
            const Icon(Icons.location_off, size: 56, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadData,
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
    );
  }
}
