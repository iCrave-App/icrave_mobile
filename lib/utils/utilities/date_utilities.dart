import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/controllers/crave_theme_controller.dart';

Future<DateTime?> showAppDatePicker([int? initialDate]) async {
  return await showDatePicker(
      context: Get.context!,
      initialDate: DateTime(initialDate ?? DateTime.now().year - 18,
          DateTime.now().month, DateTime.now().day),
      lastDate: DateTime(initialDate ?? DateTime.now().year - 18, DateTime.now().month, DateTime.now().day),

      firstDate: DateTime(DateTime.now().year - 100),

      builder:  dateStyle
  );
}

Widget dateStyle(BuildContext context, Widget? child) {
  CraveThemeController themeController = Get.find();
  return Theme(
    data: themeController.isDarkTheme(context).value ? ThemeData.dark() : ThemeData
        .light().copyWith(
      colorScheme: ColorScheme.light().copyWith(
        primary: CraveColors.reddish_orange, // Header background color
        onPrimary: Colors.white, // Header text color
        onSurface: CraveColors.reddish_orange,
        // Date text color
      ),
    ),
    child: child ?? Container(),
  );
}