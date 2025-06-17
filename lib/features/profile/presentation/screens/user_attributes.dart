import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/chips.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class Preference extends StatelessWidget {

final String title;
final String subTItle;
final List<String> chipData;

  const Preference({super.key, required this.title, required this.subTItle, required this.chipData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromRGBO(253, 247, 243, 1),
      body: SingleChildScrollView(
        child: Padding(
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
                title,
                style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w600),
              ),
              SizedBox(
                height: 6.h,
              ),
              Text(
                subTItle,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
              ),
              SizedBox(
                height: 24.h,
              ),
              customSearchBar(),
              SizedBox(height: 24.h,),
              ChipSelectorWidget(
                chipLabels: chipData,
              ),
              SizedBox(height: 60.h,)
            ],
          ),
        ),
      ),
    );
  }
}


Widget customSearchBar() {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 12.w,vertical: 16.h),
    
    decoration: BoxDecoration(
      color: Color.fromRGBO(250, 235, 233,1),
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: Container(
      height: 32.h,
       padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              style: TextStyle(fontSize: 14.sp),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Search',
                hintStyle: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w400,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.all(6.r),
            // decoration: BoxDecoration(
            //   shape: BoxShape.circle,
            //   border: Border.all(color: Colors.red),
            // ),
            child: Icon(
            PhosphorIconsFill.magnifyingGlass,
              size: 20.sp,
              color: Colors.red,
            ),
          ),
        ],
      ),
    ),
  );
}
