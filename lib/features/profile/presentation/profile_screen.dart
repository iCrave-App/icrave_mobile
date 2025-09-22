import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/app_setting_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/subscription_page.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_app_bar.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

import '../../blind_date/presentation/controllers/blind_date_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserData userData = Get.find<UserData>();
  EditProfileController editProfileCtrl = Get.find<EditProfileController>();

  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();

  
  @override
  void initState() {
    List<String> pictureUrls = userData.pictures.map((pic) => pic.url).toList();
    print(pictureUrls.length.toString());
    editProfileCtrl.loadImagesFromUrls(pictureUrls, editProfileCtrl.images);
    //editProfileCtrl.selectedChips.value = userData.interests;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveSettingsRoundedAppBar(
        "My Profile",
        subText: "Explore and Manage Your Personal Information",
      ),
      // backgroundColor: Colors.grey[200],
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(bottom: 30.h), // Optional bottom spacing
          child: Column(
            children: [
              // Profile Card
              Container(
                width: double.infinity,
                // decoration: BoxDecoration(
                //   color: CraveColors.white,
                //   boxShadow: [
                //     BoxShadow(
                //       color: Colors.black.withOpacity(0.3),
                //       blurRadius: 10,
                //       offset: Offset(0, 4),
                //     ),
                //   ],
                //   borderRadius: BorderRadius.only(
                //     bottomLeft: Radius.circular(70),
                //     bottomRight: Radius.circular(70),
                //   ),
                // ),
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 28.w, vertical: 28.h),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      // Profile Picture with Completion Indicator
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          CircleAvatar(
                            radius: 90.r,
                            backgroundColor: Colors.white,
                            backgroundImage: userData.pictures.isNotEmpty
                                ? CachedNetworkImageProvider(
                                    userData.pictures.first.url,
                                  )
                                : null,
                            child: userData.pictures.isNotEmpty
                                ? null
                                : Icon(
                                    Icons.person,
                                    size: 64.r,
                                    color: CraveColors.dark_red.withOpacity(0.6),
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20.r),
                                gradient: const LinearGradient(
                                  colors: [
                                    CraveColors.reddish_orange,
                                    CraveColors.dark_red
                                  ],
                                ),
                              ),
                              child: Text(
                                "90% Complete",
                                style: CraveTextStyles.body1(context).copyWith(
                                  color: CraveColors.white,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 24.h),

                      // Name & Age
                      // Text(
                      //   "${userData.firstName},",
                      //   style: CraveTextStyles.title1(context),
                      // ),

                      nameAge(userData.firstName, "20"),

                      SizedBox(height: 24.h),

                      Text(
                        "View Profile",
                        style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Color.fromRGBO(211, 47, 47, 1)),
                      ),

                      SizedBox(height: 24.h),

                      // Action Buttons
                      SizedBox(
                        width: 192.w,
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            iconOptions(
                              SvgPicture.asset(
                                'assets/svgs/settings_icon.svg',
                                height: 32.h,
                                width: 32.w,
                              ),
                              () {
                                Get.to(AppSettingScreen());
                              },
                            ),
                            iconOptions(
                              SvgPicture.asset(
                                'assets/svgs/edit.svg',
                                height: 32.h,
                                width: 32.w,
                              ),
                              () async {
                                // showLoading();
                                await editProfileCtrl
                                    .loadEditProfile(userData.gender);
                                // NavigationService().pop();
                                Get.to(EditProfileScreen());
                              },
                            ),
                            iconOptions(
                              SvgPicture.asset(
                                'assets/svgs/protected_icon.svg',
                                height: 32.h,
                                width: 32.w,
                              ),
                              () {},
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20.h),
              upgradePlan(() {
                Get.to(SubscriptionPage());
              }),

              SizedBox(height: 30.h),

              Text(
                "See all features",
                style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Color.fromRGBO(211, 47, 47, 1)),
              ),

              SizedBox(height: 12.h),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60.0),
                child: SizedBox(
                  // width: 192.w, // constrain the total width
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      GestureDetector(
                        onTap: () {
                          blindDateCtrl.blindDateNav();
                        },
                        child: extrasIcon('assets/images/blind_date_icon.png',
                            'Blind Date 0'),
                      ),
                      InkWell(
                        onTap: () {
                            NavigationService().push(page: RoomScreen.path);
                          },
                        child: extrasIcon(
                            'assets/images/the_room_icon.png', 'The Room 0'),
                      ),
                    ],
                  ),
                ),
              ),

              // Crave Premium Section
              // Column(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     Text(
              //       "Crave Premium",
              //       style: CraveTextStyles.title1(context)
              //           .copyWith(color: Colors.black),
              //     ),
              //     SizedBox(height: 3.h),
              //     Text(
              //       "Level up every action you take on ICRAVE",
              //       style: CraveTextStyles.b   ody1(context),
              //     ),
              //     SizedBox(height: 20.h),
              //     SizedBox(
              //       width: 200.w,
              //       child: CraveButton(
              //         onPressed: () {},
              //         text: "Upgrade Now",
              //       ),
              //     ),
              //   ],
              // ),

              SizedBox(height: 17.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget extrasIcon(
    String imagePath,
    String label,
  ) {
    return Card(
      elevation: 1,
      color: Color.fromRGBO(255, 255, 255, 1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: SizedBox(
        //width: 86.w,
        height: 77.h,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 62.w,
                height: 39.h,
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                label,
                style: TextStyle(fontSize: 12.sp),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget nameAge(String title, String age) {
    return SizedBox(
      width: 133.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            //mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$title, $age',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              SizedBox(width: 4.w),
              Icon(
                Icons.star, // You can use Icons.verified or a custom icon
                color: Colors.amber,
                size: 20.sp,
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'Joined 20th Jan. 2092',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: Colors.red.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget iconOptions(
    Widget icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              // color: isFilled ? CraveColors.dark_red : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: icon,
          ),
        ],
      ),
    );
  }
}

Widget upgradePlan(VoidCallback onTap,
    {String tierBackgroundImage = 'assets/images/upgrade_planbg.jpg',
    String tierTitle = 'Free Tier'}) {
  return GestureDetector(
    onTap: onTap,
    child: SizedBox(
      height: 120.h,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                      tierBackgroundImage), // Replace with actual asset
                  fit: BoxFit.cover,
                ),
                // borderRadius: BorderRadius.only(
                //   topLeft: Radius.circular(12),
                //   bottomLeft: Radius.circular(12),
                // ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    tierTitle,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Basic features, no cost',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.sp,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check,
                            color: Color.fromRGBO(211, 47, 47, 1), size: 12),
                        SizedBox(width: 4),
                        Text(
                          'Active',
                          style: TextStyle(
                              fontSize: 10.sp,
                              color: Color.fromRGBO(211, 47, 47, 1)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 144.w,
            height: double.infinity,
            color: const Color.fromRGBO(243, 243, 243, 1),
            alignment: Alignment.center,
            child: Container(
              width: 96.w,
              height: 30.h, // Fixed height of the button container
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.fromRGBO(211, 47, 47, 1),
                    Color.fromRGBO(138, 0, 0, 1)
                  ], // Your gradient colors
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                  child: Text(
                'Upgrade',
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white),
              )),
            ),
          ),
        ],
      ),
    ),
  );
}
