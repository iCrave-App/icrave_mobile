import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/chip_selector_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/chips.dart';
import 'package:icrave_mobile/utils/routes/crave_pages.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class QuestionScreen extends StatefulWidget {
  final Question ques;
  final int index;

  const QuestionScreen({super.key, required this.ques, required this.index});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  int questionIndex = 0;
  final ChipSelectionController chipSelectionCtrl = Get.find();
  final EditProfileController editProfileCtrl = Get.find();

  @override
  void initState() {
    super.initState();
    preselectAnswer();
  }

  @override
  Widget build(BuildContext context) {
   // Question currentQuestion = widget.ques[questionIndex];

    return WillPopScope(
      onWillPop: () async {
        chipSelectionCtrl.selectedAnswer.value = "";
       // chipSelectionCtrl.preference.value = true;
        chipSelectionCtrl.selectedAnswer.refresh();
        return true;
      },
      child: Scaffold(
        backgroundColor: Color.fromRGBO(253, 247, 243, 1),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 64.h),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: SizedBox(
                    height: 40,
                    width: 40,
                    child: Icon(
                      PhosphorIcons.arrowLeft(),
                      size: 20.sp,
                      color: Colors.red,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  widget.ques.question,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 24.h),

                /// Chip Options
                Center(
                  child: ChipSelectorWidget(
                    chipLabels: widget.ques.options,
                  ),
                ),

                SizedBox(height: 60.h),

                /// Next Button
                nextButton(() {
                  // Update the answer payload for current question
                  var questionPayload = buildQuestionPayload(
                    widget.ques,
                    chipSelectionCtrl.selectedAnswer.value,
                    widget.index  ,
                  );
                  //  editProfileCtrl.questionPayload.addAll(questionPayload);
                  editProfileCtrl.userDataPayload.addAll(questionPayload);

                  editProfileCtrl.updateUserProfile(editProfileCtrl.userDataPayload,false);

                  // if (questionIndex < widget.ques.length - 1) {
                  //   setState(() {
                  //     questionIndex++;
                  //     chipSelectionCtrl.selectedAnswer.value = "";
                  //     chipSelectionCtrl.selectedAnswer.refresh();
                  //   });
                  // } else {

                  //   //editProfileCtrl.updateUserProfile();

                  // }
                }),

                SizedBox(height: 30.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void preselectAnswer() {
    final currentQuestionId = widget.ques.id;

    // Loop through user's onboarding responses
    for (final response in editProfileCtrl.userQuestionResponse) {
      if (response.id == currentQuestionId) {
        chipSelectionCtrl.selectedAnswer.value = response.answer;
        break;
      }
    }
  }
}

Widget nextButton(VoidCallback onTap) {
  ChipSelectionController chipSelectionCtrl =
      Get.find<ChipSelectionController>();

  return Obx(() {
    final selected = chipSelectionCtrl.selectedAnswer.isNotEmpty;

    return Container(
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 40.h,
          decoration: BoxDecoration(
            color: selected ? Colors.red : Color.fromRGBO(228, 228, 228, 1),
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Center(
            child: Text(
              "Next",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color:
                    selected ? Colors.white : Color.fromRGBO(151, 151, 151, 1),
              ),
            ),
          ),
        ),
      ),
    );
  });
}

Map<String, dynamic> buildQuestionPayload(
    Question question, String selectedAnswer, int i) {
  Map<String, dynamic> payload = {};


  // Only add to payload if user has selected an answer
   if (selectedAnswer.isNotEmpty) {
    payload['answers[$i][questionId]'] = question.id;
    payload['answers[$i][answer]'] = selectedAnswer;
  }

  payload.forEach((key, value) {
    print('Key: $key, Value: $value');
  });

  // for (int i = 0; i < questionsList.length; i++) {
  //   final question = questionsList[i];

  //   // Only add to payload if user has selected an answer
  //   if (selectedAnswer.isNotEmpty) {
  //     payload['answers[$i][questionId]'] = question.id;
  //     payload['answers[$i][answer]'] = selectedAnswer;
  //   }
  // }

  return payload;
}
