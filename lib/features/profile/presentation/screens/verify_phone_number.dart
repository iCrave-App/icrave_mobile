import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/phone_number_field.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class VerifyPhoneNumber extends StatelessWidget {
  const VerifyPhoneNumber({super.key});

  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Color.fromRGBO(251, 244, 242, 1),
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
                    padding: EdgeInsets.only(left: 24.w, top: 64.h, right: 24.w),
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
                        Text("Can we have your number?",
                            style: TextStyle(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.bold)),
                        SizedBox(height: 6.h),
                        Text(
                            "To verify your identity, we'll send a confirmation code to your mobile number. Enter it below.",
                            style: TextStyle(
                                fontSize: 14.sp,
                                color: const Color.fromRGBO(22, 22, 22, 1),
                                fontWeight: FontWeight.w400)),
                        SizedBox(height: 48.h),
                         phoneNumberField(),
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

Widget nextButton(VoidCallback onTap) {
  return Container(
    //width: 144.w,
    //height: double.infinity,
    //color: const Color.fromRGBO(243, 243, 243, 1),
    alignment: Alignment.center,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        //width: 96.w,
        height: 40.h, // Fixed height of the button container
        decoration: BoxDecoration(
          gradient: const LinearGradient(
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
            "Next",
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
