import 'package:flutter/widgets.dart';

import '../design.dart';

/// The app logo: a dumbbell resting on a plate, on a blue rounded square.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: 'Rep & Plate logo',
        child: CustomPaint(size: Size.square(size), painter: const _LogoPainter()),
      );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  /// Left, top, width, height and corner radius on the 72 x 72 grid of the design.
  static const _bars = [
    (14.0, 19.0, 8.0, 24.0, 2.5),
    (22.0, 23.0, 5.0, 16.0, 2.0),
    (27.0, 28.5, 18.0, 5.0, 2.0),
    (45.0, 23.0, 5.0, 16.0, 2.0),
    (50.0, 19.0, 8.0, 24.0, 2.5),
    (9.0, 45.0, 54.0, 3.0, 1.5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    void rect((double, double, double, double, double) r, Color color) => canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(r.$1, r.$2, r.$3, r.$4), Radius.circular(r.$5)), Paint()..color = color);
    canvas.scale(size.width / 72);
    rect((0, 0, 72, 72, 20), AppColors.primary);
    for (final b in _bars) {
      rect(b, AppColors.card);
    }
    canvas.drawPath(
        Path()
          ..moveTo(17, 48)
          ..lineTo(55, 48)
          ..lineTo(52.5, 51)
          ..quadraticBezierTo(51.8, 51.8, 50.6, 51.8)
          ..lineTo(21.4, 51.8)
          ..quadraticBezierTo(20.2, 51.8, 19.5, 51)
          ..close(),
        Paint()..color = AppColors.card);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => false;
}
