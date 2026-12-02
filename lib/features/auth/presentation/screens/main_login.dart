import 'dart:async';
import 'dart:io';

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
import 'package:url_launcher/url_launcher.dart';

class MainLogin extends StatefulWidget {
  static const String path = "/mainlogin";

  const MainLogin({super.key});

  @override
  State<MainLogin> createState() => _SplashScreen2State();
}

class _SplashScreen2State extends State<MainLogin> {

  AuthController authCtrl = Get.find<AuthController>();
  bool _agreeToEula = false;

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
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 24.h,
              width: 24.w,
              child: Checkbox(
                value: _agreeToEula,
                activeColor: CraveColors.vivid_red_orange,
                checkColor: Colors.white,
                side: const BorderSide(color: Colors.white, width: 1.5),
                onChanged: (val) {
                  setState(() {
                    _agreeToEula = val ?? false;
                  });
                },
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: RichText(
                text: TextSpan(
                  text: 'I agree to the ',
                  style: TextStyle(color: CraveColors.white, fontSize: 12.sp),
                  children: [
                    TextSpan(
                      text: 'EULA / Terms of Service',
                      style: TextStyle(
                        color: CraveColors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => _openUrl(CraveConstants.termsOfServiceUrl),
                    ),
                    TextSpan(
                      text: ' and confirm that posting objectionable content or abusive behavior is strictly prohibited.',
                      style: TextStyle(color: CraveColors.white, fontSize: 12.sp),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        LoginOptionButton(
          name: "Sign in with Mobile Number",
          assetName: "${CraveConstants.baseSvg}/phone_ic.svg",
          action: _agreeToEula
              ? () {
                  NavigationService().push(page: GetStarted.path);
                }
              : null,
        ),
        SizedBox(height: 12.h),
        LoginOptionButton(
          name: "Continue with Google",
          assetName: "${CraveConstants.baseSvg}/google_ic.svg",
          action: _agreeToEula
              ? () {
                  authCtrl.googleAuth();
                }
              : null,
        ),
        if (Platform.isIOS) ...[
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton.icon(
              onPressed: _agreeToEula
                  ? () {
                      authCtrl.appleAuth();
                    }
                  : null,
              icon: const Icon(Icons.apple, color: Colors.black, size: 22),
              label: Text(
                "Continue with Apple",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                disabledBackgroundColor: Colors.white.withOpacity(0.45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  termsConditions() {
    const linkStyle = TextStyle(
      color: CraveColors.white,
      decoration: TextDecoration.underline,
    );
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: 'By continuing, you agree to our ',
        style: const TextStyle(color: CraveColors.white, fontSize: 12),
        children: [
          TextSpan(
            text: 'Terms of Service',
            style: linkStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () => _openUrl(CraveConstants.termsOfServiceUrl),
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy Policy',
            style: linkStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () => _openUrl(CraveConstants.privacyPolicyUrl),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}
