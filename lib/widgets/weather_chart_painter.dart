// lib/widgets/weather_chart_painter.dart
import 'package:flutter/material.dart';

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
    // Layout margins: space on top for values, space on bottom for time labels
    const double topPadding = 26.0;
    const double bottomPadding = 26.0;
    final double chartHeight = size.height - topPadding - bottomPadding;

    if (chartHeight <= 0 || size.width <= 0) return;

    double minVal = values.reduce((a, b) => a < b ? a : b);
    double maxVal = values.reduce((a, b) => a > b ? a : b);

    // Provide safety margin so points aren't pinned to the exact edge
    if ((maxVal - minVal).abs() < 0.001) {
      minVal -= 1.0;
      maxVal += 1.0;
    } else {
      final range = maxVal - minVal;
      minVal -= range * 0.15;
      maxVal += range * 0.15;
    }

    final double valRange = maxVal - minVal;
    final List<Offset> points = [];

    final double stepX = n > 1 ? size.width / (n - 1) : size.width;

    for (int i = 0; i < n; i++) {
      final double x = n > 1 ? i * stepX : size.width / 2;
      final double normalized = (values[i] - minVal) / valRange;
      final double y = topPadding + (1.0 - normalized.clamp(0.0, 1.0)) * chartHeight;
      points.add(Offset(x, y));
    }

    // Build smooth bezier path
    final Path linePath = Path();
    linePath.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      linePath.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        p1.dx,
        p1.dy,
      );
    }

    // Area fill path
    final Path fillPath = Path.from(linePath);
    fillPath.lineTo(points.last.dx, size.height - bottomPadding);
    fillPath.lineTo(points.first.dx, size.height - bottomPadding);
    fillPath.close();

    // Fill paint
    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [gradientTop, gradientBottom],
      ).createShader(Rect.fromLTWH(0, topPadding, size.width, chartHeight));

    canvas.drawPath(fillPath, fillPaint);

    // Line paint
    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // Draw dots, top labels, and bottom time labels
    final TextPainter tp = TextPainter(textDirection: TextDirection.ltr);

    for (int i = 0; i < points.length; i++) {
      final pt = points[i];

      // Small glowing dot
      final Paint dotPaint = Paint()
        ..color = lineColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pt, 3.0, dotPaint);

      // Top value label (e.g. 30°)
      if (i < topLabels.length) {
        tp.text = TextSpan(
          text: topLabels[i],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        );
        tp.layout();
        tp.paint(
          canvas,
          Offset(pt.dx - tp.width / 2, pt.dy - tp.height - 4),
        );
      }

      // Bottom time label (e.g. Now, 4 PM)
      if (i < bottomLabels.length) {
        tp.text = TextSpan(
          text: bottomLabels[i],
          style: const TextStyle(
            color: Color(0xFF9E9EA7),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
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
