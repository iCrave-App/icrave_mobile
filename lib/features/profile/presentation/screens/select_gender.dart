import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class SelectGender extends StatelessWidget {
  const SelectGender({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromRGBO(253, 247, 243, 1),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 64.h,
            ),
            GestureDetector(
              onTap: () {
                Get.back();
              },
              child: Container(
                height: 40,
                width: 40,
                child: Icon(
                  PhosphorIcons.arrowLeft(),
                  size: 20.sp,
                  color: Colors.red,
                ),
              ),
            ),
            SizedBox(
              height: 12.h,
            ),
            Text(
              "What is your Gender?",
              style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(
              height: 6.h,
            ),
            Text(
              "So we can tailor your experience",
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
            ),
            SizedBox(
              height: 64.h,
            ),
            genderWidget("Man", PhosphorIcons.genderMale(), () {}),
            SizedBox(
              height: 16.h,
            ),
            genderWidget("Woman", PhosphorIcons.genderFemale(), () {})
          ],
        ),
      ),
    );
  }

  Widget genderWidget(String title, PhosphorIconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Color.fromRGBO(240, 234, 232,1),
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 20.sp,
                  color: Color.fromRGBO(211, 47, 47, 1),
                ),
                SizedBox(width: 8.w),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
