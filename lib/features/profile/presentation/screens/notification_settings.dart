import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/email_notification_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/push_notification_settings.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class NotificationSettings extends StatelessWidget {
  const NotificationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Notification Settings"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          children: [
            SizedBox(
              height: 48.h,
            ),
            notificationSettingsField("Email", PhosphorIcons.caretRight(), (){
              Get.to(EmailNotificationSettings());
            }),
            SizedBox(
              height: 12.h,
            ),
            notificationSettingsField(
                "Push Notifications", PhosphorIcons.caretRight(),(){
                  Get.to(PushNotificationSettings());
                }),
          ],
        ),
      ),
    );
  }

  Widget notificationSettingsField(String fieldTitle, PhosphorIconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap ,
      child: Container(
        color: Color.fromRGBO(243, 243, 243, 1),
        padding: EdgeInsets.fromLTRB(12.w, 16.h, 24.w, 16.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              fieldTitle,
              style: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 14.sp,
                color: Color.fromRGBO(22, 22, 22, 0.87),
              ),
            ),
            Icon(
              icon,
              size: 16.sp,
              color: Color.fromRGBO(211, 47, 47, 1),
            )
          ],
        ),
      ),
    );
  }
}
