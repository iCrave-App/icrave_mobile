import 'package:flutter/material.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/widgets/tooltip_painter.dart';

double calculateTooltipPosition(
    BuildContext context,
    double value, {
      required double min,
      required double max,
    }) {
  // Get the screen width
  double screenWidth = MediaQuery.of(context).size.width;

  // Get the slider's width (90% of the screen width as an example)
  double sliderWidth = screenWidth * 0.64;

  // Map the slider value (min to max) to a position within the slider width
  double relativePosition = (value - min) / (max - min);

  // Calculate the absolute position within the slider
  double tooltipPosition = relativePosition * sliderWidth;

  // Add padding to ensure the tooltip stays within the screen bounds
  const double padding = 16;
  return tooltipPosition + padding;
}

