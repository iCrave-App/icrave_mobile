import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_sent.dart';

import '../../../../utils/constants/crave_colors.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/widgets/app_button.dart';
import '../../../../utils/widgets/text_button.dart';
import '../../../dashboard/presentation/screens/dashboard.dart';
import '../../../onboarding/presentation/widget/onboarding_app_bar.dart';
import '../controllers/blind_date_controller.dart';

class TermsAndConditions extends StatefulWidget {
  static const String path = "/terms&Conditions";
  const TermsAndConditions({super.key});

  @override
  State<TermsAndConditions> createState() => _TermsAndConditionsState();
}

class _TermsAndConditionsState extends State<TermsAndConditions> {
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: OnboardingAppBar(
        height: 140.h,
        hasBackButton: true,
        headerText: "Terms and Conditions",
        subText:
            "Please review our terms and conditions carefully before proceeding.",
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              Container(
                // height: 100,
                decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2), // Shadow color
                        spreadRadius: 0, // Spread radius
                        blurRadius: 4, // Blur radius
                        offset:
                            const Offset(0, 4), // Offset in x and y directions
                      ),
                    ],
                    borderRadius: const BorderRadius.all(Radius.circular(10))),
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    children: [
                      RichText(
                        text: TextSpan(
                          style:
                              TextStyle(fontSize: 14.sp, color: Colors.black),
                          children: [
                            _sectionTitle("Eligibility"),
                            _bullet(
                                "You must be at least 18 years old (or the legal age of consent in your jurisdiction)"),
                            _bullet(
                                "You must have a verified profile on the App."),
                            _bullet(
                                "The Feature may not be available in all regions."),
                            _sectionTitle("How the Blind Date Feature Works"),
                            _bullet(
                                "The Feature matches users randomly based on broad preferences (e.g., age range, location)."),
                            _bullet(
                                "No profile pictures or bios are shared before the match is confirmed."),
                            _bullet(
                                "Users must agree to the match before any personal details (e.g., name, photos) are revealed."),
                            _bullet(
                                "Once matched, users can chat within the App before deciding to meet in person."),
                            _sectionTitle("User Responsibilities"),
                            _bullet(
                                "You agree to respect boundaries and communicate honestly."),
                            _bullet(
                                "Any form of harassment, discrimination, or inappropriate behavior will result in immediate suspension from the App."),
                            _bullet(
                                "You are responsible for your safety when meeting in person. The App does not conduct background checks."),
                            _bullet(
                                "Never share sensitive personal information (e.g., home address, financial details) before establishing trust."),
                            _sectionTitle("No Guarantee of Compatibility"),
                            _bullet(
                                "The App does not guarantee successful matches or compatibility."),
                            _bullet(
                                "The Feature is designed for fun and exploration, not necessarily long-term relationships."),
                            _sectionTitle("Privacy & Data Usage"),
                            _bullet(
                                "Your personal data (e.g., photos, messages) will not be shared without consent."),
                            _bullet(
                                "The App may collect anonymized data to improve matching algorithms."),
                            const TextSpan(
                              text: "For full details, review our ",
                            ),
                            const TextSpan(
                              text: "Privacy Policy.\n\n",
                              style: TextStyle(color: CraveColors.dark_red),
                            ),
                            _sectionTitle("Safety Disclaimer"),
                            _bullet(
                                "Meet in public places and inform a friend/family member of your plans."),
                            _bullet(
                                "The App is not liable for any incidents that occur during or after a blind date."),
                            _bullet("Report any suspicious behavior to "),
                            const TextSpan(
                              text: "support@icravedatingapp.com\n\n",
                              style: TextStyle(color: CraveColors.dark_red),
                            ),
                            _sectionTitle("Modifications & Termination"),
                            _bullet(
                                "The App reserves the right to modify, suspend, or remove the Feature at any time."),
                            _bullet(
                                "Users who violate these Terms may be banned from the Feature or the entire App."),
                            _sectionTitle("Acceptance of Terms"),
                            const TextSpan(
                                text:
                                    "By using the Blind Date Feature, you confirm that you have read, understood, and agreed to these terms.\n\n"),
                            const TextSpan(
                              text: "Questions? Contact us at\n",
                            ),
                            const TextSpan(
                              text: "support@icravedatingapp.com\n\n",
                              style: TextStyle(color: CraveColors.dark_red),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "©2025 i-Crave. All rights reserved.",
                        style: TextStyle(
                            fontSize: 12.sp, color: const Color(0xFF161616)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              CraveButton(
                  onPressed: () {
                    // NavigationService().push(page: BlindDateSent.path);
                    // blindDateCtrl.movetoMatches();
                    blindDateCtrl.agreeToTermsAndCreateBlindDate();
                  },
                  text: "Agree"),
              CraveTextButton(
                onPressed: () {
                  NavigationService().push(page: DashboardScreen.path);
                },
                text: "Decline",
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  TextSpan _sectionTitle(String text) => TextSpan(
        text: "\n$text\n",
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
      );

  TextSpan _bullet(String text) => TextSpan(
        text: "• $text\n",
        style: TextStyle(fontSize: 14.sp),
      );
}
