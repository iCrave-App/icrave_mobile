import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// Placeholder Colors & Constants (Replace with your actual CraveColors & CraveTextStyles)
class CraveColors {
  static const Color white = Colors.white;
  static const Color dark_red = Colors.red;
  static const Color reddish_orange = Colors.orangeAccent;
}

class CraveTextStyles {
  static TextStyle title1(BuildContext context) {
    return TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold);
  }

  static TextStyle body1(BuildContext context) {
    return TextStyle(fontSize: 16.sp);
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final List<String> profileImages = [
    'assets/images/profile1.jpg',
    'assets/images/profile2.jpg',
    'assets/images/profile3.jpg',
  ];

  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Center(
        child: Column(
          children: [
            // Profile Card
            Expanded(
              flex: 3, // Gives more space for profile card
              child: Container(
                decoration: BoxDecoration(
                  color: CraveColors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(70),
                    bottomRight: Radius.circular(70),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 28.h),
                  child: Column(
                    children: [
                      Spacer(),

                      // Profile Picture with Completion Indicator
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          // Profile Picture
                          CircleAvatar(
                            radius: 90.r,
                            backgroundColor: Colors.white,
                            backgroundImage: AssetImage("assets/images/sampleImg.png"),
                          ),

                          // Completion Percentage Bar
                          Positioned(
                            bottom: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20.r),
                                gradient: const LinearGradient(
                                  colors: [CraveColors.reddish_orange, CraveColors.dark_red],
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

                      SizedBox(height: 16.h),

                      // Name & Age
                      Text(
                        "Debby Roy, 23",
                        style: CraveTextStyles.title1(context),
                      ),

                      SizedBox(height: 20.h),

                      // Action Buttons (Settings, Edit Profile, Add Media)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          iconOptions("Settings", PhosphorIcon(PhosphorIcons.gearFine(PhosphorIconsStyle.light), size: 30), () {}),
                          iconOptions("Edit Profile", PhosphorIcon(PhosphorIcons.pencilSimple(PhosphorIconsStyle.light), size: 30), () {}),
                          iconOptions("Add Media", PhosphorIcon(PhosphorIcons.camera(PhosphorIconsStyle.fill), color: CraveColors.white, size: 30), () {}, isFilled: true),
                        ],
                      ),

                      Spacer(),
                    ],
                  ),
                ),
              ),
            ),

            // Crave Premium Section
            Expanded(
              flex: 1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Crave Premium",
                    style: CraveTextStyles.title1(context).copyWith(color: Colors.black),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    "Level up every action you take on Tinder",
                    style: CraveTextStyles.body1(context),
                  ),
                  SizedBox(height: 20.h),

                  // Upgrade Button
                  SizedBox(
                    width: 200.w,
                    child: CraveButton(
                      onPressed: () {},
                      text: "Upgrade Now",
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget for action icons
  Widget iconOptions(String name, Widget icon, VoidCallback onTap, {bool isFilled = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60.w,
            height: 60.w,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isFilled ? CraveColors.dark_red : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: isFilled ? Colors.transparent : Colors.grey, width: 1),
            ),
            child: icon,
          ),
          SizedBox(height: 8.h),
          Text(
            name,
            style: CraveTextStyles.body1(context),
          ),
        ],
      ),
    );
  }
}
