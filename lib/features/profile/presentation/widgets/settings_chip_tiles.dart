import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/user_attributes.dart';

Widget settingsChipTiles(
  String title,
  List<String> interests,
  VoidCallback onTap, {
  List<String>? selectedChips,
}) {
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
        SizedBox(
          width: double.infinity,
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: 16.h,
              horizontal: 24.w,
            ),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(243, 243, 243, 1),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: interests.map((label) {
                final isSelected = selectedChips?.contains(label) ?? false;
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color.fromRGBO(211, 47, 47, 1) : Colors.grey[300],
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: isSelected ? Colors.white : Colors.black,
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
