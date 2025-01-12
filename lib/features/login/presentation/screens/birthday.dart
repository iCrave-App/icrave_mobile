import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/features/login/presentation/widgets/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_textfield.dart';

class BirthdayScreen extends StatefulWidget {

  const BirthdayScreen({super.key});

  @override
  State<BirthdayScreen> createState() => _BirthdayScreenState();
}

class _BirthdayScreenState extends State<BirthdayScreen> {
  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: const OnboardingAppBar(
        hasBackButton: true,
        headerText: "Your Birthday",
        subText:
        "Your Profile shows your age, not your date of birth",
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: AbsorbPointer(
                absorbing: true,
                child: GestureDetector(
                  onTap: (){
                    //show date Picker
                  },
                  child: CraveTextField(
                    hasButton: true,
                    controller: TextEditingController(),
                    keyboardType: TextInputType.datetime,
                    labelText: "Select your birthday",
                    autoValidateMode: AutovalidateMode.onUserInteraction,
                    suffixIcons: const [
                     Icon(Icons.calendar_today_outlined,color: CraveColors.deep_maroon,
                       size: 22,
                     )
                    ],
                  ),
                ),
              ),
            ),
            AppButton(onPressed: (){}, text: "Next"),

          ],
        ),
      ),
    );
  }
}