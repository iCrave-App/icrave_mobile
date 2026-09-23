import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/controllers/blind_date_controller.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/terms_and_conditions.dart';
import 'package:icrave_mobile/features/onboarding/data/interest.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/question_widget.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_enums.dart';

import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/utilities/string_utils.dart';
import '../../../../utils/widgets/app_button.dart';
import '../../../../utils/widgets/circular_img.dart';
import '../../../onboarding/data/physical_appearance.dart';
import '../../../onboarding/presentation/controller/onboarding_controller.dart';
import '../../../onboarding/presentation/widget/pref_item.dart';

class BlindDateForm extends StatefulWidget {
  static const String path = "/blinddateform";

  const BlindDateForm({super.key});

  @override
  State<BlindDateForm> createState() => _BlindDateFormState();
}

class _BlindDateFormState extends State<BlindDateForm> {
  // RxList<Question> questionsList = <Question>[].obs;
  // final OnboardingController onboardingCtrl = Get.find<OnboardingController>();
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      blindDateCtrl.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    const List<String> onboardSvgs = [
      "${CraveConstants.baseSvg}/ClockCountdown.svg",
      "${CraveConstants.baseSvg}/UserFocus.svg",
      "${CraveConstants.baseSvg}/UserCircleGear.svg",
      "${CraveConstants.baseSvg}/CalendarHeart.svg",
    ];

    return Scaffold(
      appBar: OnboardingAppBar(
        height: 140.h,
        hasBackButton: true,
        headerText: "Who’s your ideal match?",
        subText: "Tell us about the qualities you're looking for in a partner.",
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child:
              // Obx(
              //   () =>
              Column(
            children: [
              agePreferenceWidget("Preferred Age Range"),
              appearanceWidget("Physical Attractions"),
              interestWidget("Personality and Interests"),
              datePreferenceWidget("Date Type and Settings"),
              CraveButton(
                  onPressed: () {
                    blindDateCtrl.goToTerms();
                  },
                  text: "Next"),
              const SizedBox(height: 10),
            ],
          ),
          // ),
        ),
      ),
    );
  }

  agePreferenceWidget(String title) {
    String appearanceSvg = "${CraveConstants.baseSvg}/ClockCountdown.svg";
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
            agePreferences(),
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

  agePreferences() {
    return Obx(() => Wrap(
          spacing: 10,
          runSpacing: 10,
          children: AgePreferenceType.values.map((type) {
            final isSelected =
                blindDateCtrl.selectedAgePreference.value == type;
            return GestureDetector(
              onTap: () => blindDateCtrl.onAgePreferenceSelected(type),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                decoration: BoxDecoration(
                    color: isSelected ? CraveColors.red : Colors.transparent,
                    border: Border.all(
                      color: Colors.red, // Border color
                      width: 1.0,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(10))),
                child: Text(
                  type.label.toLowerCase().split("_").join(" "),
                  softWrap: true,
                  style: CraveTextStyles.caption1(context).copyWith(
                      fontWeight: FontWeight.w400,
                      color: isSelected ? Colors.white : CraveColors.black),
                ),
              ),
            );
          }).toList(),
        ));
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
        children: blindDateCtrl.physicalAppearanceList.physicalAppearances
            .map((appearance) {
          return PrefItem<PhysicalAppearance>(
            name: appearance.name!,
            value: appearance,
            isSelected: blindDateCtrl.checkSelectedAppearance(appearance),
            onSelect: blindDateCtrl.onAppearanceSelected,
          );
        }).toList(),
      ),
    );
  }

  interestWidget(String title) {
    String appearanceSvg = "${CraveConstants.baseSvg}/UserCircleGear.svg";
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
            displayinterests(),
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

  displayinterests() {
    return Obx(
      () => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: blindDateCtrl.interestList.interests.map((interest) {
          return PrefItem<Interest>(
            name: interest.name!,
            value: interest,
            isSelected: blindDateCtrl.checkSelected(interest),
            onSelect: blindDateCtrl.onSelect,
          );
        }).toList(),
      ),
    );
  }

  datePreferenceWidget(String title) {
    String appearanceSvg = "${CraveConstants.baseSvg}/CalendarHeart.svg";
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
            dateTypes(),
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

  dateTypes() {
    return Obx(() => Wrap(
          spacing: 10,
          runSpacing: 10,
          children: DateType.values.map((type) {
            final isSelected = blindDateCtrl.selectedDateType.value == type;
            return GestureDetector(
              onTap: () => blindDateCtrl.onDateTypeSelected(type),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                decoration: BoxDecoration(
                    color: isSelected ? CraveColors.red : Colors.transparent,
                    border: Border.all(
                      color: Colors.red, // Border color
                      width: 1.0,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(10))),
                child: Text(
                  type.displayLabel,
                  softWrap: true,
                  style: CraveTextStyles.caption1(context).copyWith(
                      fontWeight: FontWeight.w400,
                      color: isSelected ? Colors.white : CraveColors.black),
                ),
              ),
            );
          }).toList(),
        ));
  }
}
