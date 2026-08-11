import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/email_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';

class WelcomeIntro extends StatelessWidget {
  static const String path = "/welcomeintro";

  const WelcomeIntro({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CraveColors.black,
      body: Stack(
        children: [
          Image.asset(
            "${CraveConstants.baseImg}/room_bg.png",
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            alignment: Alignment.centerLeft,
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0001, 0.2768, 0.4304, 0.6388, 0.7921],
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  Color.fromRGBO(22, 22, 22, 0.8),
                  Color(0xFF161616),
                  Color(0xFF161616),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Welcome to The Room",
                    style: CraveTextStyles.body3(context).copyWith(
                      color: CraveColors.white,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.none,
                      fontSize: 24.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    "iCrave is where live audio rooms bring people together — "
                    "jump into a conversation, meet new people, and vibe with "
                    "the community. Dating and Blind Date are here too, "
                    "whenever you feel like exploring them.",
                    style: CraveTextStyles.body3(context).copyWith(
                      color: CraveColors.pinkColor,
                      fontWeight: FontWeight.w400,
                      decoration: TextDecoration.none,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 60.h),
                  CraveButton(
                    onPressed: () {
                      NavigationService().push(page: EmailScreen.path);
                    },
                    text: "Get Started",
                  ),
                  SizedBox(height: 50.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
