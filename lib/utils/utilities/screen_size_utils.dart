import 'package:flutter/material.dart';

class ScreenSize {
  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;
  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double sHeight(BuildContext context, double height) {
    double baseHeight = 812.0; // Base height used in your UI mockups
    return (screenHeight(context) / baseHeight) * height;
  }

  static double sWidth(BuildContext context, double width) {
    double baseWidth = 375.0; // Base width used in your UI mockups
    return (screenWidth(context) / baseWidth) * width;
  }

  static double fullScreenHeight(BuildContext context) => screenHeight(context);
  static double fullWidth(BuildContext context) => screenWidth(context);
}
