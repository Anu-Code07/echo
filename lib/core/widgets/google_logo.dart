import 'package:flutter/material.dart';

/// Official Google "G" mark — multicolor, no external asset.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 48;
    canvas.scale(scale);

    final blue = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    final green = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.fill;
    final yellow = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.fill;
    final red = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.fill;
    final white = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Simplified Google G: colored arc ring + blue bar
    final center = const Offset(24, 24);
    final outer = Rect.fromCircle(center: center, radius: 20);

    // Red (top-right)
    canvas.drawArc(outer, -0.9, 1.6, true, red);
    // Yellow (bottom-right)
    canvas.drawArc(outer, 0.7, 1.2, true, yellow);
    // Green (bottom-left)
    canvas.drawArc(outer, 1.9, 1.3, true, green);
    // Blue (top-left + bar)
    canvas.drawArc(outer, 3.2, 1.6, true, blue);

    // Punch hole
    canvas.drawCircle(center, 12, white);

    // Blue horizontal bar of the G
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(22, 18, 18, 12),
        const Radius.circular(2),
      ),
      blue,
    );
    canvas.drawCircle(const Offset(24, 24), 6, white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
