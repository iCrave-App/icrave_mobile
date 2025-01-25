import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/home_options_container.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/gender_icon_container.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DashboardController dashCtrl = Get.find<DashboardController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Stack(
      children: [
        CardSwiper(

          padding: EdgeInsets.zero,

          numberOfCardsDisplayed: 2,

          cardsCount: dashCtrl.profiles.length,
          cardBuilder: (context, index, percentThresholdX, percentThresholdY) {
            final profile = dashCtrl.profiles[index];
            return _buildProfileCard(profile);
          },
          onSwipe: (
            previousIndex,
            currentIndex,
            direction,
          ) {
            String action =
                direction == CardSwiperDirection.right ? 'Liked' : 'Nope';
            print("$action: ${dashCtrl.profiles[currentIndex!]['name']}");
            return true;
          },
          onEnd: () {
            print("No more profiles to swipe!");
          },
        ),
        Positioned(
          top: 40,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Image.asset(
                "${CraveConstants.baseImg}/app_logo_red.png",
                width: 72.w,
                height: 38.h,
              ),
           const   Row(
                children: [
                  Icon(Icons.settings, color: CraveColors.deep_maroon),
                  SizedBox(width: 16),
                  Icon(Icons.notifications, color: CraveColors.deep_maroon),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 200,
          right: 14,
          child: options()
        ),
      ],
    )
        // Bottom Actions

        );
  }

  Widget _buildProfileCard(Map<String, String> profile) {
    return Container(
      height: double.infinity,
      decoration: BoxDecoration(),
      //shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              "${CraveConstants.baseImg}${profile['image']!}",
              fit: BoxFit.cover,
            ),
          ),
          // Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.6),
                    Colors.transparent,
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),
          // Profile Info
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${profile['name']}, ${profile['age']}",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.withOpacity(0.3),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.location_pin, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(profile['distance']!, style: CraveTextStyles.caption1(context).copyWith(
                            color: Colors.white,
                            fontSize: 10.sp
                          ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: 16),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.withOpacity(0.3),
                      ),  child:   Row(children: [
                      Icon(Icons.home, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(profile['location']!, style: CraveTextStyles.caption1(context).copyWith(
                            color: Colors.white,
                            fontSize: 10.sp
                          )),
                    ],),
                    )

                  ],
                ),
                SizedBox(height: 8),
                Text(
                  profile['bio']!,
                   style: CraveTextStyles.caption1(context).copyWith(
                    color: Colors.white,
                    fontSize: 10.sp
                ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget options(){
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HomeOptionsContainer("${CraveConstants.baseSvg}/paperplanetilt.svg"),
        SizedBox(height: 3.h,),
        HomeOptionsContainer("${CraveConstants.baseSvg}/x.svg"),
        SizedBox(height: 3.h,),
        HomeOptionsContainer("${CraveConstants.baseSvg}/huge_fire.svg"),
        SizedBox(height: 3.h,),
        HomeOptionsContainer("${CraveConstants.baseSvg}/heartsrt.svg"),
    ],);
  }
}
