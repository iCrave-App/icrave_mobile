import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bio_container.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/home_options_container.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/non_lib_carousel.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/text_button.dart';

class ProfileInfoScreen extends StatefulWidget {
  static const String path = "/profileinfoscreen";

  PotentialMatch potentialMatch;

  ProfileInfoScreen({super.key, required this.potentialMatch});

  @override
  State<ProfileInfoScreen> createState() => _ProfileInfoScreenState();
}

class _ProfileInfoScreenState extends State<ProfileInfoScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveAppBar(
          hasBackButton: true,
          title:
              // "Meet ${user.name}"
              "Meet Sophia"),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Carousel Section
              ProfileCarouselSlider(
                carouselHeight: 400.h,
                imageUrls: <String>[
                  "${CraveConstants.baseImg}/profile1.jpeg",
                  "${CraveConstants.baseImg}/profile2.jpeg",
                  "${CraveConstants.baseImg}/profile3.jpeg"
                ].obs,
              ),
              SizedBox(height: 6.h),

              options(),

              SizedBox(height: 18.h),

              // User Information

              RichText(
                text: TextSpan(
                  text: "Charlie, ",
                  style: CraveTextStyles.body1(context).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  children: [
                    TextSpan(
                      text: "20",
                      style: CraveTextStyles.body1(context).copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 10.h),
              Text(
                // "${user.bio}",
                "Sunshine seeker, coffee snob, and dog mom. When I'm not working, "
                "you can find me trying out new restaurants or planning my next adventure. "
                "Looking for someone to share laughs and make memories with.",
                style: CraveTextStyles.caption1(context)
                    .copyWith(fontWeight: FontWeight.w400),
              ),
              SizedBox(height: 20.h),

              // Chips Row
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  BioContainer(
                    text: "14 km away",
                    asset: "${CraveConstants.baseSvg}/map.svg",
                    color: CraveColors.dark_red,
                    textColor: CraveColors.dark_red,
                    opacity: 0.05,
                  ),
                  SizedBox(
                    width: 8.w,
                  ),
                  BioContainer(
                    text: "Lives in Lagos",
                    asset: "${CraveConstants.baseSvg}/house.svg",
                    color: CraveColors.dark_red,
                    textColor: CraveColors.dark_red,
                    opacity: 0.05,
                  ),
                ],
              ),

               SizedBox(height: 40.h),

              Row(
                children: [
                  Expanded(
                    child:
                        Column(
                          children: [
                            CraveButton.withIcon(onPressed: (){}, text: "Share Charlie's Profile ", asset: "${CraveConstants.baseSvg}/sharefat.svg",),
                            SizedBox(height: 12.h),
                            CraveTextButton.withIcon(onPressed: (){}, text: "Block Charlie", asset: "${CraveConstants.baseSvg}/prohibiticon.svg",),
                            SizedBox(height: 12.h),
                            CraveTextButton.withIcon(onPressed: (){}, text: "Report Charlie", asset: "${CraveConstants.baseSvg}/flagicon.svg",),

                          ],
                        )
                  ),
                ],
              ),


          ]
          ),
        ),
      ),
    );
  }

  Widget options() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        HomeOptionsContainer(
          "${CraveConstants.baseSvg}/paperplanetilt.svg",
          opacity: 0.05,
          color: CraveColors.dark_red,
        ),
        SizedBox(
          width: 9.w,
        ),
        HomeOptionsContainer(
          "${CraveConstants.baseSvg}/x.svg",
          opacity: 0.05,
          color: CraveColors.dark_red,
        ),
        SizedBox(
          width: 9.w,
        ),
        HomeOptionsContainer("${CraveConstants.baseSvg}/huge_fire.svg",
            opacity: 0.05, color: CraveColors.dark_red),
        SizedBox(
          width: 9.w,
        ),
        HomeOptionsContainer("${CraveConstants.baseSvg}/heartsrt.svg",
            opacity: 0.05, color: CraveColors.dark_red),
      ],
    );
  }
}
