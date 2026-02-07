import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/widgets/Loader1.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showLoading() {
  Get.dialog(
    Center(child: HeartBeatAnimation()),
    barrierDismissible: false,
  );
}

void showLoading2() {
  Get.dialog(
   Center(child: HeartBeatAnimation()),
    barrierDismissible: false,
  );
}

void hideLoading() {
  if (Get.isDialogOpen ?? false) {
    Get.back();
  }
}


void showSuccess(String message, {String? title}) {
  Get.snackbar(
    title ?? "Success!",
    message,
    backgroundColor: Colors.green.shade50,
    colorText: Colors.green.shade800,
    icon: Icon(Icons.check_circle, color: Colors.green),
    snackPosition: SnackPosition.TOP,
    borderRadius: 10,
    margin: const EdgeInsets.all(15),
    duration: const Duration(seconds: 3),
    animationDuration: const Duration(milliseconds: 500),
    snackStyle: SnackStyle.FLOATING,
    barBlur: 10,
    boxShadows: [
      BoxShadow(
        color: Colors.green.shade100,
        blurRadius: 8,
        offset: Offset(0, 2),
      ),
    ],
  );
}

void showError(String message, {String? title}) {
  Get.snackbar(
    title ?? "Error!",
    message,
    backgroundColor: Colors.red.shade50,
    colorText: Colors.red.shade800,
    icon: Icon(Icons.error, color: Colors.red),
    snackPosition: SnackPosition.TOP,
    borderRadius: 10,
    margin: const EdgeInsets.all(15),
    duration: const Duration(seconds: 4),
    animationDuration: const Duration(milliseconds: 500),
    snackStyle: SnackStyle.FLOATING,
    barBlur: 10,
    boxShadows: [
      BoxShadow(
        color: Colors.red.shade100,
        blurRadius: 8,
        offset: Offset(0, 2),
      ),
    ],
  );
}
