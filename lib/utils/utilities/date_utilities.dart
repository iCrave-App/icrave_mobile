import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/controllers/crave_theme_controller.dart';
import 'package:intl/intl.dart';

Future<DateTime?> showAppDatePicker([int? initialDate]) async {
  return await showDatePicker(
      context: Get.context!,
      initialDate: DateTime(initialDate ?? DateTime.now().year - 18,
          DateTime.now().month, DateTime.now().day),
      lastDate: DateTime(initialDate ?? DateTime.now().year - 18,
          DateTime.now().month, DateTime.now().day),
      firstDate: DateTime(DateTime.now().year - 100),
      builder: dateStyle);
}

Widget dateStyle(BuildContext context, Widget? child) {
  CraveThemeController themeController = Get.find();
  return Theme(
    data: themeController.isDarkTheme(context).value
        ? ThemeData.dark()
        : ThemeData.light().copyWith(
            colorScheme: ColorScheme.light().copyWith(
              primary: CraveColors.dark_red, // Header background color
              onPrimary: Colors.white, // Header text color
              onSurface: CraveColors.dark_red,
              // Date text color
            ),
          ),
    child: child ?? Container(),
  );
}

DateTime? stringToDateUtc(String dateString) {

  try {

    String isoFormattedString = '${dateString.replaceFirst(" ", 'T')}Z';

    print("iso formatted $isoFormattedString");

    DateTime utcDate = DateTime.parse(isoFormattedString).toUtc();

    print("UTC DateTime: $utcDate");

    return utcDate;

  }
  catch (e) {
    return null;
  }
}

bool isExpired(String date) {
  if (date.isEmpty) {
    print("DATE: Empty date string provided. Considering it expired.");
    return true;
  }

  DateTime? parsedDate = stringToDateUtc(date);

  if (parsedDate == null) {
    print("Parsed date is null. Considering it expired.");
    return true;
  }

  DateTime nowUtc = DateTime.now().toUtc();
  print("Parsed Date: $parsedDate");
  print("Current UTC DateTime: $nowUtc");

  // Using isAfter means the function will return true if parsedDate is in the future.
  bool isExpired = parsedDate.toUtc().isBefore(nowUtc);
  print("isExpired (using isAfter): $isExpired");

  return isExpired;
}


String formatTimestamp(DateTime dateTime) {
  final now = DateTime.now();
  final difference = now.difference(dateTime);

  if (difference.inDays == 0) {
    // For messages sent today, you might return just "Today" or a formatted time.
    return "Today";
  } else if (difference.inDays == 1) {
    return "Yesterday";
  } else {
    // Format as day month year, e.g., "05 Sep 2023"
    return DateFormat('dd MMM yyyy').format(dateTime);
  }
}

