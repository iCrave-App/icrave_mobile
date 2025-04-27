import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/question_widget.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class BlindDateForm extends StatefulWidget {
  static const String path = "/blinddateform";


  const BlindDateForm({super.key});

  @override
  State<BlindDateForm> createState() => _BlindDateFormState();
}

class _BlindDateFormState extends State<BlindDateForm> {

  RxList<Question> questionsList = <Question>[].obs;


  @override
  Widget build(BuildContext context) {
    return
      Scaffold(
        appBar: OnboardingAppBar(
          height: 120.h,
          hasBackButton: true,
          headerText: "Who’s your ideal match?",
          subText: "Tell us about the qualities you're looking for in a partner.",
        ),
        body:
        SingleChildScrollView(
          child:
           Column(
            children: [
              questionsList.map((quest) {
                return QuestionWidget(question: quest);
              }).toList(),
            ],
          ),
        )
    );
  }
}
