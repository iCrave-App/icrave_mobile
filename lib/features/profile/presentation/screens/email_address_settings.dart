import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/phone_number_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/verify_email.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../auth/data/user_data.dart';

class EmailAddressSettings extends StatelessWidget {
  const EmailAddressSettings({super.key});

  @override
  Widget build(BuildContext context) {
    bool verified = true;

    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Email Address Settings"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          children: [
            SizedBox(
              height: 48.h,
            ),
            fieldContainer(verified),
            SizedBox(
              height: 48.h,
            ),
            // updateButton(verified)
          ],
        ),
      ),
    );
  }

  Widget fieldContainer(bool verified) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 16.h, 30.w, 16.h),
      color: Color.fromRGBO(243, 243, 243, 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          fieldTitle(),
          verified ? verifiedStatus() : notVerifiedStatus()
        ],
      ),
    );
  }

  Widget fieldTitle() {
      UserData userData = Get.find<UserData>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Email Address",
          style: TextStyle(fontWeight: FontWeight.w400, fontSize: 14.sp),
        ),
        SizedBox(
          height: 8.h,
        ),
        Text(
          "${userData.email}",
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14.sp),
        ),
      ],
    );
  }

  Widget status(String statusText, PhosphorIconData icon, bool status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: status ? Color.fromRGBO(211, 47, 47, 1) : Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              color: status ? Colors.white : Color.fromRGBO(211, 47, 47, 1),
              size: 12),
          SizedBox(width: 4),
          Text(
            statusText,
            style: TextStyle(
                fontSize: 10.sp,
                color: status ? Colors.white : Color.fromRGBO(211, 47, 47, 1)),
          ),
        ],
      ),
    );
  }

  Widget updateButton(bool verified) {
    return Container(
      //width: 144.w,
      //height: double.infinity,
      color: const Color.fromRGBO(243, 243, 243, 1),
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: () {
          Get.to(VerifyEmail());
        },
        child: Container(
          //width: 96.w,
          height: 40.h, // Fixed height of the button container
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromRGBO(211, 47, 47, 1),
                Color.fromRGBO(138, 0, 0, 1)
              ], // Your gradient colors
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Center(
            child: Text(
              verified ? "Update Email Address" : "Verify Email Address",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
