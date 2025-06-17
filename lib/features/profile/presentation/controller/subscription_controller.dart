import 'package:get/get.dart';

class SubscriptionController extends GetxController {
  var selectedTab = 0.obs;

  void switchTab(int index) {
    selectedTab.value = index;
  }
}
