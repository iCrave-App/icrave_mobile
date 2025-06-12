import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class RelationshipGoals extends StatelessWidget {
  const RelationshipGoals({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromRGBO(253, 247, 243,1),
      body: SingleChildScrollView(
        child: Padding(
          padding:  EdgeInsets.symmetric(horizontal:20.w ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 64.h,),
              GestureDetector(
                onTap: (){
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
          
              SizedBox(height: 12.h,),
              Text("What's your heart craving for?", style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w600
              ),),
              SizedBox(height: 6.h,),
              Text("There's something for every cravings", style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400
              ),),
          
              SizedBox(height: 62.h,),
          
              RelationshipGoalsOption("Long Lasting Craving", "assets/images/heartlock.png", (){}),
              SizedBox(height: 16.h,),
              RelationshipGoalsOption("Long-term but still open to short", "assets/images/heart.png", (){}),
              SizedBox(height: 16.h,),
              RelationshipGoalsOption("Fun Fling Craving", "assets/images/fun_fling.png", (){}),
              SizedBox(height: 16.h,),
              RelationshipGoalsOption("Short-term but still open to Long", "assets/images/love_handshake.png", (){}),
              SizedBox(height: 16.h,),
              RelationshipGoalsOption("New Friends", "assets/images/new_friends.png", (){}),
              SizedBox(height: 16.h,),
              RelationshipGoalsOption("Free Styling", "assets/images/free_styling.png", (){}),
              SizedBox(height: 16.h,),
          
          
          
            ],
          ),
        ),
      ),
    );
  }
}

Widget RelationshipGoalsOption(
     String title, String imageAssetPath, VoidCallback onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Color.fromRGBO(22, 22, 22, 0.05),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(
                imageAssetPath,
                height: 32.h,
                width: 32.w,
                //color: Color.fromRGBO(211, 47, 47, 1),
              ),
              SizedBox(width: 32.w),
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
