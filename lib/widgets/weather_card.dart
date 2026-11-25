// lib/widgets/weather_card.dart
// Xiaomi (HyperOS) Weather style: big thin temperature hero,
// hourly curve card, multi-day list with range bars, detail tiles.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../models/air_quality_model.dart';
import '../models/weather_model.dart';
import 'weather_background.dart';
import 'weather_chart_painter.dart';
import 'weather_icon.dart';

enum ChartMetric { temperature, precipitation, wind }

class WeatherCard extends StatefulWidget {
  final WeatherModel weather;
  final AirQualityModel? airQuality;

  const WeatherCard({super.key, required this.weather, this.airQuality});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  bool _isCelsius = true;
  ChartMetric _activeMetric = ChartMetric.temperature;

  double _convert(double c) => _isCelsius ? c : c * 9 / 5 + 32;
  String _t(double c) => '${_convert(c).round()}°';

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  String _formatTime(int epochSeconds) {
    if (epochSeconds <= 0) return '--:--';
    return DateFormat('HH:mm')
        .format(DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000));
  }

  Color _aqiColor(int aqi) {
    switch (aqi) {
      case 1:
        return AppTheme.accentGreen;
      case 2:
        return const Color(0xFFC6FF00);
      case 3:
        return AppTheme.accentGold;
      case 4:
        return AppTheme.accentOrange;
      default:
        return const Color(0xFFFF5252);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.weather;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHero(w),
          const SizedBox(height: 24),
          _buildHourly(w),
          const SizedBox(height: 12),
          _buildDaily(w),
          const SizedBox(height: 12),
          _buildDetails(w),
        ],
      ),
    );
  }

  // ---------- Hero ----------
  Widget _buildHero(WeatherModel w) {
    final location =
        w.country.isNotEmpty ? '${w.city}, ${w.country}' : w.city;
    final aq = widget.airQuality;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on,
                  color: AppTheme.textPrimary, size: 18),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  location,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              _buildUnitToggle(),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_convert(w.temperature).round()}',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 108,
                  fontWeight: FontWeight.w200,
                  height: 1.0,
                  letterSpacing: -4,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10, left: 4),
                child: Text(
                  _isCelsius ? '°C' : '°F',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Icon(
                  weatherIconFor(w.iconCode),
                  size: 72,
                  color: weatherIconColor(w.iconCode),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${_capitalize(w.description)}   ${_t(w.tempMax)} / ${_t(w.tempMin)}',
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Feels like ${_t(w.feelsLike)}',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
          if (aq != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.pillBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.eco, size: 14, color: _aqiColor(aq.aqi)),
                  const SizedBox(width: 6),
                  Text(
                    'AQI ${aq.aqi}  ${aq.aqiLabel}',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUnitToggle() {
    Widget option(String label, bool selected, VoidCallback onTap) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: selected ? AppTheme.pillActive : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.pillBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          option('°C', _isCelsius, () {
            if (!_isCelsius) setState(() => _isCelsius = true);
          }),
          option('°F', !_isCelsius, () {
            if (_isCelsius) setState(() => _isCelsius = false);
          }),
        ],
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textSecondary),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ---------- Hourly ----------
  Widget _buildHourly(WeatherModel w) {
    final hourly = w.hourly.take(8).toList();
    if (hourly.isEmpty) return const SizedBox.shrink();

    final values = <double>[];
    final topLabels = <String>[];
    final bottomLabels = <String>[];

    for (int i = 0; i < hourly.length; i++) {
      final h = hourly[i];
      bottomLabels.add(i == 0 ? 'Now' : DateFormat('HH:mm').format(h.time));
      switch (_activeMetric) {
        case ChartMetric.temperature:
          values.add(_convert(h.temp));
          topLabels.add(_t(h.temp));
          break;
        case ChartMetric.precipitation:
          final p = h.pop * 100;
          values.add(p);
          topLabels.add('${p.round()}%');
          break;
        case ChartMetric.wind:
          final v = _isCelsius ? h.windSpeedKph : h.windSpeedKph * 0.621371;
          values.add(v);
          topLabels.add(v.toStringAsFixed(0));
          break;
      }
    }

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _sectionTitle(Icons.schedule, 'Hourly forecast'),
              const Spacer(),
              _metricTab('Temp', ChartMetric.temperature),
              _metricTab('Rain', ChartMetric.precipitation),
              _metricTab('Wind', ChartMetric.wind),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final h in hourly)
                Expanded(
                  child: Icon(
                    weatherIconFor(h.iconCode),
                    size: 22,
                    color: weatherIconColor(h.iconCode),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: HourlyChartPainter(
                values: values,
                topLabels: topLabels,
                bottomLabels: bottomLabels,
                lineColor: Colors.white,
                gradientTop: const Color(0x4DFFFFFF),
                gradientBottom: const Color(0x00FFFFFF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricTab(String label, ChartMetric metric) {
    final selected = _activeMetric == metric;
    return GestureDetector(
      onTap: () {
        if (!selected) setState(() => _activeMetric = metric);
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(left: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppTheme.pillActive : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  // ---------- Daily ----------
  Widget _buildDaily(WeatherModel w) {
    final daily = w.daily;
    if (daily.isEmpty) return const SizedBox.shrink();

    final lo = daily.map((d) => d.tempMin).reduce(math.min);
    final hi = daily.map((d) => d.tempMax).reduce(math.max);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.calendar_today, '${daily.length}-day forecast'),
          const SizedBox(height: 6),
          for (final d in daily)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 84,
                    child: Text(
                      _dayLabel(d.date, today),
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Icon(
                    weatherIconFor(d.iconCode),
                    size: 20,
                    color: weatherIconColor(d.iconCode),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      d.condition,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text(
                      _t(d.tempMin),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _rangeBar(d, lo, hi),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 34,
                    child: Text(
                      _t(d.tempMax),
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _dayLabel(DateTime date, DateTime today) {
    final diff = DateTime(date.year, date.month, date.day)
        .difference(today)
        .inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    return DateFormat('EEE d/M').format(date);
  }

  Widget _rangeBar(DailyForecast d, double lo, double hi) {
    const width = 56.0;
    final span = (hi - lo).abs() < 0.01 ? 1.0 : hi - lo;
    final left = ((d.tempMin - lo) / span * width).clamp(0.0, width - 4);
    final right = ((d.tempMax - lo) / span * width).clamp(0.0, width);
    final barWidth = (right - left).clamp(4.0, width - left);

    return SizedBox(
      width: width,
      height: 4,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Positioned(
            left: left,
            width: barWidth,
            top: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8FD3FF), Color(0xFFFFD54F)],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Detail tiles ----------
  Widget _buildDetails(WeatherModel w) {
    final wind = _isCelsius
        ? '${w.windSpeedKph.toStringAsFixed(1)} km/h'
        : '${(w.windSpeedKph * 0.621371).toStringAsFixed(1)} mph';

    final items = <(IconData, String, String)>[
      (Icons.thermostat, 'Feels like', _t(w.feelsLike)),
      (Icons.water_drop_outlined, 'Humidity', '${w.humidity}%'),
      (Icons.air, 'Wind', wind),
      (Icons.umbrella_outlined, 'Chance of rain', '${w.precipitationPop.round()}%'),
      (Icons.wb_twilight, 'Sunrise', _formatTime(w.sunrise)),
      (Icons.nights_stay_outlined, 'Sunset', _formatTime(w.sunset)),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.7,
      children: [
        for (final item in items)
          GlassCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(item.$1, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        item.$2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  item.$3,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
