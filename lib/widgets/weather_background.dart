// lib/widgets/weather_background.dart
import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Full-screen sky gradient that smoothly animates whenever the
/// current weather condition changes. Shared by every tab.
class WeatherBackground extends StatelessWidget {
  final Widget child;
  const WeatherBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppTheme.condition,
      child: child,
      builder: (context, code, child) => AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppTheme.gradientFor(code),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Translucent frosted card used throughout the app.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: child,
    );
  }
}
