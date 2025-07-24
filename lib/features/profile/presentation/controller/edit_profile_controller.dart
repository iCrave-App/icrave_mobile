import 'dart:developer';

import 'package:get/get.dart';
import 'package:icrave_mobile/features/onboarding/data/interest_list.dart';
import 'package:icrave_mobile/features/onboarding/data/physical_appearance.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service.dart';
import 'package:icrave_mobile/features/profile/domain/service/profile_service.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class EditProfileController extends GetxController {
  var editProfileInterestList = InterestList(interests: []).obs;

  var editProfilePhysicalAppearanceList =
      PhysicalAppearanceList(physicalAppearances: []).obs;

  final OnboardingService _onboardingApiService = Get.find<OnboardingService>();
  final ProfileService _profileApiService = Get.find<ProfileService>();
  Map<String, dynamic> interestPayload = {};
   Map<String, dynamic> physicalAppearancePayload = {};
    Map<String, dynamic> questionPayload = {};

  RxList<Question> editProfileQuestionsList = <Question>[].obs;

  void loadEditProfile(String gender) {
    showLoading();
    getEditProfileInterests();
    getEditProfilePhysicalAppearances(gender);
    getEditProfileOnboardingQuestions();
    NavigationService().pop();
  }

  Future<void> getEditProfileInterests() async {
    // showLoading();
    try {
      ApiResponse response = await _onboardingApiService.getInterest();
      //NavigationService().pop();
      if (response.isSuccess) {
        editProfileInterestList.value = InterestList.fromJson(response.data);
        //  NavigationService().push(page: PreferencesScreen.path);
      } else {
        showError(response.message ?? "Failed to get Interests");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }

  Future<void> getEditProfilePhysicalAppearances(String gender) async {
    // showLoading();
    try {
      ApiResponse response =
          await _onboardingApiService.getPhysicalAppearances(gender);
      //  NavigationService().pop();
      if (response.isSuccess) {
        editProfilePhysicalAppearanceList.value =
            PhysicalAppearanceList.fromJson(response.data);
      } else {
        showError(response.message ?? "Failed to get Physical Appearances");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }

  Future<void> getEditProfileOnboardingQuestions() async {
    //showLoading();

    try {
      ApiResponse response =
          await _onboardingApiService.getOnboardingQuestions();
      // NavigationService().pop();
      if (response.isSuccess) {
        editProfileQuestionsList.value =
            response.data.map<Question>((q) => Question.fromJson(q)).toList();
        //NavigationService().push(page: OnboardingScreenQuestions.path);
      } else {
        showError(response.message ?? "Failed to get Questions");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }

  Future<void> updateUserProfile() async {
    var preferencePayload = {
      ...interestPayload,
      ...physicalAppearancePayload,
      ...questionPayload
    };

    preferencePayload.forEach((key, value) {
      print('KeyHere: $key, ValueHere: $value');
    });

    //   questionPayload.forEach((key, value) {
    //   print('Key: $key, Value: $value');
    // });


    try {
      log("Preference Payload: $preferencePayload");
      ApiResponse response =
          await _profileApiService.updateUserProfile(preferencePayload);
      // NavigationService().pop();
      if (response.isSuccess) {
        print(response.data.toString());
        //NavigationService().push(page: OnboardingScreenQuestions.path);
      } else {
        showError(response.message ?? "Failed to get Questions");
      }
    } catch (e, trace) {
      NavigationService().pop();
      showError("An error occurred: $e, $trace");
    }
  }
}
