import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = LogoSize.large});
  final LogoSize size;

  @override
  Widget build(BuildContext context) {
    final iconSize = switch (size) {
      LogoSize.small  => 60.0,
      LogoSize.medium => 90.0,
      LogoSize.large  => 120.0,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Icon ────────────────────────────────────────────────────────
        SizedBox(
          width:  iconSize,
          height: iconSize * 0.85,
          child:  CustomPaint(painter: _LogoIconPainter()),
        ),
        const SizedBox(height: 10),

        // ── DIAGNOSIS wordmark ───────────────────────────────────────────
        Text(
          'DIAGNOSIS',
          style: AppTextStyles.brandName.copyWith(
            fontSize: switch (size) {
              LogoSize.small  => 18,
              LogoSize.medium => 24,
              LogoSize.large  => 30,
            },
          ),
        ),
        const SizedBox(height: 4),

        // ── — THE CAR — ──────────────────────────────────────────────────
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _line(),
            const SizedBox(width: 6),
            Text('THE CAR', style: AppTextStyles.brandTagline),
            const SizedBox(width: 6),
            _line(),
          ],
        ),
      ],
    );
  }

  Widget _line() => Container(width: 28, height: 0.5, color: AppColors.primary);
}

enum LogoSize { small, medium, large }

// ── Custom painter that draws the car + heartbeat + OBD plug + circle ────────

class _LogoIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer purple circle (magnifier ring)
    final circlePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045;

    canvas.drawCircle(
      Offset(w * 0.62, h * 0.38),
      w * 0.30,
      circlePaint,
    );

    // Car body
    final carPaint = Paint()
      ..color = AppColors.primaryLight
      ..style = PaintingStyle.fill;

    final carBody = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.04, h * 0.42, w * 0.52, h * 0.25),
      const Radius.circular(4),
    );
    canvas.drawRRect(carBody, carPaint);

    // Car roof
    final roofPath = Path()
      ..moveTo(w * 0.14, h * 0.42)
      ..lineTo(w * 0.20, h * 0.24)
      ..lineTo(w * 0.46, h * 0.24)
      ..lineTo(w * 0.52, h * 0.42)
      ..close();
    canvas.drawPath(roofPath, carPaint..color = const Color(0xFFC4B5FD));

    // Wheels
    final wheelPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035;

    canvas.drawCircle(Offset(w * 0.18, h * 0.72), w * 0.09, wheelPaint);
    canvas.drawCircle(Offset(w * 0.44, h * 0.72), w * 0.09, wheelPaint);

    // Heartbeat / ECG line
    final ecgPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.030
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final ecgPath = Path()
      ..moveTo(w * 0.24, h * 0.50)
      ..lineTo(w * 0.34, h * 0.50)
      ..lineTo(w * 0.38, h * 0.30)
      ..lineTo(w * 0.44, h * 0.65)
      ..lineTo(w * 0.50, h * 0.38)
      ..lineTo(w * 0.56, h * 0.50)
      ..lineTo(w * 0.64, h * 0.50);

    canvas.drawPath(ecgPath, ecgPaint);

    // OBD plug body
    final plugPaint = Paint()..color = AppColors.primary;
    final plugRect  = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.72, h * 0.52, w * 0.22, h * 0.20),
      const Radius.circular(3),
    );
    canvas.drawRRect(plugRect, plugPaint);

    // OBD pins
    final pinPaint = Paint()..color = const Color(0xFFC4B5FD);
    for (int i = 0; i < 2; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * (0.75 + i * 0.10), h * 0.57, w * 0.06, h * 0.05),
          const Radius.circular(1),
        ),
        pinPaint,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.75, h * 0.64, w * 0.16, h * 0.03),
        const Radius.circular(1),
      ),
      pinPaint,
    );

    // Handle of the magnifier (diagonal line)
    final handlePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = w * 0.060
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.84, h * 0.62),
      Offset(w * 0.96, h * 0.82),
      handlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
