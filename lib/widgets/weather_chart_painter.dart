// lib/widgets/weather_chart_painter.dart
import 'package:flutter/material.dart';

/// Smooth hourly curve. Each point sits in the centre of an equal-width
/// cell so it lines up with a Row of Expanded children above it.
class HourlyChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> topLabels;
  final List<String> bottomLabels;
  final Color lineColor;
  final Color gradientTop;
  final Color gradientBottom;

  HourlyChartPainter({
    required this.values,
    required this.topLabels,
    required this.bottomLabels,
    required this.lineColor,
    required this.gradientTop,
    required this.gradientBottom,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final n = values.length;
    const double topPadding = 22.0;
    const double bottomPadding = 24.0;
    final double chartHeight = size.height - topPadding - bottomPadding;
    if (chartHeight <= 0 || size.width <= 0) return;

    double minVal = values.reduce((a, b) => a < b ? a : b);
    double maxVal = values.reduce((a, b) => a > b ? a : b);
    if ((maxVal - minVal).abs() < 0.001) {
      minVal -= 1.0;
      maxVal += 1.0;
    } else {
      final range = maxVal - minVal;
      minVal -= range * 0.15;
      maxVal += range * 0.15;
    }
    final double valRange = maxVal - minVal;
    final double cell = size.width / n;

    final points = <Offset>[
      for (int i = 0; i < n; i++)
        Offset(
          cell * (i + 0.5),
          topPadding +
              (1.0 - ((values[i] - minVal) / valRange).clamp(0.0, 1.0)) *
                  chartHeight,
        ),
    ];

    final Path linePath = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = p0.dx + (p1.dx - p0.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final Path fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height - bottomPadding)
      ..lineTo(points.first.dx, size.height - bottomPadding)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [gradientTop, gradientBottom],
        ).createShader(Rect.fromLTWH(0, topPadding, size.width, chartHeight)),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final dotPaint = Paint()..color = lineColor;
    final tp = TextPainter(textDirection: TextDirection.ltr);

    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      canvas.drawCircle(pt, 3.0, dotPaint);

      if (i < topLabels.length) {
        tp.text = TextSpan(
          text: topLabels[i],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        );
        tp.layout();
        tp.paint(canvas, Offset(pt.dx - tp.width / 2, pt.dy - tp.height - 5));
      }

      if (i < bottomLabels.length) {
        tp.text = TextSpan(
          text: bottomLabels[i],
          style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 11),
        );
        tp.layout();
        tp.paint(
          canvas,
          Offset(pt.dx - tp.width / 2, size.height - bottomPadding + 8),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant HourlyChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.topLabels != topLabels ||
        oldDelegate.lineColor != lineColor;
  }
}
