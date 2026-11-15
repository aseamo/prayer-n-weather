# Prayer & Weather 🌤️🕌

A sleek, modern Flutter mobile app combining real-time GPS weather forecasting with accurate Islamic prayer times, Adzan audio notifications, Qibla compass, air quality metrics, and a world clock.

---

## ✨ Features

* **Weather Dashboard**: Real-time temperature, condition, sunrise/sunset, humidity, precipitation, and wind with instant °C / °F toggle.
* **Hourly Trend Chart**: Dynamic area chart visualizing 24-hour trends for temperature, precipitation probability, and wind speed.
* **7-Day Forecast**: Multi-day high/low temperature outlook.
* **Accurate Prayer Times**: GPS-based calculation supporting JAKIM (Malaysia official 18° standard + Imsak), MUIS (Singapore), Muslim World League, and more.
* **Adzan Audio & Alerts**: Scheduled prayer notifications with full Adzan recitation by Sheikh Mishary Al-Afasy.
* **Qibla Direction**: Real-time compass dial pointing toward the Holy Kaaba with distance calculation.
* **Air Quality Index (AQI)**: Breakdown of PM2.5, PM10, O₃, NO₂, SO₂, and CO levels.
* **World Clock**: Track multiple time zones with live digital clocks.
* **Minimalist Dark Theme**: Battery-friendly dark charcoal aesthetic.

---

## 🚀 Quick Start

### 1. Clone the repository
```bash
git clone https://github.com/aseamo/prayer-n-weather.git
cd prayer-n-weather
```

### 2. Configure API Key
Create a free API key at [OpenWeatherMap](https://openweathermap.org/api), then:
```bash
cp lib/config/secrets.dart.example lib/config/secrets.dart
```
Open `lib/config/secrets.dart` and paste your key:
```dart
class Secrets {
  static const String openWeatherApiKey = 'YOUR_API_KEY_HERE';
}
```

### 3. Run the App
```bash
flutter pub get
flutter run
```

---

## 🛠️ Tech Stack & APIs

* **Framework**: [Flutter](https://flutter.dev) (Dart)
* **Weather & Air Quality**: [OpenWeatherMap API](https://openweathermap.org/api) (Free tier)
* **Prayer Calculations**: [Aladhan API](https://aladhan.com/prayer-times-api) (Free, no key required)
* **Local Storage**: `shared_preferences`
* **Audio & Alerts**: `audioplayers` & `flutter_local_notifications`
* **Sensors**: `geolocator`, `geocoding`, and `flutter_compass`

---

## 🔒 Privacy & Security

* **No User Tracking**: GPS coordinates are processed locally in volatile memory and never stored or uploaded.
* **Strict Transport Security**: All external API calls enforce HTTPS with cleartext traffic disabled.
* **No Account Required**: Completely functional offline/locally without logins or analytics trackers.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE) © 2026 aseamo.
