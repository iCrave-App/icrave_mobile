import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget phoneNumberField() {

  return Container(
    height: 40.h,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8.r),
    
    ),
    child: Row(
      children: [
        // Flag + Code
        Container(
          height: 40.h,
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: Color.fromRGBO(22, 22, 22, 0.1),
            borderRadius: BorderRadius.circular(4.r),
          ),
          child: Row(
            children: [
              const Text(
                "🇳🇬",
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(width: 6.w),
              Text(
                "+234",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),

        SizedBox(width: 12.w),

        // Text Field
        Expanded(
          child: Container(
            height: 40.h,
            decoration: BoxDecoration(
              color: Color.fromRGBO(22, 22, 22, 0.05),
              borderRadius: BorderRadius.circular(4.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            
            child: TextField(
              // controller:
              keyboardType: TextInputType.phone,
              style: TextStyle(color: Colors.black, fontSize: 14.sp),
              decoration: InputDecoration(
                hintText: "Enter Mobile Number",
                hintStyle: TextStyle(color: Colors.black, fontSize: 14.sp),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
