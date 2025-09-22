import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';


class CraveConnectController extends GetxController {
  late StreamSubscription<List<ConnectivityResult>> subscription;
  @override
  void onInit() {
    initConnectionStream();
    super.onInit();
  }

  initConnectionStream() {
    subscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      if (result.contains(ConnectivityResult.none)) {
        /*
        showSnackbar(Get.context!, AppSnackBarStatus.warning,
            message: "Your network is unstable", withCountdown: false, withCTA: false);
         */
      }
    }
    );
  }

  @override
  void onClose() {
    subscription.cancel();
    super.onClose();
  }
}


