// lib/services/qibla_service.dart
import 'dart:math' as math;

class QiblaService {
  // Coordinates of the Holy Kaaba in Makkah, Saudi Arabia
  static const double kaabaLat = 21.422487;
  static const double kaabaLon = 39.826206;

  /// Calculates the Qibla bearing in degrees (0 - 360) from true North.
  static double calculateQiblaBearing(double userLat, double userLon) {
    final double phi1 = userLat * (math.pi / 180.0);
    final double lambda1 = userLon * (math.pi / 180.0);
    final double phi2 = kaabaLat * (math.pi / 180.0);
    final double lambda2 = kaabaLon * (math.pi / 180.0);

    final double deltaLambda = lambda2 - lambda1;

    final double y = math.sin(deltaLambda) * math.cos(phi2);
    final double x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(deltaLambda);

    final double theta = math.atan2(y, x);
    final double bearingDegrees = (theta * (180.0 / math.pi) + 360.0) % 360.0;

    return bearingDegrees;
  }

  /// Calculates the distance in kilometers from user location to Kaaba
  static double calculateDistanceToKaaba(double userLat, double userLon) {
    const double earthRadiusKm = 6371.0;

    final double dLat = (kaabaLat - userLat) * (math.pi / 180.0);
    final double dLon = (kaabaLon - userLon) * (math.pi / 180.0);

    final double lat1Rad = userLat * (math.pi / 180.0);
    final double lat2Rad = kaabaLat * (math.pi / 180.0);

    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static String getCardinalDirection(double degrees) {
    const directions = [
      'N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE',
      'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW', 'N'
    ];
    final index = ((degrees % 360) / 22.5).round();
    return directions[index];
  }
}
