import 'package:flutter/material.dart';

class FaceMeshPainter extends CustomPainter {
  final Color borderColor;

  FaceMeshPainter({required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = borderColor.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw a bounding box/mesh outline (placeholder for real mesh points)
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(30)),
      paint,
    );

    // Draw some "mesh" dots for visual effect
    final dotPaint = Paint()..color = borderColor.withOpacity(0.3);
    for (var i = 0; i < 5; i++) {
      for (var j = 0; j < 5; j++) {
        canvas.drawCircle(
          Offset(size.width * (i + 1) / 6, size.height * (j + 1) / 6),
          2,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
