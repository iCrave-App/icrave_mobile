import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/terms_and_conditions.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/question_widget.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/widgets/app_button.dart';
import '../../../onboarding/presentation/controller/onboarding_controller.dart';

class BlindDateForm extends StatefulWidget {
  static const String path = "/blinddateform";

  const BlindDateForm({super.key});

  @override
  State<BlindDateForm> createState() => _BlindDateFormState();
}

class _BlindDateFormState extends State<BlindDateForm> {
  RxList<Question> questionsList = <Question>[].obs;
  final OnboardingController onboardingCtrl = Get.find<OnboardingController>();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initQuestions();
    });
  }

  initQuestions() {
    onboardingCtrl.questionsList.value = [
      Question(
        id: "1",
        question: "Preferred Age Range",
        options: [
          "My Age mate",
          "Younger than me",
          "Older than me",
          "Slight Age difference",
          "Age is just a number"
        ],
        category: "age_preference",
        weightage: 10,
        isMandatory: true,
        isActive: true,
        selectedAnswers: [],
        maxSelectable: 2,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Question(
        id: "2",
        question: "What physical traits attract you?",
        options: [
          "Petite",
          "Slim",
          "Athletic",
          "Curvy",
          "Plus Sized",
          "Tall",
          "Average",
          "Short",
          "Hourglass",
          "Pear",
          "Apple",
          "Rectangle",
          "Long Legs",
          "Defined waist",
          "Balanced Frame",
          "Fair Complexion",
          "Brown Skin",
          "Smooth",
          "Freckled",
          "Tan",
          "Glowing",
          "Deep",
          "Causal",
          "Elegant",
          "Trendy",
          "Sporty",
          "Edgy",
          "Minimalist",
          "Chic",
          "Glamorous",
          "Natural Look",
          "Bold Make Up",
          "Minimal Make Up",
          "Fit",
          "Muscular",
          "Confident",
          "Relaxed",
          "Graceful",
          "Tattoos",
          "Piercings",
          "Light Scent",
          "Fragrance",
          "Poise"
        ],
        category: "physical_attraction",
        weightage: 10,
        isMandatory: true,
        isActive: true,
        selectedAnswers: [],
        maxSelectable: 5,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Question(
        id: "3",
        question: "What best describes your personality and interests?",
        options: [
          "Compassionate",
          "Loyal",
          "Self-Assured",
          "Honest",
          "Respectful",
          "Outgoing",
          "Adventurous",
          "Chill",
          "Flirty",
          "Playful",
          "Smart",
          "Curious",
          "Creative",
          "Artistic",
          "Ambitious",
          "Independent",
          "Romantic",
          "Supportive",
          "Family-Oriented",
          "Open-Minded",
          "Spiritual",
          "Listener",
          "Communicator",
          "Movies",
          "Music Lover",
          "Photography",
          "Painting",
          "Writing",
          "Gym Enthusiast",
          "Yoga",
          "Meditation",
          "Dancing",
          "Sports Lover",
          "Outdoor Adventure",
          "Wine Lover",
          "Foodie",
          "Vegan",
          "Travel Enthusiast",
          "Gamer"
        ],
        category: "personality_and_interests",
        weightage: 10,
        isMandatory: true,
        isActive: true,
        selectedAnswers: [],
        maxSelectable: 5,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Question(
        id: "4",
        question: "What kind of date do you prefer?",
        options: [
          "Causal Coffee",
          "Fancy Dinner",
          "Outdoor Activity",
          "Virtual Date",
          "In-Person",
          "Weekend",
          "Weekday"
        ],
        category: "date_type_and_settings",
        weightage: 8,
        isMandatory: true,
        isActive: true,
        selectedAnswers: [],
        maxSelectable: 3,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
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
      body: Obx(
        () => SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Form(
              child: Column(
                children: [
                  Column(
                    children: [
                      for (int i = 0;
                          i < onboardingCtrl.questionsList.length;
                          i++)
                        // ...onboardingCtrl.questionsList.map((quest) {
                        // return
                        QuestionWidget(
                          question: onboardingCtrl.questionsList[i],
                          questSvg: onboardSvgs[i],
                        ),
                      // }).toList(),
                    ],
                  ),
                  CraveButton(
                      onPressed: () {
                        final unanswered = onboardingCtrl.questionsList.where(
                          (q) => q.isMandatory && q.selectedAnswers.isEmpty,
                        );

                        if (unanswered.isNotEmpty) {
                          Get.snackbar(
                            "Incomplete",
                            "Please answer all mandatory questions before continuing.",
                            backgroundColor: CraveColors.reddish_orange,
                            colorText: Colors.white,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        } else {
                          NavigationService()
                              .push(page: TermsAndConditions.path);
                        }
                      },
                      text: "Next"),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
