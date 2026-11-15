// lib/screens/world_clock_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'dart:async';

import '../config/app_theme.dart';
import '../models/pinned_location_model.dart';
import '../services/pinned_location_service.dart';

class WorldClockScreen extends StatefulWidget {
  const WorldClockScreen({super.key});

  @override
  State<WorldClockScreen> createState() => _WorldClockScreenState();
}

class _WorldClockScreenState extends State<WorldClockScreen> {
  List<PinnedLocation> _pins = [];
  Timer? _timer;
  static final Map<String, tz.Location> _tzCache = {};

  // Common timezones to pick from
  final List<Map<String, String>> _commonTimezones = [
    {'name': 'New York', 'tz': 'America/New_York'},
    {'name': 'London', 'tz': 'Europe/London'},
    {'name': 'Paris', 'tz': 'Europe/Paris'},
    {'name': 'Dubai', 'tz': 'Asia/Dubai'},
    {'name': 'Karachi', 'tz': 'Asia/Karachi'},
    {'name': 'Kuala Lumpur', 'tz': 'Asia/Kuala_Lumpur'},
    {'name': 'Singapore', 'tz': 'Asia/Singapore'},
    {'name': 'Jakarta', 'tz': 'Asia/Jakarta'},
    {'name': 'Tokyo', 'tz': 'Asia/Tokyo'},
    {'name': 'Sydney', 'tz': 'Australia/Sydney'},
    {'name': 'Los Angeles', 'tz': 'America/Los_Angeles'},
    {'name': 'Chicago', 'tz': 'America/Chicago'},
    {'name': 'São Paulo', 'tz': 'America/Sao_Paulo'},
    {'name': 'Cairo', 'tz': 'Africa/Cairo'},
    {'name': 'Istanbul', 'tz': 'Europe/Istanbul'},
    {'name': 'Moscow', 'tz': 'Europe/Moscow'},
    {'name': 'Beijing', 'tz': 'Asia/Shanghai'},
    {'name': 'Mumbai', 'tz': 'Asia/Kolkata'},
    {'name': 'Riyadh', 'tz': 'Asia/Riyadh'},
    {'name': 'Mecca', 'tz': 'Asia/Riyadh'},
    {'name': 'Medina', 'tz': 'Asia/Riyadh'},
  ];

  @override
  void initState() {
    super.initState();
    _loadPins();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadPins() async {
    final pins = await PinnedLocationService.getAll();
    setState(() => _pins = pins);
  }

  tz.Location? _resolveLocation(String tzName) {
    if (_tzCache.containsKey(tzName)) return _tzCache[tzName];
    try {
      final loc = tz.getLocation(tzName);
      _tzCache[tzName] = loc;
      return loc;
    } catch (_) {
      return null;
    }
  }

  String _getTimeForTimezone(String tzName) {
    try {
      final location = _resolveLocation(tzName);
      if (location == null) return '--:--:--';
      final tzNow = tz.TZDateTime.now(location);
      return DateFormat('HH:mm:ss').format(tzNow);
    } catch (_) {
      return '--:--:--';
    }
  }

  String _getDateForTimezone(String tzName) {
    try {
      final location = _resolveLocation(tzName);
      if (location == null) return '';
      final tzNow = tz.TZDateTime.now(location);
      return DateFormat('EEE, d MMM').format(tzNow);
    } catch (_) {
      return '';
    }
  }

  void _showAddDialog() {
    String? selectedTz;
    String? selectedName;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgSecondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppTheme.cardBorder),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pin a Location',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                dropdownColor: AppTheme.bgSecondary,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Select City',
                  labelStyle: const TextStyle(color: AppTheme.textSecondary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.cardBorder),
                  ),
                ),
                items: _commonTimezones
                    .map((e) => DropdownMenuItem(
                          value: e['tz'],
                          child: Text(
                            e['name']!,
                            style: const TextStyle(color: AppTheme.textPrimary),
                          ),
                        ))
                    .toList(),
                onChanged: (val) {
                  setModalState(() {
                    selectedTz = val;
                    selectedName = _commonTimezones
                        .firstWhere((e) => e['tz'] == val)['name'];
                  });
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: selectedTz == null
                      ? null
                      : () async {
                          await PinnedLocationService.add(PinnedLocation(
                            id: DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                            name: selectedName!,
                            timezone: selectedTz!,
                            lat: 0,
                            lon: 0,
                          ));
                          await _loadPins();
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Pin Location',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppTheme.bgPrimary,
        elevation: 0,
        title: const Text(
          'World Clock',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.textPrimary),
            onPressed: _showAddDialog,
          ),
        ],
      ),
      body: _pins.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.public, size: 56, color: AppTheme.cardBorderLight),
                  SizedBox(height: 16),
                  Text(
                    'No pinned locations yet.\nTap + to add a city.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _pins.length,
              itemBuilder: (ctx, i) {
                final pin = _pins[i];
                final time = _getTimeForTimezone(pin.timezone);
                final date = _getDateForTimezone(pin.timezone);
                return Dismissible(
                  key: Key(pin.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red.shade900,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) async {
                    await PinnedLocationService.remove(pin.id);
                    setState(() => _pins.removeAt(i));
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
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
                              pin.name,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              date,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          time,
                          style: GoogleFonts.inter(
                            color: AppTheme.accentBlue,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
