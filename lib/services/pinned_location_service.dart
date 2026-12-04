// lib/services/pinned_location_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pinned_location_model.dart';

class PinnedLocationService {
  static const String _key = 'pinned_locations';

  static Future<List<PinnedLocation>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final results = <PinnedLocation>[];
    for (final entry in raw) {
      try {
        final decoded = jsonDecode(entry);
        if (decoded is Map<String, dynamic>) {
          results.add(PinnedLocation.fromJson(decoded));
        }
      } catch (_) {
        // Skip corrupted local entries safely
      }
    }
    return results;
  }

  static Future<void> add(PinnedLocation location) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await getAll();
    all.add(location);
    await prefs.setStringList(
      _key,
      all.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  static Future<void> remove(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await getAll();
    all.removeWhere((e) => e.id == id);
    await prefs.setStringList(
      _key,
      all.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }
}
