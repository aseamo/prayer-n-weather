// lib/services/advice_service.dart
import '../models/weather_model.dart';
import '../models/air_quality_model.dart';

class AdviceService {
  static List<Map<String, String>> getAdvices(
    WeatherModel weather,
    AirQualityModel airQuality,
  ) {
    final List<Map<String, String>> advices = [];

    // --- Air Quality Advice ---
    switch (airQuality.aqi) {
      case 1:
        advices.add({
          'icon': 'air',
          'title': 'Great Air Quality',
          'body': 'Air is clean and fresh. Perfect for outdoor activities!',
          'color': '0xFF4CAF50',
        });
        break;
      case 2:
        advices.add({
          'icon': 'air',
          'title': 'Fair Air Quality',
          'body': 'Air quality is acceptable. Sensitive groups should limit prolonged outdoor exertion.',
          'color': '0xFF8BC34A',
        });
        break;
      case 3:
        advices.add({
          'icon': 'air',
          'title': 'Moderate Air Quality',
          'body': 'Consider wearing a mask outdoors. Limit strenuous activities.',
          'color': '0xFFFFC107',
        });
        break;
      case 4:
        advices.add({
          'icon': 'air',
          'title': 'Poor Air Quality',
          'body': 'Wear N95 mask outdoors. Keep windows closed. Avoid outdoor exercise.',
          'color': '0xFFFF5722',
        });
        break;
      case 5:
        advices.add({
          'icon': 'alert',
          'title': 'Very Poor Air Quality',
          'body': 'Stay indoors! Use air purifiers. Avoid all outdoor activities.',
          'color': '0xFFF44336',
        });
        break;
    }

    // --- Temperature Advice ---
    final temp = weather.temperature;
    if (temp >= 35) {
      advices.add({
        'icon': 'heat',
        'title': 'Extreme Heat',
        'body': 'Stay hydrated! Drink at least 3L of water. Avoid sun exposure between 11am–3pm.',
        'color': '0xFFFF5722',
      });
    } else if (temp >= 30) {
      advices.add({
        'icon': 'sun',
        'title': 'Hot Weather',
        'body': 'Apply sunscreen SPF 50+. Stay hydrated and wear light clothing.',
        'color': '0xFFFFA726',
      });
    } else if (temp <= 10) {
      advices.add({
        'icon': 'cold',
        'title': 'Cold Weather',
        'body': 'Bundle up in warm layers. Watch out for icy surfaces.',
        'color': '0xFF42A5F5',
      });
    } else if (temp <= 18) {
      advices.add({
        'icon': 'jacket',
        'title': 'Cool Weather',
        'body': 'A light jacket is recommended, especially in the evening.',
        'color': '0xFF29B6F6',
      });
    }

    // --- Humidity Advice ---
    if (weather.humidity > 80) {
      advices.add({
        'icon': 'humidity',
        'title': 'High Humidity',
        'body': 'High moisture in the air. Stay cool and watch for heat exhaustion signs.',
        'color': '0xFF26C6DA',
      });
    }

    // --- Wind Advice ---
    if (weather.windSpeed > 10) {
      advices.add({
        'icon': 'wind',
        'title': 'Strong Winds',
        'body': 'Secure loose outdoor objects. Hold onto belongings in open areas.',
        'color': '0xFF78909C',
      });
    }

    // --- Weather Condition Advice ---
    final desc = weather.description.toLowerCase();
    if (desc.contains('rain') || desc.contains('drizzle')) {
      advices.add({
        'icon': 'rain',
        'title': 'Rain Expected',
        'body': 'Bring an umbrella! Roads may be slippery — drive carefully.',
        'color': '0xFF5C6BC0',
      });
    } else if (desc.contains('thunder') || desc.contains('storm')) {
      advices.add({
        'icon': 'storm',
        'title': 'Thunderstorm Alert',
        'body': 'Stay indoors. Unplug electronics. Avoid open fields and tall trees.',
        'color': '0xFF7E57C2',
      });
    } else if (desc.contains('snow')) {
      advices.add({
        'icon': 'snow',
        'title': 'Snowy Conditions',
        'body': 'Wear non-slip footwear. Drive slowly and increase following distance.',
        'color': '0xFF90CAF9',
      });
    } else if (desc.contains('fog') || desc.contains('mist')) {
      advices.add({
        'icon': 'fog',
        'title': 'Low Visibility',
        'body': 'Drive with fog lights. Reduce speed and maintain safe distance.',
        'color': '0xFFB0BEC5',
      });
    }

    // --- PM2.5 specific ---
    if (airQuality.pm2_5 > 35) {
      advices.add({
        'icon': 'lungs',
        'title': 'High PM2.5 Particles',
        'body': 'Fine particles are elevated. Vulnerable groups should stay indoors. Consider an air purifier.',
        'color': '0xFFEF5350',
      });
    }

    return advices;
  }
}
