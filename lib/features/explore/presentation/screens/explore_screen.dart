import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_screen.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/speed_date_roulette_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/home_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/explore_card.dart';
import 'package:icrave_mobile/features/explore/data/explore.dart';
import 'package:icrave_mobile/features/explore/presentation/screens/explore_matches_screen.dart';
import 'package:icrave_mobile/features/explore/presentation/screens/flash_cravings_feed_screen.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/subscription_access_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';

import '../../../blind_date/presentation/controllers/blind_date_controller.dart';

class ExploreScreen extends StatefulWidget {
  ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();
  final SubscriptionAccessService subscriptionAccessCtrl =
      Get.find<SubscriptionAccessService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CraveRoundedAppBar(
          headerText: "Dive In and Explore",
          subText: "Immerse yourself in new experiences and discoveries.",
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              flashCravingsCard(),
              SizedBox(height: 16.h),
              speedDateRouletteCard(),
              SizedBox(height: 20.h),
              Obx(
                () => subscriptionAccessCtrl.hasPaidAccess.value
                    ? Column(
                        children: [
                          blindDateOptions(20),
                          SizedBox(height: 25.h),
                          roomWidget(),
                          SizedBox(height: 20.h),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
              Text(
                "Goal-Driven Dating",
                style: CraveTextStyles.body2(context).copyWith(
                  fontWeight: FontWeight.w600,
                  //fontSize: 14.sp
                ),
              ),
              SizedBox(
                height: 4.h,
              ),
              Text("Find People with similar Relationship goals",
                  style: CraveTextStyles.caption2(context)
                      .copyWith(fontWeight: FontWeight.w400, fontSize: 12.sp)),
              SizedBox(
                height: 24.h,
              ),
              exploreOptions(),
            ],
          ),
        ));
  }

  roomWidget() {
    return SizedBox(
      height: 200.h,
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(
                Radius.circular(100),
              ),
            ),
            child: ClipRRect(
              borderRadius:
                  BorderRadius.circular(10), // Ensures rounded corners
              child: Image.asset(
                "${CraveConstants.baseImg}/room_bg.png",
                fit: BoxFit.cover,
                width: double.infinity,
                height: 200.h,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            top: 0,
            child: Padding(
              padding: const EdgeInsets.only(right: 27.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "The Room",
                    style: CraveTextStyles.title1(context).copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 20,
                        color: CraveColors.dark_red),
                  ),
                  SizedBox(
                    height: 6.h,
                  ),
                  Text(
                    "Where conversations flow and \nconnections grow.",
                    softWrap: true,
                    textAlign: TextAlign.right,
                    style: CraveTextStyles.caption1(context)
                        .copyWith(fontWeight: FontWeight.w400, fontSize: 14),
                  ),
                  SizedBox(
                    height: 23.h,
                  ),
                  SizedBox(
                      width: 90.w,
                      height: 30.h,
                      child: CraveButton(
                          onPressed: () {
                            NavigationService().push(page: RoomScreen.path);
                          },
                          text: "Join"))
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  exploreOptions() {
    return GridView(
      shrinkWrap: true, // Prevents unbounded height issues
      physics: NeverScrollableScrollPhysics(), // Disables independent scrolling
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 items per row (Total: 4)
        crossAxisSpacing: 10, // Horizontal spacing
        mainAxisSpacing: 10, // Vertical spacing
        childAspectRatio: 1, // Square-shaped items
      ),

      children: [
        ExploreCard(
          title: 'Short Term Partner',
          cravers: 10,
          asset: '${CraveConstants.baseImg}/hands_clapping.png',
          onTap: () {
            Get.to(ExploreMatchesScreen(
              goal: "st",
            ));
          },
          width: 150.w,
          height: 150.h,
        ),
        ExploreCard(
          title: 'Long Term Partner',
          cravers: 20,
          asset: '${CraveConstants.baseImg}/hands_with_heart.png',
          onTap: () {
            Get.to(ExploreMatchesScreen(
              goal: "lt",
            ));
          },
          width: 200.w,
          height: 150.h,
        ),
        ExploreCard(
          title: 'New Friends',
          cravers: 10,
          asset: '${CraveConstants.baseImg}/handshake.png',
          onTap: () {
            Get.to(ExploreMatchesScreen(
              goal: "Nw",
            ));
          },
          width: 200.w,
          height: 150.h,
        ),
        ExploreCard(
          width: 155.w,
          height: 128.h,
          title: 'Free Tonight',
          cravers: 30,
          asset: '${CraveConstants.baseImg}/moon.png',
          onTap: () {
            Get.to(ExploreMatchesScreen(
              goal: "Ft",
            ));
          },
        ),
      ],
    );
  }

  blindDateOptions(int cravers) {
    return GestureDetector(
      onTap: () {
        blindDateCtrl.blindDateNav();
        // NavigationService().push(page: BlindDateScreen.path);
      },
      child: Container(
        width: double.infinity,
        height: 136.h,
        padding: const EdgeInsets.only(top: 18.0, left: 18.0),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: CraveColors.dark_red.withOpacity(0.2),
              offset: const Offset(0, 4),
              blurRadius: 4,
              spreadRadius: 0,
            ),
          ],
          borderRadius: const BorderRadius.all(Radius.circular(10.0)),
        ),
        child: Stack(
            // clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Blind Date",
                    style: CraveTextStyles.caption1(context)
                        .copyWith(fontWeight: FontWeight.w600, fontSize: 14.sp),
                  ),
                  SizedBox(
                    height: 6.h,
                  ),
                  Row(
                    children: [
                      SvgPicture.asset(
                        "${CraveConstants.baseSvg}/users.svg",
                        width: 16.w,
                        height: 16.h,
                      ),
                      SizedBox(
                        width: 4.w,
                      ),
                      Text(
                        "$cravers Cravers",
                        style: CraveTextStyles.caption1(context).copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Positioned(
                right: 0,
                bottom: -14,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.0),
                  child: Image.asset(
                    "${CraveConstants.baseImg}/blindDate.png",
                    width: 218.w, // Make sure width is constrained here
                    height: 149.h, // Same for height
                    fit: BoxFit.contain, // This should prevent overflow
                  ),
                ),
              ),
            ]),
      ),
    );
  }

  Widget flashCravingsCard() {
    return GestureDetector(
      onTap: () => NavigationService().push(page: FlashCravingsFeedScreen.path),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A101C), Color(0xFF190B14)],
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: CraveColors.primaryColor.withOpacity(0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: CraveColors.primaryColor.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52.w,
              height: 52.h,
              decoration: BoxDecoration(
                color: CraveColors.primaryColor.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: CraveColors.primaryColor, width: 1.5),
              ),
              child: const Center(
                child: Text("🔥", style: TextStyle(fontSize: 26)),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "Flash Cravings",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF2A54),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          "24H",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "Spontaneous real-world meetups happening now. Post what you crave or join!",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.sp,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16.sp),
          ],
        ),
      ),
    );
  }

  Widget speedDateRouletteCard() {
    return GestureDetector(
      onTap: () => NavigationService().push(page: SpeedDateRouletteScreen.path),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E0E2B), Color(0xFF12081B)],
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFF9D4EDD).withOpacity(0.6),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9D4EDD).withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52.w,
              height: 52.h,
              decoration: BoxDecoration(
                color: const Color(0xFF9D4EDD).withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF9D4EDD), width: 1.5),
              ),
              child: const Center(
                child: Text("⚡", style: TextStyle(fontSize: 26)),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "Speed Date Roulette",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF9D4EDD),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          "VOICE",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "3-Min Anonymous Voice Match. Synced icebreakers & mutual reveal!",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.sp,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16.sp),
          ],
        ),
      ),
    );
  }
}
