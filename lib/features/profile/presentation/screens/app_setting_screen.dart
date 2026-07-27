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
import 'package:icrave_mobile/features/profile/presentation/screens/blocked_users_screen.dart';
import 'package:icrave_mobile/features/for_you/presentation/screens/adjust_preference_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AppSettingScreen extends StatefulWidget {
  const AppSettingScreen({super.key});

  @override
  State<AppSettingScreen> createState() => _AppSettingScreenState();
}

class _AppSettingScreenState extends State<AppSettingScreen> {
  final AuthController authController = Get.find<AuthController>();
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() {
          _appVersion = 'V${info.version}(${info.buildNumber})';
        });
      }
    });
  }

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
                        PhosphorIcons.slidersHorizontal(), "Discovery Preferences",
                        onTap: () {
                      Get.to(() => const AdjustPreferenceScreen());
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
                    optionWidget(PhosphorIcons.userMinus(), "Blocked Users",
                        onTap: () {
                      Get.to(() => const BlockedUsersScreen());
                    }),
                    SizedBox(
                      height: 8.h,
                    ),
                    optionWidget(PhosphorIcons.siren(), "Help Center",
                        onTap: () {
                      _showHelpCenterDialog(context);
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
                    optionWidget(PhosphorIcons.detective(), "Privacy Policy",
                        onTap: () {
                      Get.to(SafetyTipsPage(
                        title: 'Privacy Policy',
                      ));
                    }),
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
                    optionWidget(PhosphorIcons.certificate(), "Licences",
                        onTap: () {
                      Get.to(SafetyTipsPage(
                        title: 'Licences',
                      ));
                    }),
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
              SizedBox(height: 16.h),
              if (_appVersion.isNotEmpty)
                Center(
                  child: Text(
                    _appVersion,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              SizedBox(height: 149.h),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelpCenterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  PhosphorIcons.headset(),
                  size: 48.sp,
                  color: Colors.red,
                ),
                SizedBox(height: 16.h),
                Text(
                  "Help Center",
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  "We're here to help! Contact us through any of the following:",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 24.h),
                _contactItem(PhosphorIcons.envelope(), "Email", "support@icrave.com"),
                SizedBox(height: 16.h),
                _contactItem(PhosphorIcons.phone(), "Phone", "+1 (555) 123-4567"),
                SizedBox(height: 16.h),
                _contactItem(PhosphorIcons.mapPin(), "Address", "123 Love Street\nRomance City, RC 12345"),
                SizedBox(height: 24.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromRGBO(211, 47, 47, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                    child: Text(
                      "Close",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _contactItem(PhosphorIconData icon, String title, String info) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            size: 20.sp,
            color: Colors.red,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                info,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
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
