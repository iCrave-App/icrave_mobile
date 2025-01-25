import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/gender_icon_container.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onbaording_option.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_enums.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/circular_img.dart';

class GenderScreen extends StatefulWidget {
  static const String path="/genderscreen";
  GenderScreen({super.key});

  @override
  State<GenderScreen> createState() => _GenderScreenState();
}

class _GenderScreenState extends State<GenderScreen> {


  @override
  Widget build(BuildContext context) {

    OnboardingController authCtrl= Get.find<OnboardingController>();

    return Scaffold(
      appBar:
      const OnboardingAppBar(
        hasBackButton: true,
        headerText: "Your Gender",
        subText: "To verify your identity, we'll send a confirmation code to your mobile number. Enter it below.",
      ),
      body: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: GenderEnum.values.map((genderEnum) {
                  return Obx(
                        ()=>
                            OnboardingOption(
                    name: genderEnum.name.capitalize!,
                      type: genderEnum,
                      widget: GenderIconContainer(genderEnum.getAsset()),
                      isSelected: authCtrl.genderString.value == genderEnum.name,
                      onSelect: (genderEnum) {
                        if (authCtrl.genderString.value != genderEnum.name) {
                          authCtrl.genderString.value = genderEnum.name;
                        }
                      }),);
                }).toList(),
              ),
              CraveButton(onPressed: () {
                authCtrl.goToInterestType();
              }, text: "Next"),
            ],
          )),
    );
  }





}
