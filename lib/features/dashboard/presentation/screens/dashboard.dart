import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/chat_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/home_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bottom_tab_bar.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/profile_screen.dart';

import 'package:icrave_mobile/features/rooms/presentation/widgets/live_pulse_floating_player.dart';
import '../../../../utils/constants/crave_colors.dart';
import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/widgets/app_button.dart';
import '../../../../utils/widgets/text_button.dart';

class DashboardScreen extends StatefulWidget {
  static const String path = "/dashboardScreen";

  DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardController dashboardCtrl = Get.put(DashboardController());

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PopScope(
          canPop: false,
          child: Scaffold(
            bottomNavigationBar: const BottomTabBar(),
            body: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              controller: dashboardCtrl.dashBoardTabController,
              children: <Widget>[
                const RoomScreen(),
                const HomeScreen(),
                const BlindDateScreen(),
                const ChatScreen(),
                const ProfileScreen()
              ],
            ),
          ),
        ),
        Positioned(
          left: 16.w,
          right: 16.w,
          bottom: 95.h,
          child: const LivePulseFloatingPlayer(),
        ),
        if (dashboardCtrl.isBlindMatched.value) showBlindMatched()
      ],
    );
  }

  showBlindMatched() {
    var size = MediaQuery.sizeOf(context);
    return Container(
        height: size.height,
        width: size.width,
        decoration: const BoxDecoration(
            image: DecorationImage(
                fit: BoxFit.cover,
                image: AssetImage(
                  "${CraveConstants.baseImg}/date_matched.png",
                ))),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                const SizedBox(height: 200),
                Container(
                    height: 200,
                    width: 200,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: Colors.white),
                    child: Container(
                      height: 198,
                      width: 198,
                      decoration: const BoxDecoration(
                          image: DecorationImage(
                              image: AssetImage(
                        "      ${CraveConstants.baseImg}/idris.png",
                      ))),
                    )),
                const SizedBox(height: 20),
                Text(
                  "Idris felt a spark with You.",
                  style: CraveTextStyles.body3(context).copyWith(
                    color: CraveColors.red,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.none,
                    fontSize: 20.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Text(
                  "View profile",
                  style: CraveTextStyles.body3(context).copyWith(
                    color: CraveColors.red,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.none,
                    fontSize: 16.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 60),
                Text(
                  "Idris Elba thinks you're something special. \nReady to say yes to a blind date?",
                  style: CraveTextStyles.body3(context).copyWith(
                    color: CraveColors.white,
                    fontWeight: FontWeight.w400,
                    decoration: TextDecoration.none,
                    fontSize: 16.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 60),
                CraveButton(
                  onPressed: () {},
                  text: "Yes, please",
                ),
                SizedBox(height: 12.h),
                CraveTextButton(
                  onPressed: () {
                    dashboardCtrl.isBlindMatched.value = false;
                  },
                  text: "No, not interested",
                ),
                SizedBox(height: 50.h),
              ],
            ),
          ),
        ));
  }

  Widget acceptMatch() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Material(
        child: Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14), color: Colors.white),
          child: Container(
            height: 198,
            width: 198,
            decoration: const BoxDecoration(
                image: DecorationImage(
                    image: AssetImage(
              "      ${CraveConstants.baseImg}/idris.png",
            ))),
          ),
        ),
      ),
    );
  }
}
