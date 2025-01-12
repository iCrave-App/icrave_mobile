import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/login/presentation/widgets/onbaording_option.dart';
import 'package:icrave_mobile/features/login/presentation/widgets/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_enums.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';

class GenderScreen extends StatefulWidget {
  GenderScreen({super.key});

  @override
  State<GenderScreen> createState() => _GenderScreenState();
}

class _GenderScreenState extends State<GenderScreen> {
  @override
  Widget build(BuildContext context) {
    RxString genderString = " ".obs;

    return Scaffold(
      appBar: const OnboardingAppBar(
        hasBackButton: true,
        headerText: "Your Gender",
        subText:
            "To verify your identity, we'll send a confirmation code to your mobile number. Enter it below.",
      ),
      body: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: GenderEnum.values.map((genderEnum) {
                  return Obx(()=>OnboardingOption(
                    name: genderEnum.name,
                      type: genderEnum,
                      asset: genderEnum.getAsset(),
                      isSelected: genderString.value == genderEnum.name,
                      onSelect: (genderEnum) {
                        if (genderString.value != genderEnum.name) {
                          genderString.value = genderEnum.name;
                        }
                      }),);
                }).toList(),
              ),
              AppButton(onPressed: () {}, text: "Next"),
            ],
          )),
    );
    ;
  }
}
