import 'package:purchases_flutter/purchases_flutter.dart';
import 'dart:io';

Future<void> initializeRevenueCat() async {
  // Platform-specific API keys
  String apiKey;
  if (Platform.isIOS) {
    apiKey = 'test_dRGMBNcsPzMoThFHeihPdceoqwF';
  } else if (Platform.isAndroid) {
    apiKey = 'test_dRGMBNcsPzMoThFHeihPdceoqwF';
  } else {
    throw UnsupportedError('Platform not supported');
  }
  
  await Purchases.configure(PurchasesConfiguration(apiKey));
}




// CustomerInfo customerInfo = await Purchases.getCustomerInfo();
// final hasPro = customerInfo.entitlements.active.containsKey('Icrave Pro');





// final paywallResult = await RevenueCatUI.presentPaywall();





// class ContentView extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: PaywallView(
//         onDismiss: () {
//           // Dismiss the paywall, e.g. remove the view, navigate to another screen.
//         },
//       ),
//     );
//   }
// }