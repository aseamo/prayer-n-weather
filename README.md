# 🕌 Prayer & Weather App

A Flutter mobile app that uses your phone's GPS to show **real-time weather**, **Islamic prayer times**, **air quality**, **world clock**, and **health & weather advice** — all in one place.

> Built with Flutter · OpenWeatherMap API · Aladhan API

---

## 📱 Features

| Feature | Description |
|---|---|
| 📍 **Auto Location** | Detects your current GPS location |
| 🌤️ **Weather** | Temperature, feels like, humidity, wind speed |
| 🕌 **Prayer Times** | Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha with Hijri date |
| 🔔 **Next Prayer** | Highlights the upcoming prayer automatically |
| 💨 **Air Quality** | AQI index + PM2.5, PM10, O₃, NO₂, SO₂, CO readings |
| 🌍 **World Clock** | Pin multiple cities and see their live local times |
| 💡 **Smart Advice** | Health & weather advice based on current conditions |
| 🌙 **Dark Theme** | Beautiful dark navy UI |

---

## 🚀 Getting Started

### Prerequisites

- [Flutter](https://flutter.dev/docs/get-started/install) SDK (3.0+)
- An Android or iOS device / emulator
- A free [OpenWeatherMap API key](https://openweathermap.org/api)

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/YOUR_USERNAME/prayer_weather_app.git
   cd prayer_weather_app
   ```

2. **Set up your API key**
   ```bash
   cp lib/config/secrets.dart.example lib/config/secrets.dart
   ```
   Then open `lib/config/secrets.dart` and replace `YOUR_OPENWEATHER_API_KEY_HERE` with your real key.

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 🔑 API Keys

This app uses the following free APIs:

| API | Purpose | Key Required |
|---|---|---|
| [OpenWeatherMap](https://openweathermap.org/api) | Weather + Air Quality | ✅ Free |
| [Aladhan](https://aladhan.com/prayer-times-api) | Prayer Times | ❌ No key needed |

> ⚠️ **Never commit your `secrets.dart` file.** It is already listed in `.gitignore`.

---

## 📂 Project Structure

```
lib/
├── config/
│   └── secrets.dart.example   ← Copy this → secrets.dart
├── models/                    ← Data models
├── services/                  ← API & device services
├── screens/                   ← App screens
└── widgets/                   ← Reusable UI components
```

---

## 📸 Screenshots

_Coming soon_

---

## 🤝 Contributing

Pull requests are welcome! For major changes, please open an issue first.

---

## 📄 License

[MIT](LICENSE)
