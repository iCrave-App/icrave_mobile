import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';

class FirstNameScreen extends StatefulWidget {
  static const String path="/firstnamescreen";

  const FirstNameScreen({super.key});

  @override
  State<FirstNameScreen> createState() => _FirstNameScreenState();
}

class _FirstNameScreenState extends State<FirstNameScreen> {

  OnboardingController authCtrl= Get.find<OnboardingController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const OnboardingAppBar(
        hasBackButton: true,
        headerText: "What's your First Name?",
        subText:
        "This is how it’ll appear on your profile. Can’t change later",
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Obx(()=>Expanded(
              child: CraveTextField(
                controller: authCtrl.firstnameController,
                keyboardType: TextInputType.text,
                errorMessage: authCtrl.firstnameError.value,
                onChanged: authCtrl.clearFirstnameError,
                labelText: "Enter your FirstName",
                autoValidateMode: AutovalidateMode.onUserInteraction,
              ),
            ),),
            CraveButton(onPressed: (){
              authCtrl.goToNameSetup();
            }, text: "Next"),

          ],
        ),
      ),
    );
  }
}