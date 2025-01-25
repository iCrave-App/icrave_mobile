import 'package:flutter/material.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class TooltipPainter extends CustomPainter {

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = CraveColors.reddish_orange
      ..style = PaintingStyle.fill;

    // Define the path for the tooltip tail
    final Path path = Path();
    path.moveTo(size.width / 2 - 10, size.height); // Start at bottom center
    path.lineTo(size.width / 2, size.height + 10); // Draw the tail tip
    path.lineTo(size.width / 2 + 10, size.height); // Close the tail
    path.close();

    // Draw the path
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
