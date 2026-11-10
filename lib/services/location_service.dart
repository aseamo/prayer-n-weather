// lib/services/location_service.dart
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationDetails {
  final String cityName;
  final String countryName;
  final String countryCode;
  final double latitude;
  final double longitude;

  LocationDetails({
    required this.cityName,
    required this.countryName,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
  });
}

class LocationService {
  static Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled. Please enable GPS.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission permanently denied. Please enable in settings.',
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } catch (_) {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return lastKnown;
      }
      rethrow;
    }
  }

  static Future<LocationDetails> getLocationDetails(double lat, double lon) async {
    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final city = place.locality ?? place.subAdministrativeArea ?? 'Unknown City';
        final country = place.country ?? '';
        final iso = place.isoCountryCode ?? '';
        return LocationDetails(
          cityName: '$city, $country',
          countryName: country,
          countryCode: iso,
          latitude: lat,
          longitude: lon,
        );
      }
    } catch (_) {}

    return LocationDetails(
      cityName: 'Current Location',
      countryName: '',
      countryCode: '',
      latitude: lat,
      longitude: lon,
    );
  }

  static Future<String> getCityName(double lat, double lon) async {
    final details = await getLocationDetails(lat, lon);
    return details.cityName;
  }
}
