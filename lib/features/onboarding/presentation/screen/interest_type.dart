import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onbaording_option.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_enums.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/circular_img.dart';

class InterestType extends StatelessWidget {
  static const String path = "/interesttype";

  const InterestType({super.key});

  @override
  Widget build(BuildContext context) {
    OnboardingController authCtrl = Get.find<OnboardingController>();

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

                  return Obx(
                    () {
                      String asset= interestEnum.getAsset();

                    return  OnboardingOption(
                        name: interestEnum.getName(),
                        type: interestEnum,
                        widget: CircularImg(isSvg: isSvg(asset), assetName: asset,),
                        isSelected:
                            authCtrl.interestString.value == interestEnum.name,
                        onSelect: (interestEnum) {
                          if (authCtrl.interestString.value !=
                              interestEnum.name) {
                            authCtrl.interestString.value = interestEnum.name;
                          }
                        });
    }
                  );
                }).toList(),
              ),
              CraveButton(
                  onPressed: () {
                    authCtrl.goToPreferredDistance();
                  },
                  text: "Next"),
            ],
          )),
    );
  }
}
