import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/birthday.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferences.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';

class EducationBgScreen extends StatefulWidget {
  static const String path = "/educationbgscreen";

  const EducationBgScreen({super.key});

  @override
  State<EducationBgScreen> createState() => _EducationBgScreenState();
}

class _EducationBgScreenState extends State<EducationBgScreen> {
  OnboardingController authCtrl = Get.find <OnboardingController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:  OnboardingAppBar(
        hasBackButton: true,
        headerText: "Your Education Background     ",
        subText: "Enter your Education Information",
        height: 130.h,

      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Obx(() => Expanded(
                  child: CraveTextField(
                    controller: authCtrl.educationController,
                    errorMessage: authCtrl.educationError.value,
                    onChanged: authCtrl.clearEducationError,
                    suffixIcons: [
                      GestureDetector(
                        onTap: () {
                          authCtrl.educationController.clear();
                        },
                        child: const Icon(
                          Icons.cancel_outlined,
                          color: CraveColors.reddish_orange,
                        ),
                      )
                    ],
                    keyboardType: TextInputType.text,
                    labelText: "Enter School Name, Past or Current",
                    autoValidateMode: AutovalidateMode.onUserInteraction,
                  ),
                )),
            CraveButton(
                onPressed: () {
                  NavigationService().push(page: PreferencesScreen.path);
                },
                text: "Next"),
          ],
        ),
      ),
    );
  }
}
