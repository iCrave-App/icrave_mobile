import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/pref_item.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:icrave_mobile/utils/widgets/circular_img.dart';

class QuestionWidget extends StatefulWidget {
  final String? questSvg;
  Question question;

  QuestionWidget({super.key, required this.question, this.questSvg});

  @override
  State<QuestionWidget> createState() => _QuestionWidgetState();
}

class _QuestionWidgetState extends State<QuestionWidget> {
  OnboardingController onboardingCtrl = Get.find<OnboardingController>();

  @override
  Widget build(BuildContext context) {
    String quest_svg =
        widget.questSvg ?? "${CraveConstants.baseSvg}/onboard_question.svg";
    // print("${widget.questSvg}");
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CircularImg(
              isSvg: isSvg(widget.questSvg ?? quest_svg),
              assetName: quest_svg,
              height: 15.h,
              width: 15.w,
            ),
            SizedBox(
              width: 10.w,
            ),
            Expanded(
              child: Text(
                softWrap: true,
                widget.question.question,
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
              displayOptions(),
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
      ],
    );
  }

  displayOptions() {
    return Obx(
      () => Wrap(
        spacing: 10, // Horizontal space between tags
        runSpacing: 10, // Vertical space between rows
        children: widget.question.options.map((String item) {
          final isMultiSelect = (widget.questSvg?.isNotEmpty ?? false);
          final isSelected = isMultiSelect
              ? onboardingCtrl.checkSelectedAnswers(widget.question, item)
              : onboardingCtrl.checkSelectedAnswer(widget.question, item);

          final onSelect = isMultiSelect
              ? () => onboardingCtrl.onQuestionAnswersSelected(
                  widget.question, item)
              : () => onboardingCtrl.onQuestionAnswerSelected(
                  widget.question, item);

          return PrefItem<String>(
            name: item,
            value: item,
            isSelected: isSelected,
            onSelect: (_) => onSelect(),
          );
        }).toList(),
      ),
    );
  }
}
