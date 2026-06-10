import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/auth/presentation/widgets/login_option_button.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

class MainLogin extends StatefulWidget {
  static const String path = "/mainlogin";

  const MainLogin({super.key});

  @override
  State<MainLogin> createState() => _SplashScreen2State();
}

class _SplashScreen2State extends State<MainLogin> {

  AuthController authCtrl = Get.find<AuthController>();

  final List<String> _images = [
    '${CraveConstants.baseImg}/bg_1.png',
    '${CraveConstants.baseImg}/bg_2.png',
    '${CraveConstants.baseImg}/bg_3.png',
  ];
  RxInt _currentIndex = 0.obs;
  late Timer _timer;

  @override
  void initState() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
        _currentIndex.value = (_currentIndex.value + 1) % _images.length;
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {



    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          children: [
            // Image Background with AnimatedSwitcher for smooth transition
            Obx(() {
              return AnimatedSwitcher(
                duration: const Duration(seconds: 1), // Animation duration
                transitionBuilder: (Widget child, Animation<double> animation) {
                  // Custom slide transition
                  final offsetAnimation = Tween<Offset>(
                    begin: const Offset(1.0, 0.0), // Start from right
                    end: Offset.zero, // End at original position
                  ).animate(animation);

                  return FadeTransition(
                    //position: offsetAnimation,
                    opacity: animation,
                    child: child,
                  );
                },
                child: Container(
                  key: ValueKey<int>(_currentIndex.value), // Unique key for each image
                  decoration: BoxDecoration(// Add rounded corners
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3), // Subtle shadow
                        blurRadius: 10,
                        offset: Offset(0, 4), // Downward shadow
                      ),
                    ],
                    image: DecorationImage(
                      image: AssetImage(
                        _images[_currentIndex.value], // Reactive image path
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            }),


            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.2, 0.4, 0.7, 0.96, 1.0],
                  colors: [
                    CraveColors.vivid_red_orange.withOpacity(0.1),
                    CraveColors.vivid_red_orange.withOpacity(0.3),
                    CraveColors.deep_maroon.withOpacity(0.5),
                    CraveColors.dark_red2.withOpacity(0.9),
                    CraveColors.black.withOpacity(1),
                    CraveColors.black.withOpacity(1),
                  ],
                ),
              ),
            ),

            // Centered content
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 200.w,
                      height: 64.h,
                      child: Image.asset(
                        "${CraveConstants.baseImg}/app_icon_white.png",
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(height: 110.h),
                    setUpLoginOptions(),
                    SizedBox(height: 50.h),
                    termsConditions(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }

  setUpLoginOptions() {
    return Column(
      children: [
        // LoginOptionButton(
        //     name: "Sign in with Apple",
        //     assetName: "${CraveConstants.baseSvg}/apple_ic.svg",
        //     action: () {
        //       authCtrl.appleAuth();
        //     }),
        // SizedBox(height: 12.h),
        // LoginOptionButton(
        //     name: "Sign in with Google",
        //     assetName: "${CraveConstants.baseSvg}/google_ic.svg",
        //     action: () {
        //       authCtrl.googleAuth();
        //     }),
        // SizedBox(height: 12.h),
        LoginOptionButton(
            name: "Sign in with Mobile Number",
            assetName: "${CraveConstants.baseSvg}/phone_ic.svg",
            action: () {
              NavigationService().push(page: GetStarted.path);
            }),
      ],
    );
  }

  termsConditions() {
    return RichText(
      textAlign: TextAlign.start,
      text: TextSpan(
        text: 'Your privacy matters. Before signing in, please review our ',
        style: const TextStyle(color: CraveColors.white, fontSize: 12),
        children: [
          TextSpan(
            text: 'Terms and Conditions',
            style: const TextStyle(
              color: CraveColors.white,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                // Handle navigation to Terms and Conditions page
                print('Terms and Conditions clicked');
              },
          ),
          const TextSpan(text: ', '),
          TextSpan(
            text: 'Privacy Policy',
            style: const TextStyle(
              color: CraveColors.white,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                // Handle navigation to Privacy Policy page
                print('Privacy Policy clicked');
              },
          ),
          const TextSpan(text: ', and '),
          TextSpan(
            text: 'Cookies Policy',
            style: const TextStyle(
              color: CraveColors.white,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                // Handle navigation to Cookies Policy page
                print('Cookies Policy clicked');
              },
          ),
          const TextSpan(
            text: ' to understand how we protect your data.',
          ),
        ],
      ),
    );
  }
}
