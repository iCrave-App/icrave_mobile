import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/controllers/blind_date_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';

import '../../../../utils/constants/crave_colors.dart';
import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/widgets/app_button.dart';
import 'matches_screen.dart';

class BlindDateWaiting extends StatefulWidget {
  static const String path = "/blinddatewaiting";
  const BlindDateWaiting({super.key});

  @override
  State<BlindDateWaiting> createState() => _BlindDateWaitingState();
}

class _BlindDateWaitingState extends State<BlindDateWaiting>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();
  @override
  void initState() {
    super.initState();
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
                  "${CraveConstants.baseImg}/date_awaits.png",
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
                  0.0,
                  0.12,
                  0.67,
                  0.25,
                  1.0,
                ],
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  Color.fromRGBO(22, 22, 22, 0.1),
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
                  Image.asset(
                    "${CraveConstants.baseImg}/blinddate2.png",
                    width: 268.w,

                    // height: 149.h,
                    // fit: BoxFit.cover,/
                  ),
                  // SizedBox(height: 12.h),
                  Text(
                    "Your Blind Date Awaits.",
                    style: CraveTextStyles.body3(context).copyWith(
                      color: Color(0xFFD32F2F),
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.none,
                      fontSize: 24,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    "You've been matched, Get ready to connect. Click Next to select your perfect date.",
                    style: CraveTextStyles.body3(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                      decoration: TextDecoration.none,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 60.h),
                  CraveButton(
                    onPressed: () async {
                      await blindDateCtrl.movetoMatches();
                      // NavigationService().push(page: MatchesScreen.path);
                    },
                    text: "Okay",
                  ),
                  SizedBox(height: 120.h),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
