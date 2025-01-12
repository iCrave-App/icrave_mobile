import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/login/presentation/widgets/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/phone_field.dart';

class GetStarted extends StatefulWidget {
  const GetStarted({super.key});

  @override
  State<GetStarted> createState() => _GetStartedState();
}

class _GetStartedState extends State<GetStarted> {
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            PhoneField(controller: TextEditingController()),
            AppButton(onPressed: (){}, text: "Sign Up"),

          ],
        ),
      ),
    );
  }
}
