import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/main_login.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/controllers/splash_screen_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

class SplashScreen2 extends StatefulWidget {
  static const String path = "/splashScreen2";

  const SplashScreen2({super.key});

  @override
  State<SplashScreen2> createState() => _SplashScreen2State();
}

class _SplashScreen2State extends State<SplashScreen2> {
  SplashScreenController splashScreenCtrl= Get.find<SplashScreenController>();

  @override
  void initState() {
    super.initState();
    splashScreenCtrl.goToNextScreen();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
          body: Stack(
        children: [
          // Container for the background image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image:
                    AssetImage('${CraveConstants.baseImg}/icrave_bg_img.jpeg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Container for the gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  CraveColors.reddish_orange.withOpacity(0.96),
                  CraveColors.dark_red.withOpacity(0.96),
                ],
              ),
            ),
          ),
          // Child widget on top of everything
          Center(
            child: Container(
              width: 200.w,
              height: 64.h,
              child: Image.asset(
                "${CraveConstants.baseImg}/app_icon_white.png",
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      )),
    );
  }
}
