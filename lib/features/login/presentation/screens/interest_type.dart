import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/login/presentation/widgets/onbaording_option.dart';
import 'package:icrave_mobile/features/login/presentation/widgets/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_enums.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';

class InterestType extends StatelessWidget {
  const InterestType({super.key});

  @override
  Widget build(BuildContext context) {
    RxString interestString = " ".obs;

    return Scaffold(
      appBar: const OnboardingAppBar(
        hasBackButton: true,
        headerText: "What are you looking for?",
        subText:
        "To verify your identity, we'll send a confirmation code to your mobile number. Enter it below.",
      ),
      body: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: InterestEnum.values.map((interestEnum) {
                  return Obx(()=>OnboardingOption(
                    name: interestEnum.getName(),
                      type: interestEnum,
                      asset: interestEnum.getAsset(),
                      isSelected: interestString.value == interestEnum.name,
                      onSelect: (interestEnum) {
                        if (interestString.value != interestEnum.name) {
                          interestString.value = interestEnum.name;
                        }
                      }),);
                }).toList(),
              ),
              AppButton(onPressed: () {}, text: "Next"),
            ],
          )),
    );
  }
}
