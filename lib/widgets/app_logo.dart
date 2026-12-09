import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The hexagon "guardian" logo from the prototype's splash screen.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: const CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final hexagon = Path();
    for (var i = 0; i < 6; i++) {
      final angle = -pi / 2 + i * pi / 3;
      final point = c + Offset(cos(angle), sin(angle)) * (r * 0.92);
      i == 0 ? hexagon.moveTo(point.dx, point.dy) : hexagon.lineTo(point.dx, point.dy);
    }
    hexagon.close();
    canvas.drawPath(hexagon, stroke);

    final hood = Path()
      ..moveTo(c.dx - r * 0.34, c.dy - r * 0.30)
      ..lineTo(c.dx, c.dy - r * 0.52)
      ..lineTo(c.dx + r * 0.34, c.dy - r * 0.30);
    canvas.drawPath(hood, stroke);

    final cyan = Paint()..color = AppColors.accent;
    canvas.drawCircle(c + Offset(-r * 0.24, r * 0.02), r * 0.12, cyan);
    canvas.drawCircle(c + Offset(r * 0.24, r * 0.02), r * 0.12, cyan);

    final smile = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.07
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: c + Offset(0, r * 0.2), width: r * 0.6, height: r * 0.36),
      pi * 0.2,
      pi * 0.6,
      false,
      smile,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
