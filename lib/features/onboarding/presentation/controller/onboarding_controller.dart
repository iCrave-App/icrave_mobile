import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/onboarding/data/interest.dart';
import 'package:icrave_mobile/features/onboarding/data/interest_list.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/birthday.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/education_bg.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/first_name.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/gender.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/interest_type.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/name_setup.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/onboarding_questions.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/picture_upload.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferences.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferred_distance.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:image_picker/image_picker.dart';

class OnboardingController extends GetxController {
  final OnboardingService _apiService = Get.find<OnboardingService>();

  RxString interestString = RxString("");
  RxString genderString = RxString("");
  final birthdayController = TextEditingController();
  final firstnameController = TextEditingController();
  final educationController = TextEditingController();

  InterestList interestList = InterestList(interests: [
    Interest(
      id: "1",
      name: "SoundCloud",
      isActive: true,
      userCount: 50,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "2",
      name: "House Parties",
      isActive: true,
      userCount: 30,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "3",
      name: "Spa",
      isActive: false,
      userCount: 20,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "4",
      name: "Travel",
      isActive: true,
      userCount: 100,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "5",
      name: "Harry Potter",
      isActive: true,
      userCount: 70,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "6",
      name: "Photography",
      isActive: true,
      userCount: 45,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "7",
      name: "Baking",
      isActive: false,
      userCount: 25,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "8",
      name: "Yoga",
      isActive: true,
      userCount: 60,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "9",
      name: "Gaming",
      isActive: true,
      userCount: 120,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "10",
      name: "Volunteering",
      isActive: true,
      userCount: 35,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "11",
      name: "Hiking",
      isActive: true,
      userCount: 80,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "12",
      name: "Music Festivals",
      isActive: false,
      userCount: 40,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "13",
      name: "Cycling",
      isActive: true,
      userCount: 55,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
    Interest(
      id: "14",
      name: "Art Galleries",
      isActive: true,
      userCount: 90,
      createdAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
      updatedAt: DateTime.parse("2025-01-19T11:15:31.941Z"),
    ),
  ]);
  //InterestList(interests: []);

  RxList<Interest> selectedList = <Interest>[].obs;

  RxList<Question> questionsList = [
    Question(
      id: "1",
      question: "What’s your favorite type of music?",
      options: ["Pop", "Rock", "Jazz", "Classical", "Other"],
      category: "preferences",
      weightage: 5,
      isMandatory: true,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "2",
      question: "How do you usually spend your weekends?",
      options: ["Relaxing", "Hanging out with friends", "Exploring", "Other"],
      category: "lifestyle",
      weightage: 6,
      isMandatory: false,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "3",
      question: "What’s your favorite type of cuisine?",
      options: ["Italian", "Chinese", "Mexican", "Indian", "Other"],
      category: "preferences",
      weightage: 7,
      isMandatory: true,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "4",
      question: "How do you prefer to communicate?",
      options: ["Texting", "Calling", "Video Chat", "In-person"],
      category: "preferences",
      weightage: 4,
      isMandatory: false,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "5",
      question: "What’s your workout routine?",
      options: ["Never", "Occasionally", "Weekly", "Daily"],
      category: "lifestyle",
      weightage: 6,
      isMandatory: false,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "6",
      question: "What’s your dream travel destination?",
      options: ["Beach", "Mountains", "City Tour", "Adventure"],
      category: "preferences",
      weightage: 8,
      isMandatory: true,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "7",
      question: "What’s your favorite hobby?",
      options: ["Reading", "Gaming", "Cooking", "Painting", "Other"],
      category: "lifestyle",
      weightage: 5,
      isMandatory: true,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "8",
      question: "How do you relax after a long day?",
      options: ["Watching TV", "Exercising", "Meditating", "Family time"],
      category: "lifestyle",
      weightage: 7,
      isMandatory: false,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "9",
      question: "What’s your ideal vacation?",
      options: ["Cruise", "Road trip", "Resort", "Backpacking"],
      category: "preferences",
      weightage: 9,
      isMandatory: false,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "10",
      question: "What’s your education level?",
      options: [
        "High School",
        "Bachelor's Degree",
        "Master's Degree",
        "PhD",
        "Other"
      ],
      category: "lifestyle",
      weightage: 5,
      isMandatory: true,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "11",
      question: "What’s your favorite way to spend time outdoors?",
      options: ["Hiking", "Camping", "Fishing", "Biking"],
      category: "preferences",
      weightage: 4,
      isMandatory: false,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "12",
      question: "How do you express love?",
      options: [
        "Words of affirmation",
        "Acts of service",
        "Gifts",
        "Quality time",
        "Physical touch"
      ],
      category: "preferences",
      weightage: 8,
      isMandatory: false,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "13",
      question: "What’s your approach to handling conflict?",
      options: ["Calm discussion", "Avoidance", "Seeking help", "Compromising"],
      category: "preferences",
      weightage: 7,
      isMandatory: true,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
    Question(
      id: "14",
      question: "What’s your favorite movie genre?",
      options: ["Action", "Comedy", "Romance", "Horror", "Drama"],
      category: "preferences",
      weightage: 6,
      isMandatory: false,
      isActive: true,
      createdAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
      updatedAt: DateTime.parse("2025-01-19T11:11:54.360Z"),
    ),
  ].obs;

  final RxList<XFile?> images =
      RxList.generate(6, (index) => null); // 6 placeholders

  Future<void> selectImage(int index) async {
    XFile? selectedImage =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    // Mock example: Assume file is selected
    // File selectedImage = File('path/to/image.jpg');
if(selectedImage!=null) {
  images[index] = selectedImage!;
}
  }

  void removeImage(int index) {
    images[index] = null;
  }




  // Reactive slider value
  RxDouble sliderValue = 90.0.obs;

  RxString interestError = "".obs;
  RxString genderError = "".obs;
  RxString birthdayError = "".obs;
  RxString firstnameError = "".obs;
  RxString preferredDistanceError = "".obs;
  RxString educationError = "".obs;

  clearInterestError(_) => interestError.value = "";
  clearGenderError(_) => genderError.value = "";
  clearBirthdayError(_) => birthdayError.value = "";
  clearFirstnameError(_) => firstnameError.value = "";
  clearEducationError(_) => educationError.value = "";

  onSelect(Interest interest) {
    if (selectedList.length <= 5) {
      if (selectedList.any((item) => item.id == interest.id)) {
        selectedList.removeWhere((item) => item.id == interest.id);
        print('Removed: ${interest.name}');
      } else {
        selectedList.add(interest);
        print('Added: ${interest.name}');
      }
    }
  }

  bool checkSelected(Interest interest) {
    return selectedList.contains(interest);
  }

  onQuestionAnswerSelected(Question question, String answer) {
    final index = questionsList.indexWhere((q) => q.id == question.id);
    if (index != -1) {
      questionsList[index] =
          questionsList[index].copyWith(answer: answer); // Immutable update
    }
  }

  checkSelectedAnswer(Question question, String answer) {
    return question.answer == answer;
  }

  // Update the slider value
  void updateValue(double value) {
    sliderValue.value = value;
  }

  @override
  void onClose() {
    // Dispose controllers
    educationController.dispose();
    birthdayController.dispose();
    firstnameController.dispose();
    super.onClose();
  }

  String? validateNotEmpty(String value, String fieldName) {
    if (value.isEmpty) {
      return "$fieldName cannot be empty";
    }
    return null;
  }

  // API Methods
  Future<void> completeUserProfile() async {
    showLoading();
    try {
      ApiResponse response =
          await _apiService.completeUserProfile(_completeUserProfile());
      NavigationService().pop();
      if (response.isSuccess) {
       goToDashboard();
      } else {
        showError(response.message ?? "Profile set-up failed");
      }
    } catch (e) {
      showError("An error occurred: $e");
    }
  }

  Future<void> getOnboardingQuestions() async {
    showLoading();

    try {
      ApiResponse response = await _apiService.getOnboardingQuestions();
      NavigationService().pop();
      if (response.isSuccess) {
        questionsList =
            response.data['data'].map((q) => Question.fromJson(q)).toList();
        NavigationService().push(page: OnboardingScreenQuestions.path);
      } else {
        showError(response.message ?? "Failed to get Questions");
      }
    } catch (e) {
      showError("An error occurred: $e");
    }
  }

  Future<void> getInterests() async {
    showLoading();
    try {
      ApiResponse response = await _apiService.getInterest();
      NavigationService().pop();
      if (response.isSuccess) {
        interestList = InterestList.fromJson(response.data);
        NavigationService().push(page: PreferencesScreen.path);
      } else {
        showError(response.message ?? "Failed to get Interests");
      }
    } catch (e) {
      showError("An error occurred: $e");
    }
  }

  goToNameSetup() {
    String? validateName =
        validateNotEmpty(firstnameController.text, "First Name");
    if (validateName == null) {
      NavigationService().push(page: NameSetup.path);
    } else {
      firstnameError.value = validateName!;
    }
  }

  goToBirthday() {
    NavigationService().push(page: BirthdayScreen.path);
  }

  goToFirstName() {
    NavigationService().push(page: FirstNameScreen.path);
  }

  void showBirthdayDatePicker() async {
    final DateTime? picked = await showAppDatePicker();

    if (picked != null) {
      birthdayController.text = picked.toString().substring(0, 11);
      birthdayError.value = "";
    }
  }

  void goToGender() {
    String? validatingBirthday =
        validateNotEmpty(birthdayController.text, "Birthday");
    if (validatingBirthday == null) {
      NavigationService().push(page: GenderScreen.path);
    } else {
      birthdayError.value = validatingBirthday!;
    }
  }

  void goToInterestType() {
    String? validatingGender = validateNotEmpty(genderString.value, "Gender");
    if (validatingGender == null) {
      NavigationService().push(page: InterestType.path);
    } else {
      showError(validatingGender!);
    }
  }

  void goToPreferredDistance() {
    String? validatingInterest =
        validateNotEmpty(interestString.value, "Interest");
    if (validatingInterest == null) {
      NavigationService().push(page: PreferredDistanceScreen.path);
    } else {
      showError(validatingInterest!);
    }
  }

  void goToEducationBg() {
    NavigationService().push(page: EducationBgScreen.path);
  }

  Map<String, dynamic> _completeUserProfile() {
    return {};
  }

  void goToOnboardingScreenQuestions() {
    if (selectedList.isNotEmpty) {
      NavigationService().push(page: OnboardingScreenQuestions.path);
    } else {
      showError("Please Select an Interest");
    }
  }

  void goToFileUpload() {
    NavigationService().push(page: PictureUpload.path);
  }

  void goToDashboard() {
    NavigationService().push(page: DashboardScreen.path);
  }
}
