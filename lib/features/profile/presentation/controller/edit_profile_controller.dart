import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart' as DIO;
import 'package:http/http.dart' as htt;
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/onboarding/data/interest_list.dart';
import 'package:icrave_mobile/features/onboarding/data/physical_appearance.dart';
import 'package:icrave_mobile/features/onboarding/data/question.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service.dart';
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

  var editProfilePhysicalAppearanceList =
      PhysicalAppearanceList(physicalAppearances: []).obs;

  final OnboardingService _onboardingApiService = Get.find<OnboardingService>();
  final ProfileService _profileApiService = Get.find<ProfileService>();
  Map<String, dynamic> interestPayload = {};
  Map<String, dynamic> physicalAppearancePayload = {};
  Map<String, dynamic> questionPayload = {};
  final ChatService _chatService = Get.find<ChatService>();
  SecureStorageService _secureStorageService = SecureStorageService();

  RxList<Question> editProfileQuestionsList = <Question>[].obs;

  final double _maxSizeMB = 20.0;

  final RxList<XFile?> images = List<XFile?>.generate(9, (index) => null).obs;
  // 9 placeholders

  final ImagePicker _picker = ImagePicker();

  void loadEditProfile(String gender) {
    showLoading();
    getEditProfileInterests();
    getEditProfilePhysicalAppearances(gender);
    getEditProfileOnboardingQuestions();
    NavigationService().pop();
  }

  Future<void> loadImagesFromUrls(
      List<String> urls, RxList<XFile?> images) async {
    for (int i = 0; i < urls.length && i < 9; i++) {
      final xfile = await urlToXFile(urls[i]);
      images[i] = xfile; // Replace placeholder with actual image
    }

    images.refresh(); // Notify listeners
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
    showLoading();

    List<DIO.MultipartFile> multiPartImages = await convertImagesToMultipart();

    var preferencePayload = {
      ...interestPayload,
      ...physicalAppearancePayload,
      ...questionPayload
    };

    preferencePayload.forEach((key, value) {
      print('KeyHere: $key, ValueHere: $value');
    });

    DIO.FormData formData = DIO.FormData.fromMap(preferencePayload);
    formData.files.addAll(
      multiPartImages.map((file) => MapEntry('images', file)).toList(),
    );

    try {
      log("Preference Payload: $preferencePayload");
      ApiResponse response =
          await _profileApiService.updateUserProfile(formData);
      // NavigationService().pop();
      if (response.isSuccess) {
        print("datttaaaa?????${response.data.toString()}");
        UserData freshUserData = UserData.fromJson(response.data);
        updatePrefUserData(freshUserData);
        NavigationService().pop();

        Get.offNamedUntil(
                      EditProfileScreen.path,
                      (route) => route.settings.name == DashboardScreen.path,
                    );

        //NavigationService().push(page: OnboardingScreenQuestions.path);
      } else {
        showError(response.message ?? "Failed to Update User");
      }
    } catch (e, trace) {
      NavigationService().pop();
      showError("An error occurred: $e, $trace");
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

  updatePrefUserData(UserData user) async {
    showLoading();

    try {
      ApiResponse response = await _chatService.fetchRtmToken();

      NavigationService().pop();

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
        user = Get.put<UserData>(user); // Ensure the user object is updated in GetX

        print(
            "user other data ${user.toJson()}"); // Step 4: Print to debug and check the user data
      } else {
        showError(response.message ?? "Error Occurred");
      }
    } catch (e) {
      NavigationService().pop();

      showError("An error occurred: $e");
    }
  }
}
