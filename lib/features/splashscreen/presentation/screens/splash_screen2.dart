import 'package:flutter/material.dart';
import 'package:icrave_mobile/core/constants/app_colors.dart';
import 'package:icrave_mobile/core/constants/app_constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SplashScreen2 extends StatelessWidget {
  const SplashScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(

        decoration: BoxDecoration(
          image: const DecorationImage(
            image: AssetImage('${AppAssets.baseImg}/icrave_bg_img.jpeg'), // Path to your image
            fit: BoxFit.cover, // Makes the image cover the entire container
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.reddish_orange.withOpacity(0.95), // #E26310F2 at 95% opacity
              AppColors.dark_red.withOpacity(0.95), // #990000F2 at 95% opacity
            ],
          ),

        ),
        child: Center(
            child: Container(
              width: 171.w,
              height: 64.h,
              child: Image.asset(
                        "${AppAssets.baseImg}/app_icon_white.png",
                        fit: BoxFit.cover,
                      ),
            )),
      ),
    );
  }
}
