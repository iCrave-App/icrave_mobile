import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/email_screen.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/otp_modal.dart';

class OtpScreen extends StatefulWidget {
  static const String path = "/otpscreen";

  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpState();
}

class _OtpState extends State<OtpScreen> {
  @override
  Widget build(BuildContext context) {
    AuthController authCtrl = Get.find<AuthController>();

    return Scaffold(
      appBar: OnboardingAppBar(
        hasBackButton: true,
        headerText: "6-Digit Code",
        subText:
            "Code sent to +234${authCtrl.phoneController.text}. Please enter it below",
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OtpModal(
              controller: authCtrl.otpController,
              pinlength: 6,
              fieldAlignment: MainAxisAlignment.start,
              errorMessage: authCtrl.otpError.value,
              onChanged: (text) {
                if (text.length == 6) {
                  authCtrl.otpValidation();
                }
              },
              /*
              onSubmit: (text) {
                authCtrl.otpValidation();
              },
               */
            ),
            SizedBox(
              height: 18.h,
            ),
            Text(
              "No Code Received?",
              style: CraveTextStyles.body2(context).copyWith(
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
