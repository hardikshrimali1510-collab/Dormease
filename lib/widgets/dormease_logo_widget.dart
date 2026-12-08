import 'package:flutter/material.dart';

class DormEaseLogoWidget extends StatelessWidget {
  final double iconSize;
  final double fontSize;
  final Color navyColor;
  final Color blueColor;

  const DormEaseLogoWidget({
    super.key,
    this.iconSize = 100.0,
    this.fontSize = 38.0,
    this.navyColor = const Color(0xFF0F172A),
    this.blueColor = const Color(0xFF2563EB),
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Custom Painted House & Bed Icon
        CustomPaint(
          size: Size(iconSize * 1.1, iconSize),
          painter: _DormEaseIconPainter(color: blueColor),
        ),
        const SizedBox(height: 12),

        // "DormEase" Typography
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Dorm',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  color: navyColor,
                  letterSpacing: -0.5,
                ),
              ),
              TextSpan(
                text: 'Ease',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  color: blueColor,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DormEaseIconPainter extends CustomPainter {
  final Color color;

  _DormEaseIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final width = size.width;
    final height = size.height;

    // 1. House Roof Outline
    final roofPath = Path();
    roofPath.moveTo(width * 0.12, height * 0.38);
    roofPath.lineTo(width * 0.5, height * 0.10);
    roofPath.lineTo(width * 0.88, height * 0.38);
    canvas.drawPath(roofPath, paint);

    // House Side Pillars
    canvas.drawLine(
      Offset(width * 0.18, height * 0.38),
      Offset(width * 0.18, height * 0.82),
      paint,
    );
    canvas.drawLine(
      Offset(width * 0.82, height * 0.38),
      Offset(width * 0.82, height * 0.82),
      paint,
    );

    // 2. Window (4 panes)
    final paneWidth = width * 0.07;
    final paneHeight = height * 0.07;
    final winCenterX = width * 0.5;
    final winCenterY = height * 0.28;

    // Top-Left Pane
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(winCenterX - paneWidth - 2, winCenterY - paneHeight - 2, paneWidth, paneHeight),
        const Radius.circular(2),
      ),
      fillPaint,
    );
    // Top-Right Pane
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(winCenterX + 2, winCenterY - paneHeight - 2, paneWidth, paneHeight),
        const Radius.circular(2),
      ),
      fillPaint,
    );
    // Bottom-Left Pane
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(winCenterX - paneWidth - 2, winCenterY + 2, paneWidth, paneHeight),
        const Radius.circular(2),
      ),
      fillPaint,
    );
    // Bottom-Right Pane
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(winCenterX + 2, winCenterY + 2, paneWidth, paneHeight),
        const Radius.circular(2),
      ),
      fillPaint,
    );

    // 3. Bed (Headboard, Pillow, Mattress, Legs)
    final bedTop = height * 0.52;

    // Pillow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(width * 0.26, bedTop - height * 0.08, width * 0.16, height * 0.07),
        const Radius.circular(4),
      ),
      fillPaint,
    );

    // Mattress RRect Bar
    final mattressRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(width * 0.22, bedTop, width * 0.56, height * 0.12),
      const Radius.circular(6),
    );
    canvas.drawRRect(mattressRRect, fillPaint);

    // Bed Headboard Pillar
    canvas.drawLine(
      Offset(width * 0.22, bedTop - height * 0.12),
      Offset(width * 0.22, bedTop + height * 0.22),
      paint..strokeWidth = size.width * 0.065,
    );

    // Bed Footboard Pillar
    canvas.drawLine(
      Offset(width * 0.78, bedTop + height * 0.02),
      Offset(width * 0.78, bedTop + height * 0.22),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _DormEaseIconPainter oldDelegate) => false;
}
