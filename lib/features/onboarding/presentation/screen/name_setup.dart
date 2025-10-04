import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/text_button.dart';

class NameSetup extends StatefulWidget {
  static const String path = "/nameSetup";

  const NameSetup({super.key});

  @override
  State<NameSetup> createState() => _NameSetupState();
}

class _NameSetupState extends State<NameSetup> {
   OnboardingController authCtrl = Get.find<OnboardingController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("${CraveConstants.baseImg}/fbh.png"),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                      width: 64.w,
                      height: 64.h,
                      "${CraveConstants.baseImg}/love_circled.png"),
                  SizedBox(
                    width: 10.w,
                  ),
                  Text(
                    "Hello,",
                    style: CraveTextStyles.title2(context)
                        .copyWith(
                        fontWeight: FontWeight.w500
                    ),
                  ),
                  SizedBox(
                    width: 3.w,
                  ),
                  Text(
                    truncateWithEllipsis(authCtrl.firstnameController.text, 5),
                    style: CraveTextStyles.title2(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: CraveColors.red
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 8.h,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28.0),
                child: Text(
                  "The adventure begins! Let's set up your profile first, and then the possibilities are endless",
                  style: CraveTextStyles.caption1(context).copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                  softWrap: true,
                ),
              ),
              SizedBox(
                height: 64.h,
              ),
              CraveButton(onPressed: ()=> authCtrl.goToBirthday() , text: "Let's make it happen!"),
              SizedBox(
                height: 4.h,
              ),
              CraveTextButton(onPressed:()=> authCtrl.goToFirstName() , text: "Edit Name",)
            ],
          ),
        ),
      ),
    );
  }
}
