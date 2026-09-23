import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/profile_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/matched_screen.dart';
import 'package:icrave_mobile/features/explore/presentation/screens/explore_screen.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferences.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferred_distance.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/settings_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/subscription_controller.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/controllers/splash_screen_controller.dart';

import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen1.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen2.dart';
import 'package:icrave_mobile/firebase_options.dart';

import 'package:icrave_mobile/utils/controllers/crave_connect_controller.dart';
import 'package:icrave_mobile/utils/controllers/crave_theme_controller.dart';
import 'package:icrave_mobile/utils/routes/crave_pages.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/revenue_cat_service.dart';
import 'package:icrave_mobile/utils/services/subscription_access_service.dart';
import 'package:icrave_mobile/utils/theme/themes.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'features/blind_date/presentation/controllers/blind_date_controller.dart';
import 'features/notifications/presentation/controller/notifications_controller.dart';
import 'features/onboarding/presentation/controller/onboarding_controller.dart';
import 'features/splashscreen/presentation/screens/splash_screen.dart';
import 'utils/services/app_keys.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // RevenueCat init
  final rcKey = Platform.isAndroid
      ? 'goog_GihCLCLtbWwXpVfbxZtBURXHeal'
      : 'appl_LgnrblaKVOVrMPJDwSkGqBKwZBC';
  debugPrint('[RC] ▶ Configuring RevenueCat — platform: ${Platform.isIOS ? "iOS" : "Android"}, key: $rcKey');
  await Purchases.setLogLevel(LogLevel.debug);
  await Purchases.configure(PurchasesConfiguration(rcKey));
  debugPrint('[RC] ✅ RevenueCat configured');

  // OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
  // // Platform.isIOS
  // //     ? OneSignal.initialize("")
  // //     :
  //     OneSignal.initialize("bdffcd16-80b2-43cb-ba4a-6483d6b96b63");

  // OneSignal.Notifications.requestPermission(true);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // try {
  //   final offerings = await Purchases.getOfferings();
  //   // use offerings

  //   final current = offerings.current;

  //   print(" offerings found");
  //   print(" offerings found");
  //   print(" offerings found");

  //   if (current == null) {
  //     print("No offerings found");
  //     print("No offerings found");

  //     return;
  //   }
  // } catch (e) {
  //   debugPrint("RevenueCat error: $e");
  //   // error
  // }

  FlutterNativeSplash.remove();

  runApp(App());
}

class App extends StatelessWidget {
  App({super.key});

  final connectivityCtrl = Get.put(CraveConnectController(), permanent: true);
  final controller = Get.put(CraveThemeController(), permanent: true);
  final splashCtrl = Get.put(SplashScreenController(), permanent: true);
  final onboardingCtrl = Get.put(OnboardingController(), permanent: true);
  final blindDateCtril = Get.put(BlindDateController(), permanent: true);
  final subscriptionAccessCtrl =
      Get.put(SubscriptionAccessService(), permanent: true);
  final tabBarCtrl = Get.put(SubscriptionController(), permanent: true);
  final settingCtrl = Get.put(SettingsController(), permanent: true);
  final editProfileCtrl = Get.put(EditProfileController(), permanent: true);

  final notificationCtrl = Get.put(NotificationsController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      child: GetMaterialApp(
        builder: (context, child) {
          final mediaQueryData = MediaQuery.of(context);
          final scale = mediaQueryData.textScaler
              .clamp(minScaleFactor: 1.0, maxScaleFactor: 1.0);
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: scale, boldText: false),
            child: child!,
          );
        },
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        debugShowCheckedModeBanner: false,
        title: 'ICRAVE',
        themeMode: controller.themeMode.value,
        theme: lightTheme(context),
        darkTheme: darkTheme(context),
        getPages: CravePages.cravePages,
        navigatorKey: NavigationService().navigatorKey,
        home: SplashScreen(),
      ),
    );
  }
}
