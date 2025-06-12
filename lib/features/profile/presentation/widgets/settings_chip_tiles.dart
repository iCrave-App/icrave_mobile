import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/user_attributes.dart';

Widget settingsChipTiles(
    String title, List<String> interests, VoidCallback onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 8.h),
        Align(
          // alignment: Alignment.centerLeft,
          child: Container(
            padding: EdgeInsets.symmetric(
                vertical: 16.h, horizontal: 24.w), // reduced side padding
            decoration: BoxDecoration(
              color: Color.fromRGBO(243, 243, 243, 1),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Wrap(
              spacing: 4.w,
              runSpacing: 8.h,
              children: interests.map((label) {
                return Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    ),
  );
}
