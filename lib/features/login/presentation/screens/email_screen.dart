import 'package:flutter/material.dart';
import 'package:icrave_mobile/features/login/presentation/widgets/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';

class EmailScreen extends StatefulWidget {

  const EmailScreen({super.key});

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const OnboardingAppBar(
        hasBackButton: true,
        headerText: "Email",
        subText:
        "Enter your Email Address. Dont lose access to your account. Verify your email",
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
        Expanded(
        child: CraveTextField(
          controller: TextEditingController(),
          keyboardType: TextInputType.emailAddress,
          labelText: "Enter your email Address",
          autoValidateMode: AutovalidateMode.onUserInteraction,
        ),
      ),
            AppButton(onPressed: (){}, text: "Verify"),

          ],
        ),
      ),
    );
  }
}
