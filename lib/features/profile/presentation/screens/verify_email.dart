import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/verify_phone_number.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class VerifyEmail extends StatelessWidget {
  const VerifyEmail({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromRGBO(251, 244, 242,1),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Section
                    Padding(
                      padding:
                          EdgeInsets.only(left: 24.w, top: 64.h, right: 24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Get.back();
                            },
                            child: Icon(
                              PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold),
                              color: Colors.red,
                              size: 20.sp,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text("Email Address",
                              style: TextStyle(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: 6.h),
                          Text(
                              "Enter your Email Address. Don’t lose access to your account. Verify your email",
                              style: TextStyle(
                                  fontSize: 14.sp,
                                  color: const Color.fromRGBO(22, 22, 22, 1),
                                  fontWeight: FontWeight.w400)),
                          SizedBox(height: 48.h),
                          Container(
                            height: 40.h,
                            decoration: BoxDecoration(
                              color: Color.fromRGBO(22, 22, 22, 0.05),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            child: TextField(
                              keyboardType: TextInputType.emailAddress,
                              style: TextStyle(
                                  color: Colors.black, fontSize: 14.sp),
                              decoration: InputDecoration(
                                hintText: "Enter your Email Address",
                                hintStyle: TextStyle(
                                    color: Colors.grey, fontSize: 14.sp),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Bottom Section
                    Padding(
                      padding: EdgeInsets.all(24.w),
                      child: nextButton(() {
                        
                      }),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
