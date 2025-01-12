import 'package:flutter/material.dart';
import 'package:icrave_mobile/features/login/presentation/widgets/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';

class EducationBgScreen extends StatefulWidget {

  const EducationBgScreen({super.key});

  @override
  State<EducationBgScreen> createState() => _EducationBgScreenState();
}

class _EducationBgScreenState extends State<EducationBgScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const OnboardingAppBar(
        hasBackButton: true,
        headerText: "Your Education Background",
        subText: "Enter your Education Information",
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
                labelText: "Enter School Name, Past or Current",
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