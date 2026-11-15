// lib/widgets/weather_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import 'weather_chart_painter.dart';

enum ChartMetric { temperature, precipitation, wind }

class WeatherCard extends StatefulWidget {
  final WeatherModel weather;

  const WeatherCard({super.key, required this.weather});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  bool _isCelsius = true;
  ChartMetric _activeMetric = ChartMetric.temperature;
  int _selectedDayIndex = 0;

  String _formatTemp(double celsius) {
    if (_isCelsius) {
      return '${celsius.round()}°';
    } else {
      final fahrenheit = (celsius * 9 / 5) + 32;
      return '${fahrenheit.round()}°';
    }
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  String _formatTime(int epochSeconds) {
    if (epochSeconds <= 0) return '--:--';
    final dt = DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000);
    return DateFormat('h:mm a').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final weather = widget.weather;
    final now = DateTime.now();
    final formattedDateTime = DateFormat('EEEE, MMM d, h:mm a').format(now);
    final sunriseText = _formatTime(weather.sunrise);
    final sunsetText = _formatTime(weather.sunset);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header (Location, Condition, Date/Time, Sunrise/Sunset)
              _buildHeader(
                weather: weather,
                formattedDateTime: formattedDateTime,
                sunriseText: sunriseText,
                sunsetText: sunsetText,
                isWide: isWide,
              ),

              const SizedBox(height: 16),

              // Main Section: Weather Stats + Hourly Chart Card
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: _buildLeftStatsBlock(weather),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 6,
                      child: _buildChartCard(weather),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _buildLeftStatsBlock(weather),
                    const SizedBox(height: 16),
                    _buildChartCard(weather),
                  ],
                ),

              const SizedBox(height: 16),

              // 7-Day Forecast Row
              _buildDailyForecastRow(weather),
            ],
          ),
        );
      },
    );
  }

  // 1. Top Header
  Widget _buildHeader({
    required WeatherModel weather,
    required String formattedDateTime,
    required String sunriseText,
    required String sunsetText,
    required bool isWide,
  }) {
    final locationText = weather.country.isNotEmpty
        ? '${weather.city}, ${weather.country}'
        : weather.city;

    final conditionText = '${_capitalize(weather.description)} • $formattedDateTime';
    final sunInfoText = 'Sunrise $sunriseText • Sunset $sunsetText';

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                locationText,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                conditionText,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Text(
            sunInfoText,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                locationText,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          conditionText,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          sunInfoText,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // 2. Left Stats Block
  Widget _buildLeftStatsBlock(WeatherModel weather) {
    final windDisplay = _isCelsius
        ? '${weather.windSpeedKph.toStringAsFixed(2)} KpH'
        : '${(weather.windSpeedKph * 0.621371).toStringAsFixed(2)} MpH';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + Temperature + C/F toggle
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.network(
                WeatherService.getWeatherIconUrl(weather.iconCode),
                width: 64,
                height: 64,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.cloud,
                  size: 54,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatTemp(weather.temperature),
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.0,
                ),
              ),
              const SizedBox(width: 12),
              // C / F Pill Toggle
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.pillBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.cardBorderLight),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildUnitToggleOption('C', _isCelsius, () {
                      if (!_isCelsius) setState(() => _isCelsius = true);
                    }),
                    _buildUnitToggleOption('F', !_isCelsius, () {
                      if (_isCelsius) setState(() => _isCelsius = false);
                    }),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // High / Low
          Text(
            'High ${_formatTemp(weather.tempMax)}  •  Low ${_formatTemp(weather.tempMin)}',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 12),
          const Divider(color: AppTheme.cardBorder, height: 1),
          const SizedBox(height: 12),

          // Stat Rows
          _buildStatRow('Humidity', '${weather.humidity}%'),
          const SizedBox(height: 8),
          _buildStatRow('Precipitation', '${weather.precipitationPop.round()}%'),
          const SizedBox(height: 8),
          _buildStatRow('Wind', windDisplay),
        ],
      ),
    );
  }

  Widget _buildUnitToggleOption(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.pillActive : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // 3. Hourly Forecast Chart Card
  Widget _buildChartCard(WeatherModel weather) {
    final hourly = weather.hourly;

    // Build values, topLabels, and bottomLabels based on active metric
    final List<double> values = [];
    final List<String> topLabels = [];
    final List<String> bottomLabels = [];

    Color lineColor = AppTheme.chartGoldLine;
    Color gradientTop = AppTheme.chartGoldGradientTop;
    Color gradientBottom = AppTheme.chartGoldGradientBottom;

    if (_activeMetric == ChartMetric.precipitation) {
      lineColor = AppTheme.chartBlueLine;
      gradientTop = AppTheme.chartBlueGradientTop;
      gradientBottom = AppTheme.chartBlueGradientBottom;
    } else if (_activeMetric == ChartMetric.wind) {
      lineColor = AppTheme.chartTealLine;
      gradientTop = AppTheme.chartTealGradientTop;
      gradientBottom = AppTheme.chartTealGradientBottom;
    }

    if (hourly.isEmpty) {
      // Fallback synthetic data if hourly is empty
      final nowHour = DateTime.now().hour;
      for (int i = 0; i < 8; i++) {
        final h = (nowHour + i * 3) % 24;
        final timeLabel = i == 0 ? 'Now' : DateFormat('h a').format(DateTime(2026, 1, 1, h));
        bottomLabels.add(timeLabel);

        if (_activeMetric == ChartMetric.temperature) {
          final t = weather.temperature - (i % 3);
          values.add(t);
          topLabels.add(_formatTemp(t));
        } else if (_activeMetric == ChartMetric.precipitation) {
          final p = weather.precipitationPop;
          values.add(p);
          topLabels.add('${p.round()}%');
        } else {
          final w = weather.windSpeedKph;
          values.add(w);
          topLabels.add(w.toStringAsFixed(1));
        }
      }
    } else {
      for (int i = 0; i < hourly.length && i < 8; i++) {
        final item = hourly[i];
        final timeLabel = i == 0 ? 'Now' : DateFormat('h a').format(item.time);
        bottomLabels.add(timeLabel);

        if (_activeMetric == ChartMetric.temperature) {
          final t = _isCelsius ? item.temp : (item.temp * 9 / 5) + 32;
          values.add(t);
          topLabels.add(_formatTemp(item.temp));
        } else if (_activeMetric == ChartMetric.precipitation) {
          final p = (item.pop * 100);
          values.add(p);
          topLabels.add('${p.round()}%');
        } else {
          final w = _isCelsius ? item.windSpeedKph : item.windSpeedKph * 0.621371;
          values.add(w);
          topLabels.add(w.toStringAsFixed(1));
        }
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tab Switcher
          Row(
            children: [
              _buildChartTab(
                'Temperature',
                ChartMetric.temperature,
              ),
              const SizedBox(width: 8),
              _buildChartTab(
                'Precipitation',
                ChartMetric.precipitation,
              ),
              const SizedBox(width: 8),
              _buildChartTab(
                'Wind',
                ChartMetric.wind,
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Custom Area Chart
          SizedBox(
            height: 140,
            width: double.infinity,
            child: CustomPaint(
              painter: HourlyChartPainter(
                values: values,
                topLabels: topLabels,
                bottomLabels: bottomLabels,
                lineColor: lineColor,
                gradientTop: gradientTop,
                gradientBottom: gradientBottom,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartTab(String label, ChartMetric metric) {
    final isSelected = _activeMetric == metric;

    return GestureDetector(
      onTap: () {
        if (_activeMetric != metric) {
          setState(() => _activeMetric = metric);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.pillActive : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // 4. 7-Day Daily Forecast Row
  Widget _buildDailyForecastRow(WeatherModel weather) {
    final daily = weather.daily;
    if (daily.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(daily.length, (index) {
          final item = daily[index];
          final isSelected = index == _selectedDayIndex;

          return GestureDetector(
            onTap: () {
              setState(() => _selectedDayIndex = index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                right: index == daily.length - 1 ? 0 : 8,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.cardBgSelected : AppTheme.bgSecondary,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? const Color(0xFF3B4860) : AppTheme.cardBorder,
                  width: isSelected ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.dayName,
                    style: TextStyle(
                      color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Image.network(
                    WeatherService.getWeatherIconUrl(item.iconCode),
                    width: 38,
                    height: 38,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.cloud,
                      size: 32,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_formatTemp(item.tempMax)} ${_formatTemp(item.tempMin)}',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
