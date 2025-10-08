import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/my_account_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/notification_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/safety_tips_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/search_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/incognito_mode_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/help_center_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AppSettingScreen extends StatefulWidget {
  const AppSettingScreen({super.key});

  @override
  State<AppSettingScreen> createState() => _AppSettingScreenState();
}

class _AppSettingScreenState extends State<AppSettingScreen> {
  final AuthController authController = Get.find<AuthController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Settings"),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "App Settings",
                style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Color.fromRGBO(211, 47, 47, 1)),
              ),
              SizedBox(
                height: 11.h,
              ),
              Container(
                //padding: EdgeInsets.only(top: 16.h, left: 12.w,right: 12.w ),
                color: Color.fromRGBO(243, 243, 243, 1),
                // height: 233.h,
                child: Column(
                  children: [
                    optionWidget(
                        PhosphorIcons.userCircle(), "My Account Settings",
                        onTap: () {
                      Get.to(MyAccountSettings());
                    }),
                    SizedBox(
                      height: 8.h,
                    ),
                    optionWidget(
                        PhosphorIcons.listMagnifyingGlass(), "Search Settings",
                        onTap: () {
                      Get.to(SearchSettings());
                    }),
                    SizedBox(
                      height: 8.h,
                    ),
                    optionWidget(
                        PhosphorIcons.bellSimpleZ(), "Notifications Settings",
                        onTap: () {
                      Get.to(NotificationSettings());
                    }),
                    SizedBox(
                      height: 8.h,
                    ),
                    optionWidget(PhosphorIcons.lockKey(), "Incognito Mode",
                        onTap: () {
                      Get.to(IncognitoModeSettings());
                    }),
                    SizedBox(
                      height: 8.h,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 19.h,
              ),
              Text(
                "Support",
                style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Color.fromRGBO(211, 47, 47, 1)),
              ),
              SizedBox(
                height: 11.h,
              ),
              Container(
                //padding: EdgeInsets.only(top: 16.h, left: 12.w,right: 12.w ),
                color: Color.fromRGBO(243, 243, 243, 1),
                // height: 104.h,
                child: Column(
                  children: [
                    optionWidget(PhosphorIcons.shieldCheck(), "Safety Tips",
                        onTap: () {
                      Get.to(SafetyTipsPage(
                        title: 'Safety Tips',
                      ));
                    }),
                    SizedBox(
                      height: 8.h,
                    ),
                    optionWidget(PhosphorIcons.siren(), "Help Center",
                        onTap: () {
                      Get.to(HelpCenterScreen());
                    }),
                    SizedBox(
                      height: 8.h,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 19.h,
              ),
              Text(
                "Legal Information",
                style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Color.fromRGBO(211, 47, 47, 1)),
              ),
              SizedBox(
                height: 11.h,
              ),
              Container(
                //padding: EdgeInsets.only(top: 16.h, left: 12.w,right: 12.w ),
                color: Color.fromRGBO(243, 243, 243, 1),
                // height: 104.h,
                child: Column(
                  children: [
                    optionWidget(PhosphorIcons.detective(), "Privacy Policy"),
                    SizedBox(
                      height: 8.h,
                    ),
                    optionWidget(
                        PhosphorIcons.fileLock(), "Terms and Conditions",
                        onTap: () {
                      Get.to(SafetyTipsPage(
                        title: 'Terms and Conditions',
                      ));
                    }),
                    SizedBox(
                      height: 8.h,
                    ),
                    optionWidget(PhosphorIcons.lockKey(), "Compliance",
                        onTap: () {
                      Get.to(SafetyTipsPage(
                        title: 'Compliance',
                      ));
                    }),
                    SizedBox(
                      height: 8.h,
                    ),
                    optionWidget(PhosphorIcons.certificate(), "Licences"),
                    SizedBox(
                      height: 8.h,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 92.h,
              ),
              redOutlinedButton("Log Out", () {
                authController.logOut();
              }),
              SizedBox(
                height: 165.h,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget optionWidget(PhosphorIconData icon, String title,
      {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20.sp,
              color: Colors.red,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14.sp,
              color: Colors.red.shade700,
            ),
          ],
        ),
      ),
    );
  }
}

Widget redOutlinedButton(String text, VoidCallback onTap) {
  return SizedBox(
    width: double.infinity,
    height: 40.h,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: Colors.red),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5.r),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.red,
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
  );
}
