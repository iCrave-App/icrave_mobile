import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';

class MyLocation extends StatelessWidget {
  static const String path="/mylocation";
  const MyLocation({super.key});

  @override
  Widget build(BuildContext context) {

    OnboardingController authCtrl= Get.find<OnboardingController>();

    return Scaffold(
      appBar:  OnboardingAppBar(
        height: 220.h,
        hasBackButton: true,
        headerText: "Pin your spot to find what's nearby",
        subText:
        "Set your location so we can connect you with rooms and cravers nearby. And don't worry—your exact location stays our little secret",
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              child: Image.asset("${CraveConstants.baseImg}/map_marker.png",width: 233.w, height: 233.h,),
            ),
            CraveButton(onPressed: (){
              authCtrl.getLocation();
            }, text: "Allow"),

          ],
        ),
      ),
    );
  }
}
