import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/onboarding/data/interest.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/pref_item.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';

class PreferencesScreen extends StatefulWidget {
  static const String path = "/preferencesscreen";

  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  OnboardingController onboardingCtrl = Get.find<OnboardingController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:  OnboardingAppBar(
        hasBackButton: true,
        headerText: "What sparks your interest?",
        subText: "Let everyone see what makes you",
        height: 137.h,
      ),
      body:  Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  preferencesWidget(), // Scrollable content
                  const SizedBox(height: 100),
                ],
              ),
            ),
            Positioned(
              bottom: 20, // Distance from the bottom
              left: 25,
              right: 25,
              child: CraveButton(
                onPressed: () {
                  onboardingCtrl.goToOnboardingScreenQuestions();
                },
                text: "Next",
              ),
            ),
          ],
        ),
    );
  }

  preferencesWidget() {
    return Container(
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
          borderRadius: const BorderRadius.all(Radius.circular(10))
      ),

      child: displayPreferences(),
    );
  }

  displayPreferences() {

    return Obx(
      () => Wrap(
        spacing: 10, // Horizontal space between tags
        runSpacing: 10, // Vertical space between rows
        children: onboardingCtrl.interestList.interests.map((Interest item) {
          return PrefItem<Interest>(
            name: item.name!,
            value: item,
            isSelected: onboardingCtrl.checkSelected(item),
            onSelect: onboardingCtrl.onSelect,
          );
        }).toList(),
      ),
    );
  }
}
