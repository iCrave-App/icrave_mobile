import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/services/app_keys.dart';
import 'package:icrave_mobile/utils/widgets/Loader1.dart';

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
  rootScaffoldMessengerKey.currentState
    ?..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade800, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: Colors.green.shade800),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade50,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 4,
      ),
    );
}

void showError(String message, {String? title}) {
  rootScaffoldMessengerKey.currentState
    ?..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error, color: Colors.red.shade800, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: Colors.red.shade800),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade50,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 4,
      ),
    );
}
