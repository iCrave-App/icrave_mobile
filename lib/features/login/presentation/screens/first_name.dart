import 'package:flutter/material.dart';
import 'package:icrave_mobile/features/login/presentation/widgets/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';

class FirstNameScreen extends StatefulWidget {

  const FirstNameScreen({super.key});

  @override
  State<FirstNameScreen> createState() => _FirstNameScreenState();
}

class _FirstNameScreenState extends State<FirstNameScreen> {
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
            Expanded(
              child: CraveTextField(
                controller: TextEditingController(),
                keyboardType: TextInputType.text,
                labelText: "Enter your FirstName Address",
                autoValidateMode: AutovalidateMode.onUserInteraction,
              ),
            ),
            AppButton(onPressed: (){}, text: "Next"),

          ],
        ),
      ),
    );
  }
}