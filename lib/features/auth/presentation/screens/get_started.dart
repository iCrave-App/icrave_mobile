import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/otp_screen.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/phone_field.dart';

class GetStarted extends StatefulWidget {
  static const String path = "/getstarted";
  const GetStarted({super.key});

  @override
  State<GetStarted> createState() => _GetStartedState();
}

class _GetStartedState extends State<GetStarted> {
  AuthController authCtrl = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const OnboardingAppBar(
        hasBackButton: true,
        headerText: "Let’s get Started",
        subText:
            "To verify your identity, we'll send a confirmation code to your mobile number. Enter it below.",
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            Obx(
              () => PhoneField(
                onChanged: authCtrl.clearPhoneError,
                controller: authCtrl.phoneController,
                errorMessage: authCtrl.phoneError.value,
              ),
            ),


            CraveButton(
                onPressed: () {
                  authCtrl.phoneValidation();
                },
                text: "Sign Up"),
          ],
        ),
      ),
    );
  }



}
