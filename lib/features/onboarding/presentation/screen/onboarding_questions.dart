import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/question_widget.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';

import '../../../../utils/constants/crave_colors.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../../utils/utilities/string_utils.dart';
import '../../../../utils/widgets/circular_img.dart';
import '../../data/physical_appearance.dart';
import '../widget/pref_item.dart';

class OnboardingScreenQuestions extends StatefulWidget {
  static const String path = "/onbaordingquestions";

  const OnboardingScreenQuestions({super.key});

  @override
  State<OnboardingScreenQuestions> createState() =>
      _OnboardingScreenQuestionsState();
}

class _OnboardingScreenQuestionsState extends State<OnboardingScreenQuestions> {
  OnboardingController onboardingCtrl = Get.find<OnboardingController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: OnboardingAppBar(
        height: 190.h,
        hasBackButton: true,
        headerText:
            "Let’s chat about the little things that make up your world",
        subText: "",
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(25.0),
            child: Obx(
              () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    appearanceWidget("Describe your Physical Appearance"),
                    SizedBox(
                      height: 10.h,
                    ),
                    ...onboardingCtrl.questionsList.map((quest) {
                      return QuestionWidget(question: quest);
                    }).toList(),
                    CraveButton(
                      onPressed: () {
                        onboardingCtrl.goToFileUpload();
                      },
                      text: "Next",
                    ),
                  ]),
            ),
          ),
        ],
      ),
    );
  }

  appearanceWidget(String title) {
    String appearanceSvg = "${CraveConstants.baseSvg}/UserFocus.svg";
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          CircularImg(
            isSvg: isSvg(appearanceSvg),
            assetName: appearanceSvg,
            height: 15.h,
            width: 15.w,
          ),
          SizedBox(
            width: 10.w,
          ),
          Expanded(
            child: Text(
              softWrap: true,
              title,
              style: CraveTextStyles.body2(context),
            ),
          ),
        ],
      ),
      SizedBox(
        height: 8.h,
      ),
      Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2), // Shadow color
                spreadRadius: 0, // Spread radius
                blurRadius: 4, // Blur radius
                offset: const Offset(0, 4), // Offset in x and y directions
              ),
            ],
            borderRadius: const BorderRadius.all(Radius.circular(10))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            displayAppearances(),
            SizedBox(
              height: 20.h,
            )
          ],
        ),
      ),
      SizedBox(
        height: 20.h,
      ),
      const Divider(
        color: CraveColors.red,
        height: 1,
      ),
      SizedBox(
        height: 20.h,
      ),
    ]);
  }

  displayAppearances() {
    return Obx(
      () => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: onboardingCtrl.physicalAppearanceList.physicalAppearances
            .map((appearance) {
          return PrefItem<PhysicalAppearance>(
            name: appearance.name!,
            value: appearance,
            isSelected: onboardingCtrl.checkSelectedAppearance(appearance),
            onSelect: onboardingCtrl.onAppearanceSelected,
          );
        }).toList(),
      ),
    );
  }
}
