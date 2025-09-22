import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';

class EmailScreen extends StatefulWidget {
  static const String path = "/emailscreen";

  const EmailScreen({super.key});

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  AuthController authCtrl = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: const OnboardingAppBar(
          hasBackButton: false,
          headerText: "Email",
          subText:
              "Enter your Email Address. Dont lose access to your account. Verify your email",
        ),
        body: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Obx(() => Expanded(
                    child: CraveTextField(
                      controller: authCtrl.emailController,
                      errorMessage: authCtrl.emailError.value,
                      onChanged: authCtrl.clearEmailError,
                      keyboardType: TextInputType.emailAddress,
                      labelText: "Enter your email Address",
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                    ),
                  )),
              CraveButton(
                  onPressed: () {
                    authCtrl.emailValidation();
                  },
                  text: "Verify"),
            ],
          ),
        ),
      ),
    );
  }
}
