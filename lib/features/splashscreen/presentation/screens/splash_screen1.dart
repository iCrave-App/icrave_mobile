import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/controllers/splash_screen_controller.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen2.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

class SplashScreen1 extends StatefulWidget {
  static const String path = "/splashScreen1";

  const SplashScreen1({super.key});

  @override
  State<SplashScreen1> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen1> {

 SplashScreenController splashCtrl= Get.find<SplashScreenController>();


  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScopeNode currentFocus = FocusScope.of(context);
      if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
        currentFocus.focusedChild!.unfocus();
      }
    });

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: [SystemUiOverlay.bottom]);

    splashCtrl.loadSecondSplash();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {


    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const AssetImage(
                '${CraveConstants.baseImg}/icrave_bg_img.jpeg',
              ), // Path to your image
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                CraveColors.white.withOpacity(
                    0.97), // Adjust the 0.5 for more or less transparency
                BlendMode.srcOver,
              ), // Makes the image cover the entire container
            ),
          ),
          child: Center(
            child: Image.asset(
              "${CraveConstants.baseImg}/app_icon_red.png",
              width: 190.w,
              height: 190.h,
            ),
          ),
        ),
      ),
    );
  }
}
