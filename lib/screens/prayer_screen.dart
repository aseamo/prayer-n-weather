// lib/screens/prayer_screen.dart
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

import '../config/app_theme.dart';
import '../models/prayer_model.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_service.dart';
import '../widgets/digital_clock_card.dart';
import '../widgets/prayer_card.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen>
    with AutomaticKeepAliveClientMixin {
  PrayerTimesModel? _prayerTimes;
  String _cityName = 'Detecting location...';
  double? _locationAccuracy; // metres
  bool _loading = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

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
      final Position position =
          await LocationService.getCurrentPosition(forceRefresh: forceRefresh);
      final lat = position.latitude;
      final lon = position.longitude;

      final locationDetails = await LocationService.getLocationDetails(
        lat,
        lon,
        forceRefresh: forceRefresh,
      );

      final prayerTimes = await PrayerService.getPrayerTimes(
        lat,
        lon,
        countryCode: locationDetails.countryCode,
        forceRefresh: forceRefresh,
      );

      if (!mounted) return;
      setState(() {
        _prayerTimes = prayerTimes;
        _cityName = locationDetails.cityName;
        _locationAccuracy = position.accuracy;
        _loading = false;
      });

      // Request notification permissions and schedule Adzan alarms
      await NotificationService().requestPermissions();
      unawaited(NotificationService().schedulePrayerNotifications(prayerTimes));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load prayer times. Please check your GPS and internet connection.';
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Prayer Times',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            if (!_loading && _cityName.isNotEmpty)
              Text(
                _cityName,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.textSecondary),
            onPressed: () => _loadData(forceRefresh: true),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _loadData(forceRefresh: true),
          color: AppTheme.accentGold,
          backgroundColor: AppTheme.bgSecondary,
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppTheme.accentGold),
                )
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline,
                                size: 56, color: Colors.amberAccent),
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 14),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () => _loadData(forceRefresh: true),
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Try Again'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.accentGold,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          DigitalClockCard(locationAccuracy: _locationAccuracy),
                          if (_prayerTimes != null)
                            PrayerCard(
                              prayerTimes: _prayerTimes!,
                              onRefresh: () => _loadData(forceRefresh: true),
                            ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }
}
