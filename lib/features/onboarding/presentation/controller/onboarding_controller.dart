import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as DIO;
import 'package:icrave_mobile/utils/utilities/location_utils.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/onboarding/data/interest.dart';
import 'package:icrave_mobile/features/onboarding/data/interest_list.dart';
import 'package:icrave_mobile/features/onboarding/data/physical_appearance.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/birthday.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/education_bg.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/first_name.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/gender.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/interest_type.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/my_location.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/name_setup.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/onboarding_questions.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/picture_upload.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferences.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferred_distance.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../utils/constants/crave_constants.dart';

class OnboardingController extends GetxController {
  final OnboardingService _apiService = Get.find<OnboardingService>();
  SecureStorageService _secureStorageService = SecureStorageService();
  RxString interestString = RxString("");
  RxString genderString = RxString("");
  final birthdayController = TextEditingController();
  final firstnameController = TextEditingController();
  final educationController = TextEditingController();

  AuthController authCtrl = Get.find<AuthController>();

  InterestList interestList = InterestList(interests: []);
  PhysicalAppearanceList physicalAppearanceList =
      PhysicalAppearanceList(physicalAppearances: []);

  RxList<PhysicalAppearance> physicalAppearancesList =
      <PhysicalAppearance>[].obs;

  RxList<Interest> selectedList = <Interest>[].obs;

  RxList<Question> questionsList = <Question>[].obs;
  RxList<Question> answeredQuestionsList = <Question>[].obs;

  // Change this value for different size limits
  final double _maxSizeMB = 20.0;

  final RxList<XFile?> images =
      RxList.generate(6, (index) => null); // 6 placeholders

  final ImagePicker _picker = ImagePicker();

  Future<void> saveGenderLocally(String gender) async {
    await _secureStorageService.setStringValue(CraveConstants.gender, gender);
    debugPrint("gender saved locally $gender");
  }

  Future<void> selectImage(int index) async {
    // XFile? selectedImage =
    //     await ImagePicker().pickImage(source: ImageSource.gallery);
    //
    // if (selectedImage != null) {
    //   images[index] = selectedImage!;
    // }

    try {
      // Pick an image from the gallery
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile == null) return; // User canceled

      double fileSizeInMB = await checkImageSize(pickedFile);

      if (fileSizeInMB > _maxSizeMB) {
        showError('Image size exceeds 20MB');
        return;
      }

      images[index] = pickedFile!;
    } catch (e) {
      showError('Error selecting image: $e');
    }
  }

  Future<double> checkImageSize(XFile? selectedFile) async {
    // Convert to File and check its size

    File imageFile = File(selectedFile!.path);
    int fileSizeInBytes = await imageFile.length();
    return fileSizeInBytes / (1024 * 1024);
  }

  void removeImage(int index) {
    images[index] = null;
  }

  // Reactive slider value
  RxDouble sliderValue = 90.0.obs;
  String lat = "";
  String lon = "";
  String addr = "";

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
    //
    if (selectedList.any((item) => item.id == interest.id)) {
      selectedList.removeWhere((item) => item.id == interest.id);
      print('Removed: ${interest.name}');
    } else {
      if (selectedList.length <= 4) {
        selectedList.add(interest);
        print('Added: ${interest.name}');
      }
    }
    update();
  }

  bool checkSelected(Interest interest) {
    return selectedList.contains(interest);
  }

  onAppearanceSelected(PhysicalAppearance appearance) {
    if (physicalAppearancesList.any((item) => item.id == appearance.id)) {
      physicalAppearancesList.removeWhere((item) => item.id == appearance.id);
      print('Removed: ${appearance.name}');
    } else {
      if (physicalAppearancesList.length <= 4) {
        // Limit to 5 selections
        physicalAppearancesList.add(appearance);
        print('Added: ${appearance.name}');
      }
    }
    update();
  }

  bool checkSelectedAppearance(PhysicalAppearance appearance) {
    return physicalAppearancesList.contains(appearance);
  }

  onQuestionAnswerSelected(Question question, String answer) {
    final index = questionsList.indexWhere((q) => q.id == question.id);
    if (index != -1) {
      questionsList[index] =
          questionsList[index].copyWith(answer: answer); // Immutable update

      int answerIndex = answeredQuestionsList.indexWhere((p) {
        return p.id == questionsList[index].id;
      });

      if (answerIndex == -1) {
        answeredQuestionsList.add(questionsList[index]);
      } else {
        print("index $answerIndex");
        answeredQuestionsList.removeAt(answerIndex);
        answeredQuestionsList.insert(answerIndex, questionsList[index]);
      }
      update();
    }
  }

  checkSelectedAnswer(Question question, String answer) {
    print("$answer");
    return question.answer.value == answer;
  }

  void onQuestionAnswersSelected(Question question, String answer) {
    final index = questionsList.indexWhere((q) => q.id == question.id);
    if (index == -1) return;

    final current = questionsList[index];

    // Directly use the RxList
    final selectedAnswers = current.selectedAnswers;

    if (selectedAnswers.contains(answer)) {
      selectedAnswers.remove(answer);
    } else {
      if (selectedAnswers.length >= current.maxSelectable) {
        showError(
            "You can only select up to ${current.maxSelectable} options.");
        return;
      }
      selectedAnswers.add(answer);
    }

    // Add to answeredQuestionsList reactively
    final answerIndex =
        answeredQuestionsList.indexWhere((q) => q.id == question.id);
    if (answerIndex == -1) {
      answeredQuestionsList.add(current); // current already updated reactively
    } else {
      answeredQuestionsList[answerIndex] = current;
    }

    update();
  }

  bool checkSelectedAnswers(Question question, String answer) {
    return question.selectedAnswers.contains(answer);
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
      ApiResponse response = await _apiService
          .completeUserProfile(await _completeUserProfileData());
      NavigationService().pop();
      if (response.isSuccess) {
        // Set hasLoggedIn to true after successful profile completion
        await _secureStorageService.setBooleanValue(CraveConstants.hasLoggedIn, true);
        goToDashboard();
      } else {
        showError(response.message ?? "Profile set-up failed");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }

 Future<void> getOnboardingQuestions() async {
  try {
    ApiResponse response = await _apiService.getOnboardingQuestions();

    if (response.isSuccess) {
      questionsList.value =
          response.data
              .map<Question>((q) => Question.fromJson(q))
              .toList();
    } else {
      throw Exception(
          response.message ?? "Failed to get Questions");
    }
  } catch (e) {
    rethrow;
  }
}


 Future<void> getPhysicalAppearances() async {
  try {
    String gender =
        await _secureStorageService.getStringValue(CraveConstants.gender);

    ApiResponse response =
        await _apiService.getPhysicalAppearances(gender);

    if (response.isSuccess) {
      physicalAppearanceList =
          PhysicalAppearanceList.fromJson(response.data);
    } else {
      throw Exception(
          response.message ?? "Failed to get Physical Appearances");
    }
  } catch (e) {
    
    rethrow;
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
      NavigationService().pop();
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
      saveGenderLocally(genderString.value);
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
    if (lat.isNotEmpty || lon.isNotEmpty || addr.isNotEmpty) {
      NavigationService().push(page: EducationBgScreen.path);
    } else {
      showError("Invalid Location");
    }
  }

  Future<List<DIO.MultipartFile>> convertImagesToMultipart() async {
    final List<DIO.MultipartFile> imageFiles = await Future.wait(
      images.nonNulls.map((f) async {
        return DIO.MultipartFile.fromFile(
          f!.path,
          filename: f!.name,
        );
      }),
    );

    return imageFiles;
  }

  Future<DIO.FormData> _completeUserProfileData() async {
    List<DIO.MultipartFile> multiPartImages = await convertImagesToMultipart();

    Map<String, dynamic> data = {
      "firstName": firstnameController.text,
      "email": authCtrl.emailController.text,
      "objective": interestString.value,
      "preferredDistance": sliderValue.value,
      "gender": genderString.value,
      "dob": birthdayController.text,
      "longitude": lon,
      "latitude": lat,
      "address": addr,
      ...distillInterests(selectedList),
      ...distillOnboardingQuestions(answeredQuestionsList), 
      ...distillPhysicalAppearance(physicalAppearancesList),
    };

    DIO.FormData formData = DIO.FormData.fromMap(data);
    formData.files.addAll(
      multiPartImages.map((file) => MapEntry('images', file)).toList(),
    );

    return formData;
  }

  Map<String, String> distillInterests(List<Interest> interestList) {
    return interestList.asMap().map(
          (index, value) => MapEntry("interests[$index]", value.id!),
        );
  }

  Map<String, String> distillOnboardingQuestions(List<Question> questionsList) {
    Map<String, String> questions = {};

    for (int i = 0; i < questionsList.length; i++) {
      questions["answers[$i][questionId]"] = questionsList[i].id;
      questions["answers[$i][answer]"] = questionsList[i].answer.value;
    }

    return questions;
  }
Map<String, String> distillPhysicalAppearance(List<PhysicalAppearance> physicalAppearances) {
    return physicalAppearances.asMap().map(
          (index, value) => MapEntry("physicalAppearance[$index]", value.id!),
        );
  }


Future<void> goToOnboardingScreenQuestions() async {
  if (selectedList.length < 5) {
    showError("Please Select at least five Interests");
    return;
  }

  showLoading();

  try {
    await getPhysicalAppearances();
    await getOnboardingQuestions();

    hideLoading();

    NavigationService().push(page: OnboardingScreenQuestions.path);
  } catch (e) {
    hideLoading();
    showError(e.toString());
  }
}



  void goToFileUpload() {
    NavigationService().push(page: PictureUpload.path);
  }

  void goToDashboard() {
    NavigationService().push(page: DashboardScreen.path);
  }

  void goToPreferences() async {
    getInterests();
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    // Check for permissions.
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // When permissions are granted, get the current position.
    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  Future<String?> _getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isEmpty) return null;
      Placemark place = placemarks.first;
      return LocationUtils.formatPlacemark(place);
    } catch (e) {
      showError("No address available");
      return null;
    }
  }

  Future<void> getLocation() async {
    try {
      showLoading();
      Position position = await _determinePosition();
      String address = await _getAddressFromLatLng(position) ?? "";

      lat = position.latitude.toString();
      lon = position.longitude.toString();
      addr = address;

      // NavigationService().pop();
      if (Get.isDialogOpen ?? false) Get.back();

      goToEducationBg();
    } catch (e) {
      // NavigationService().pop();
      if (Get.isDialogOpen ?? false) Get.back();
      showError("Error:  ${e.toString()} ");
    }
  }

  void goToMyLocation() {
    NavigationService().push(page: MyLocation.path);
  }
}
