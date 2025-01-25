import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/question_widget.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';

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
}
