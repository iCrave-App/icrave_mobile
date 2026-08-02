import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart' as DIO;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as htt;
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/onboarding/data/interest.dart';
import 'package:icrave_mobile/features/onboarding/data/interest_list.dart';
import 'package:icrave_mobile/features/onboarding/data/physical_appearance.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service.dart';
import 'package:icrave_mobile/features/payment/data/subscription_category.dart';
import 'package:icrave_mobile/features/payment/data/subscription_response.dart';
import 'package:icrave_mobile/features/payment/domain/service/payment_service.dart';
import 'package:icrave_mobile/features/profile/domain/service/profile_service.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class EditProfileController extends GetxController {
  var editProfileInterestList = InterestList(interests: []).obs;
  //final user = Get.find<UserData>().obs;

  var editProfilePhysicalAppearanceList =
      PhysicalAppearanceList(physicalAppearances: []).obs;

//  var paymentPlans =
//       SubscriptionResponse(, success: null, categories: []).obs;
  final OnboardingService _onboardingApiService = Get.find<OnboardingService>();
  final ProfileService _profileApiService = Get.find<ProfileService>();

  Map<String, dynamic> interestPayload = {};
  Map<String, dynamic> physicalAppearancePayload = {};
  Map<String, dynamic> questionPayload = {};
  final ChatService _chatService = Get.find<ChatService>();
  SecureStorageService _secureStorageService = SecureStorageService();

  RxList<Question> editProfileQuestionsList = <Question>[].obs;

  List<OnboardingResponse> userQuestionResponse = <OnboardingResponse>[].obs;
  RxString objective = "".obs;

  final double _maxSizeMB = 20.0;

  RxList<XFile?> images = List<XFile?>.filled(9, null, growable: false).obs;

  // 9 placeholders

  final ImagePicker _picker = ImagePicker();
  final TextEditingController bioController = TextEditingController();
  final RxInt bioCharCount = 0.obs;
  RxList<String> selectedInterestLabels = <String>[].obs;
  RxList<String> selectedPhysicalApppearanceLabels = <String>[].obs;

  Map<String, dynamic> userDataPayload = {};

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> loadUserDetails() async {
    // Load user interests (IDs)
//  selectedChips.value = user.value.interests;

    UserData? user = await getUserFromStorage();

    if (user != null) {
//load initail payload
      userDataPayload.addAll(buildIndexedMap("interests", user.interests));
      userDataPayload.addAll(
          buildIndexedMap("physicalAppearance", user.physicalAppearance));
      userDataPayload
          .addAll(buildQuestionPayloadFromResponses(user.onboardingResponses));

      userDataPayload.forEach((key, value) {
        print('Key: $key, Value: $value');
      });

      print(user.objective);
      user.onboardingResponses.forEach((res) {
        print(res.id);
        print(res.category);
        print(res.answer);
      });
      objective.value = user.objective;
      userQuestionResponse = user.onboardingResponses;

      // Initialize bio controller
      bioCharCount.value = bioController.text.length;

      // Convert to labelNames
      selectedInterestLabels.value = getSelectedInterestNames(
        user.interests,
      );
      selectedPhysicalApppearanceLabels.value =
          getSelectedPhysicalAppearancesNames(user.physicalAppearance);

      print("User interests: ${user.interests}");
      print(
          "Available interest IDs: ${editProfileInterestList.value.interests.map((e) => e.id)}");
    } else {
      print("nullll usseeeerrrrrr");
      print("nullll usseeeerrrrrr");
      print("nullll usseeeerrrrrr");
      print("nullll usseeeerrrrrr");
    }

    // selectedLabels.forEach((val){
    //   print("intereats nnaammmeee $val");

    // });

// var interest = buildIndexedMap("interests", selectedChips);
//    interest.forEach((key, value) {
//                       print('Key: $key, Value: $value');
//                     });
  }

  List<String> getSelectedInterestNames(List<String> idList) {
    return idList.map((id) {
      final interest = editProfileInterestList.value.interests.firstWhere(
        (i) => i.id == id,
        orElse: () => Interest(name: "Unknown"),
      );
      return interest.name ?? "Unnamed";
    }).toList();
  }

  List<String> getSelectedPhysicalAppearancesNames(List<String> idList) {
    return idList.map((id) {
      final appearance = editProfilePhysicalAppearanceList
          .value.physicalAppearances
          .firstWhere(
        (i) => i.id == id,
        orElse: () => PhysicalAppearance(name: "Unknown"),
      );
      return appearance.name ?? "Unnamed";
    }).toList();
  }

  Map<String, dynamic> buildQuestionPayloadFromResponses(
      List<OnboardingResponse> responses) {
    Map<String, dynamic> payload = {};

    for (int i = 0; i < responses.length; i++) {
      final response = responses[i];

      // Only add if answer is not empty
      if ((response.answer ?? "").trim().isNotEmpty) {
        payload['answers[$i][questionId]'] = response.id;
        payload['answers[$i][answer]'] = response.answer;
      }
    }

    return payload;
  }

  Map<String, dynamic> buildIndexedMap(String keyName, List<String> values) {
    Map<String, dynamic> result = {};

    for (int i = 0; i < values.length; i++) {
      result['$keyName[$i]'] = values[i];
    }

    return result;
  }

  Future<UserData?> getUserFromStorage() async {
    final jsonStr =
        await _secureStorageService.getStringValue(CraveConstants.userData);

    if (jsonStr != null) {
      final data = jsonDecode(jsonStr);
      return UserData.fromJson(data);
    }

    return null; // if no user is stored
  }

  List<String> getSelectedInterestId(List<String> selectNameList) {
    return editProfileInterestList.value.interests
        .where((interest) => selectNameList.contains(interest.name))
        .map((interest) => interest.id!)
        .toList();
  }

  List<String> getSelectedPhysicalAppearanceId(List<String> selectNameList) {
    return editProfilePhysicalAppearanceList.value.physicalAppearances
        .where((physicalAppearance) =>
            selectNameList.contains(physicalAppearance.name))
        .map((physicalAppearance) => physicalAppearance.id!)
        .toList();
  }

  Future<void> loadEditProfile(String gender) async {
    showLoading();
    try {
      await getEditProfileInterests();
      await getEditProfilePhysicalAppearances(gender);
      await getEditProfileOnboardingQuestions();
      await loadUserDetails();
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      NavigationService().pop();
    }
  }

  void setData() {
    // var in = user.interests;
  }

  Future<void> loadImagesFromUrls(
      List<String> urls, RxList<XFile?> images) async {
    if (urls.isEmpty) {
      print("⚠️ No images found. Skipping loadImagesFromUrls.");
      return; // just stop, nothing to load
    }

    for (int i = 0; i < urls.length && i < 9; i++) {
      try {
        final xfile = await urlToXFile(urls[i]);

        // Defensive check: make sure index exists in images list
        if (i < images.length) {
          images[i] = xfile;
        } else {
          images.add(xfile);
        }
      } catch (e) {
        print("❌ Failed to load image from ${urls[i]}: $e");
        // you can either skip or assign null
        if (i < images.length) {
          images[i] = null;
        }
      }
    }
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

  Future<void> updateUserProfile(
      Map<String, dynamic> payload, bool inProfileEditScreen) async {
    showLoading();

    List<DIO.MultipartFile> multiPartImages = await convertImagesToMultipart();

    // var preferencePayload = {
    //   ...interestPayload,
    //   ...physicalAppearancePayload,
    //   ...questionPayload
    // };

    payload.forEach((key, value) {
      print('KeyHere: $key, ValueHere: $value');
    });

    DIO.FormData formData = DIO.FormData.fromMap(payload);
    formData.files.addAll(
      multiPartImages.map((file) => MapEntry('images', file)).toList(),
    );

    try {
      log("Preference Payload: $payload");
      ApiResponse response =
          await _profileApiService.updateUserProfile(formData);
      // NavigationService().pop();
      if (response.isSuccess) {
        print("datttaaaa?????${response.data.toString()}");
        UserData freshUserData = UserData.fromJson(response.data);
        await updatePrefUserData(freshUserData);
        NavigationService().pop(); //close loader
        if (inProfileEditScreen) {
          //dont pop back again
        } else {
          NavigationService().pop(); // go back to edit profile screen
        }

        await loadUserDetails(); // fetch updated details
        showSuccess("User profile updated");

        // Get.offNamedUntil(
        //   EditProfileScreen.path,
        //   (route) => route.settings.name == DashboardScreen.path,
        // );

        //NavigationService().push(page: OnboardingScreenQuestions.path);
      } else {
        NavigationService().pop();
        showError(response.message ?? "Failed to Update User");
      }
    } catch (e, trace) {
      NavigationService().pop();
      showError("An error occurred: $e, $trace");
    }
  }

  Future<bool> uploadVerificationSelfie(XFile file) async {
    showLoading();
    try {
      DIO.FormData formData = DIO.FormData.fromMap({
        'image': await DIO.MultipartFile.fromFile(
          file.path,
          filename: file.name,
        ),
      });

      ApiResponse response = await _profileApiService.verifyLiveliness(formData);
      NavigationService().pop(); // Close loader

      if (response.isSuccess) {
        UserData freshUserData = UserData.fromJson(response.data);
        await updatePrefUserData(freshUserData);
        showSuccess("Selfie uploaded successfully! Pending admin approval.");
        return true;
      } else {
        showError(response.message ?? "Failed to upload selfie");
        return false;
      }
    } catch (e) {
      NavigationService().pop(); // Close loader
      showError("An error occurred during selfie upload: $e");
      return false;
    }
  }

  Future<bool> uploadVoiceBio(String filePath, int duration) async {
    showLoading();
    try {
      DIO.FormData formData = DIO.FormData.fromMap({
        'file': await DIO.MultipartFile.fromFile(
          filePath,
          filename: 'voice_bio.m4a',
        ),
        'duration': duration.toString(),
      });

      ApiResponse response = await _profileApiService.uploadVoiceBio(formData);
      NavigationService().pop(); // Close loader

      if (response.isSuccess) {
        UserData freshUserData = UserData.fromJson(response.data);
        await updatePrefUserData(freshUserData);
        showSuccess("Voice bio uploaded successfully!");
        return true;
      } else {
        showError(response.message ?? "Failed to upload voice bio");
        return false;
      }
    } catch (e) {
      NavigationService().pop(); // Close loader
      showError("An error occurred during voice bio upload: $e");
      return false;
    }
  }

  Future<void> selectImage(int index) async {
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
    images.refresh();
    updateUserProfile(userDataPayload, true);
  }

  Future<double> checkImageSize(XFile? selectedFile) async {
    // Convert to File and check its size

    File imageFile = File(selectedFile!.path);
    int fileSizeInBytes = await imageFile.length();
    return fileSizeInBytes / (1024 * 1024);
  }

  void removeImage(int index) {
    images[index] = null;
    images.refresh();
    updateUserProfile(userDataPayload, true);
  }

  Future<XFile?> urlToXFile(String imageUrl) async {
    try {
      final response = await htt.get(Uri.parse(imageUrl));

      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final filePath =
            '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        return XFile(file.path);
      }
    } catch (e) {
      print("Error converting URL to XFile: $e");
    }

    return null;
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

  String getUserAnswerForQuestion(String? questionId) {
    if (questionId == null) return "";

    final response = userQuestionResponse.firstWhere(
      (r) => r.id == questionId,
      orElse: () => OnboardingResponse(id: "", category: "", answer: ""),
    );

    return response.answer ?? "";
  }

  void updateCharCount(String text) {
    bioCharCount.value = text.length;
  }

  Future<void> saveBio() async {
    userDataPayload.addAll({'bio': bioController.text.trim()});
    //final bioPayload = ;
    await updateUserProfile(userDataPayload, true);
  }

  updatePrefUserData(UserData user) async {
    //  showLoading();

    try {
      ApiResponse response = await _chatService.fetchRtmToken();

      //   NavigationService().pop();

      if (response.isSuccess) {
        user.rtmToken = response.data; // Step 1: Update the RTM token

        print("[DEBUG] RTM TOKEN ${user.rtmToken}");

        // Step 2: Store the updated user object in secure storage
        await _secureStorageService.setStringValue(
            CraveConstants.userData, jsonEncode(user.toJson()));

        // Check if UserData is registered in GetX, delete it if it is
        if (Get.isRegistered<UserData>()) {
          Get.delete<UserData>();
        }

        // Step 3: Put the updated user object into GetX
        user = Get.put<UserData>(
            user); // Ensure the user object is updated in GetX

        print(
            "user other data ${user.toJson()}"); // Step 4: Print to debug and check the user data
      } else {
        showError(response.message ?? "Error Occurred");
      }
    } catch (e) {
      //    NavigationService().pop();

      showError("An error occurred: $e");
    }
  }
}
