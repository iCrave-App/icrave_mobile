import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/controllers/blind_date_controller.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_form.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/speed_date_matching_screen.dart';
import 'package:icrave_mobile/features/onboarding/presentation/utils.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/gender_icon_container.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onbaording_option.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_enums.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/render_crave_chips.dart';
import 'package:icrave_mobile/utils/widgets/text_button.dart';
import 'package:icrave_mobile/utils/widgets/tooltip_painter.dart';

import '../../../auth/data/user_data.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';

class BlindDateScreen extends StatefulWidget {
  static const String path = "/blinddatescreen";

  const BlindDateScreen({super.key});
  
  @override
  State<BlindDateScreen> createState() => _BlindDateScreenState();
}

class _BlindDateScreenState extends State<BlindDateScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();
  UserData userData = UserData.empty();

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<UserData>()) {
      userData = Get.find<UserData>();
    }
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..forward();

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  
    return Scaffold(
      backgroundColor: CraveColors.black,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Image.asset(
                  "${CraveConstants.baseImg}/blind_bg.jpeg",
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [
                  0.0001,
                  0.2768,
                  0.4304,
                  0.6388,
                  0.7921,
                ],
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
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  header(),
                  SizedBox(height: 12.h),
                  Text(
                    "Step into the unknown and embrace the excitement of meeting someone new! Whether it's sparks at first sight or a fun new connection, let curiosity lead the way.",
                    style: CraveTextStyles.body3(context).copyWith(
                      color: CraveColors.pinkColor,
                      fontWeight: FontWeight.w400,
                      decoration: TextDecoration.none,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 100.h),
                   CraveButton(
                    onPressed: () async{
                    await  blindDateCtrl.gotoBlindDateForm(userData);
                    },
                    text: "Let Love Surprise You",
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    width: double.infinity,
                    height: 52.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.amber, Colors.redAccent],
                      ),
                      borderRadius: BorderRadius.circular(26.r),
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.to(() => const SpeedDateMatchingScreen());
                      },
                      icon: const Icon(Icons.bolt, color: Colors.white),
                      label: Text(
                        "Speed Video Dating",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  CraveTextButton(
                    onPressed: () {
                      if (Get.isRegistered<DashboardController>()) {
                        final dashCtrl = Get.find<DashboardController>();
                        dashCtrl.tabIndex.value = 0;
                        dashCtrl.dashBoardTabController.animateTo(0);
                      } else {
                        NavigationService().pop();
                      }
                    },
                    text: "No Thanks",
                  ),
                  SizedBox(height: 50.h),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

 
  Widget header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          "${CraveConstants.baseImg}/blinddate2.png",
          width: 57.w,
          height: 50.h,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 8.w),
        Text(
          "Blind Date",
          style: CraveTextStyles.title2(context).copyWith(
            color: CraveColors.white,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }
}
