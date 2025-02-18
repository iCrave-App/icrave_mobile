import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/interest_type.dart';

import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';

class BirthdayScreen extends StatefulWidget {
  static const String path = "/birthdayscreen";

  const BirthdayScreen({super.key});

  @override
  State<BirthdayScreen> createState() => _BirthdayScreenState();
}

class _BirthdayScreenState extends State<BirthdayScreen> {
  @override
  Widget build(BuildContext context) {
    OnboardingController authCtrl = Get.find<OnboardingController>();

    return Scaffold(
      appBar: const OnboardingAppBar(
        hasBackButton: true,
        headerText: "Your Birthday",
        subText: "Your age is visible on your profile, but your birthdate remains confidential",
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  authCtrl.showBirthdayDatePicker();
                },
                child: Obx(
                  () => CraveTextField(
                    enabled: false,
                    hasButton: true,
                    controller: authCtrl.birthdayController,
                    keyboardType: TextInputType.datetime,
                    labelText: "Select your birthday",
                    errorMessage: authCtrl.birthdayError.value,
                    onChanged: authCtrl.clearBirthdayError,
                    autoValidateMode: AutovalidateMode.onUserInteraction,
                    suffixIcons: const [
                      Icon(
                        Icons.calendar_today_outlined,
                        color: CraveColors.deep_maroon,
                        size: 22,
                      )
                    ],
                  ),
                ),
              ),
            ),
            CraveButton(
                onPressed: () {
                  authCtrl.goToGender();
                },
                text: "Next"),
          ],
        ),
      ),
    );
  }
}
