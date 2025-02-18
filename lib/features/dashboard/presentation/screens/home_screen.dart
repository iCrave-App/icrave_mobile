import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/matched_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/profile_info.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bio_container.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/home_options_container.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/gender_icon_container.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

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

            if (direction == CardSwiperDirection.right &&
                dashCtrl.profiles[currentIndex!]['like']) {
              NavigationService().push(page: MatchedScreen.path);
            }

            if (direction == CardSwiperDirection.top) {
              NavigationService().push(page: ProfileInfoScreen.path);
            }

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
               Row(
                children: [
                  SvgPicture.asset("${CraveConstants.baseSvg}/slide.svg"),
                  SizedBox(width: 16),
                  SvgPicture.asset("${CraveConstants.baseSvg}/noti.svg"),
                ],
              ),
            ],
          ),
        ),
        Positioned(bottom: 200, right: 14, child: options()),
      ],
    )
        // Bottom Actions
        );
  }

  Widget _buildProfileCard(Map<String, dynamic> profile) {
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
                RichText(
                  text: TextSpan(
                    text: "Charlie, ",
                    style: CraveTextStyles.body1(context).copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: Colors.white),
                    children: [
                      TextSpan(
                        text: "20",
                        style: CraveTextStyles.body1(context).copyWith(
                            fontWeight: FontWeight.w400,
                            fontSize: 20,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    BioContainer(
                      text: profile['distance']!,
                      asset: "${CraveConstants.baseSvg}/map.svg",
                    ),
                    SizedBox(width: 16),
                    BioContainer(
                      text: profile['location'],
                      asset: "${CraveConstants.baseSvg}/house.svg",
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  profile['bio']!,
                  style: CraveTextStyles.caption1(context)
                      .copyWith(color: Colors.white, fontSize: 10.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget options() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HomeOptionsContainer("${CraveConstants.baseSvg}/paperplanetilt.svg"),
        SizedBox(
          height: 3.h,
        ),
        HomeOptionsContainer("${CraveConstants.baseSvg}/x.svg"),
        SizedBox(
          height: 3.h,
        ),
        HomeOptionsContainer("${CraveConstants.baseSvg}/huge_fire.svg"),
        SizedBox(
          height: 3.h,
        ),
        HomeOptionsContainer("${CraveConstants.baseSvg}/heartsrt.svg"),
      ],
    );
  }
}
