import 'package:flutter/material.dart';

// Простой рисовальщик графиков
class SimpleLineChartPainter extends CustomPainter {
  final List<double> data;
  final Color color;

  SimpleLineChartPainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final dotBorderPaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();

    // Grid lines
    final gridPaint = Paint()
      ..color = Colors.grey[200]!
      ..strokeWidth = 1;

    // Draw Y axis lines
    for (int i = 0; i <= 4; i++) {
      double y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw X axis labels
    double stepX = size.width / (data.length - 1);
    for (int i = 0; i < data.length; i++) {
      double x = i * stepX;
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x, size.height - 5),
        gridPaint,
      );
    }

    // Draw chart line
    double maxVal = 100;
    double minVal = 0;

    for (int i = 0; i < data.length; i++) {
      double x = i * stepX;
      double y =
          size.height - ((data[i] - minVal) / (maxVal - minVal) * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);

    // Draw dots
    for (int i = 0; i < data.length; i++) {
      double x = i * stepX;
      double y =
          size.height - ((data[i] - minVal) / (maxVal - minVal) * size.height);

      canvas.drawCircle(Offset(x, y), 5, dotPaint);
      canvas.drawCircle(Offset(x, y), 5, dotBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
