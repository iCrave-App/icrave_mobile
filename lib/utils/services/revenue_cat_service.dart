import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'dart:io';

import 'package:purchases_ui_flutter/views/paywall_view.dart';

Future<void> initializeRevenueCat() async {
  // Platform-specific API keys
  String apiKey;
  if (Platform.isIOS) {
    apiKey = 'test_dRGMBNcsPzMoThFHeihPdceoqwF';
  } else if (Platform.isAndroid) {
    apiKey = 'goog_GihCLCLtbWwXpVfbxZtBURXHeal';
  } else {
    throw UnsupportedError('Platform not supported');
  }
  
 // await Purchases.configure(PurchasesConfiguration(apiKey));
}




// CustomerInfo customerInfo = await Purchases.getCustomerInfo();
// final hasPro = customerInfo.entitlements.active.containsKey('Icrave Pro');
Future<bool> isRevenueCatReady() async {
  try {
    await Purchases.getCustomerInfo();
    return true;
  } catch (_) {
    return false;
  }
}





// final paywallResult = await RevenueCatUI.presentPaywall();





class ContentView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      body: PaywallView(
        onDismiss: () {
          Get.back();
          // Dismiss the paywall, e.g. remove the view, navigate to another screen.
        },
      ),
    );
  }
}
