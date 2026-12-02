import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/auth/domain/service/auth_service.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/welcome_intro.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/first_name.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/interest_type.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/otp_screen.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferred_distance.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

import 'package:flutter/material.dart';

import '../../../../utils/utilities/string_utils.dart';
import '../screens/main_login.dart';
import 'package:get/get.dart' as GETT;

class AuthController extends GetxController {
  final AuthService _apiService = Get.find<AuthService>();
  final ChatService _chatService = Get.find<ChatService>();
  SecureStorageService _secureStorageService = SecureStorageService();

  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  // Define controllers
  final emailController = TextEditingController();

  // Reactive slider value
  RxDouble sliderValue = 90.0.obs;

  RxString phoneError = "".obs;
  RxString emailError = "".obs;
  RxString otpError = "".obs;
  String? _verificationKey;

  RxString countryCode = "".obs;

  clearEmailError(_) => emailError.value = "";
  clearPhoneError(_) => phoneError.value = "";
  clearOtpError(_) => otpError.value = "";

  @override
  void onClose() {
    // Dispose controllers
    emailController.dispose();
    phoneController.dispose();
    otpController.dispose();

    super.onClose();
  }

  // Validate inputs
  String? validateEmail(String email) {
    if (!GetUtils.isEmail(email)) {
      return "Enter a valid email address";
    }
    return null;
  }

  String? validatePhone(String phone) {
    if (phone.isEmpty || !GetUtils.isPhoneNumber(phone)) {
      return "Enter a valid phone number";
    }
    return null;
  }

  String? validateNotEmpty(String value, String fieldName) {
    if (value.isEmpty) {
      return "$fieldName cannot be empty";
    }
    return null;
  }

  phoneValidation() {
    String? phoneError1 =
        validateNotEmpty(phoneController.text, "Phone number");
    String? phoneError2 = validatePhone(phoneController.text);

    if (phoneError1 != null) {
      phoneError.value = phoneError1;
      return;
    } else if (phoneError2 != null) {
      phoneError.value = phoneError2;
      return;
    } else {
      phoneError.value = "";
      phoneLogin();
    }
  }

  emailValidation() {
    String? emailError1 = validateNotEmpty(emailController.text, "Email");
    String? emailError2 = validateEmail(emailController.text);

    print("Email Error ${emailError2}");

    if (emailError1 != null) {
      emailError.value = emailError1;
      return;
    } else if (emailError2 != null) {
      print("email error2");
      emailError.value = emailError2;
      return;
    } else {
      emailError.value = "";
      goToFirstNameScreen();
    }
  }

  otpValidation() {
    String? otpError1 = validateNotEmpty(otpController.text, "OTP");

    if (otpError1 == null) {
      otpError.value = "";
      verifyPhone();
    } else {
      otpError.value = otpError1;
      return;
    }
  }

  // API Methods
  Future<void> phoneLogin() async {
    showLoading();
    try {
      ApiResponse response = await _apiService.phoneLogin(_phoneLoginPayload());

      if (!response.isSuccess && (response.statusCode ?? 0) == 0) {
        // Network/cold-start failure — wait and retry once automatically
        showSuccess("Server is starting up, retrying…");
        await Future.delayed(const Duration(seconds: 8));
        response = await _apiService.phoneLogin(_phoneLoginPayload());
      }

      hideLoading();

      if (response.isSuccess) {
        _verificationKey = response.data["verificationKey"];
        NavigationService().push(page: OtpScreen.path);
      } else {
        showError(response.message ?? "Login failed. Please try again.");
      }
    } catch (e) {
      hideLoading();
      showError("Unable to connect. Please check your connection and try again.");
    }
  }

  Future<void> verifyPhone() async {
/*
    showLoading();
    Timer(Duration(seconds: 2), (){
      NavigationService().pop();
      NavigationService().push(page: EmailScreen.path);
      showSuccess("verification Successful");
    });
*/

    showLoading();

    try {
      ApiResponse response = await _apiService.verifyPhone(verifyPhonePayload());

      NavigationService().pop();

      otpController.clear();

      if (response.isSuccess) {
        UserData userData = UserData.fromJson(response.data["user"]);
        log("tHIS IS user Data ${userData.toString()}");

        final tokens = response.data["tokens"];
        if (tokens != null) {
          await setAuthenticationToken(
            _secureStorageService,
            tokens["accessToken"],
            tokens["refreshToken"],
          );
          await setUpTokens(_secureStorageService);
        }

        if (Get.isRegistered<NotificationsController>()) {
          Get.find<NotificationsController>().loginUserToOneSignal(userData.id);
        }

        if (userData.hasCompletedProfile) {
          await fetchRTMToken(userData);
        } else {
          showSuccess("Phone verified successfully");
          NavigationService().push(page: WelcomeIntro.path);
        }
      } else {
        showError(response.message ?? "Verification failed");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }

  Future<void> logOut() async {
    showLoading();
    try {
      await _apiService.logOut();
    } catch (e) {
      print("Logout error (proceeding anyway): $e");
    } finally {
      NavigationService().pop();
      clearAccessTokenPreferences(_secureStorageService);
      GETT.Get.offAll(() => MainLogin());
    }
  }

  Future<void> _completeSocialAuthSession(
      ApiResponse response, String providerLabel) async {
    UserData userData = UserData.fromJson(response.data["user"]);
    final tokens = response.data["tokens"];
    if (tokens != null) {
      await setAuthenticationToken(
        _secureStorageService,
        tokens["accessToken"],
        tokens["refreshToken"],
      );
      await setUpTokens(_secureStorageService);
    }

    if (Get.isRegistered<NotificationsController>()) {
      Get.find<NotificationsController>().loginUserToOneSignal(userData.id);
    }

    if (userData.hasCompletedProfile) {
      await fetchRTMToken(userData);
    } else {
      showSuccess("$providerLabel sign-in successful");
      NavigationService().push(page: WelcomeIntro.path);
    }
  }

  Future<void> googleAuth() async {
    showLoading();
    try {
      final payload = await googleAuthPayload();

      if (payload == null) {
        NavigationService().pop();
        showError("Google authentication was canceled or failed.");
        return;
      }

      ApiResponse response = await _apiService.googleAuth(payload);

      NavigationService().pop();

      if (response.isSuccess) {
        await _completeSocialAuthSession(response, "Google");
      } else {
        showError(response.message ?? "Google authentication failed");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }

  Future<String?> initializeGoogleAuth() async {
    final serverClientId = CraveConstants.googleServerClientId;
    final GoogleSignIn googleSignIn = GoogleSignIn(
      scopes: ['email', 'profile'],
      serverClientId: serverClientId.isNotEmpty ? serverClientId : null,
    );

    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

    if (googleUser == null) {
      return null;
    }

    return googleUser.serverAuthCode;
  }

  Future<void> appleAuth() async {
    showLoading();
    try {
      final payload = await appleAuthPayload();
      if (payload == null) {
        NavigationService().pop();
        showError("Apple Sign In was canceled or failed.");
        return;
      }
      ApiResponse response = await _apiService.appleAuth(payload);
      NavigationService().pop();
      if (response.isSuccess) {
        await _completeSocialAuthSession(response, "Apple");
      } else {
        showError(response.message ?? "Apple Sign In failed");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }

  Future<Map<String, dynamic>?> appleAuthPayload() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      if (credential.identityToken == null || credential.identityToken!.isEmpty) {
        return null;
      }
      return {
        "identityToken": credential.identityToken,
        "authorizationCode": credential.authorizationCode,
        if (credential.givenName != null) "firstName": credential.givenName,
        if (credential.familyName != null) "lastName": credential.familyName,
        if (credential.email != null) "email": credential.email,
      };
    } catch (e) {
      print('Apple Auth Payload Error: $e');
      return null;
    }
  }

  fetchRTMToken(UserData user) async {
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

        // Set hasLoggedIn to true for returning users
        await _secureStorageService.setBooleanValue(
            CraveConstants.hasLoggedIn, true);

        // Check if UserData is registered in GetX, delete it if it is
        if (Get.isRegistered<UserData>()) {
          Get.delete<UserData>();
        }

        // Step 3: Put the updated user object into GetX
        user = Get.put<UserData>(
            user); // Ensure the user object is updated in GetX

        print(
            "user other data ${user.toJson()}"); // Step 4: Print to debug and check the user data

        // Navigate to the dashboard
        NavigationService().push(page: DashboardScreen.path);
      } else {
        showError(response.message ?? "Error Occurred");
      }
    } catch (e) {
      NavigationService().pop();

      showError("An error occurred: $e");
    }
  }

  void goToFirstNameScreen() {
    NavigationService().push(page: FirstNameScreen.path);
  }

  // Payload Builders
  Map<String, dynamic> _phoneLoginPayload() {
    return {
      "countryCode": countryCode.value,
      "phoneNumber": phoneController.text.trim(),
    };
  }

  Map<String, dynamic> resendEmailVerificationPayload() {
    return {
      "email": emailController.text.trim(),
    };
  }

  Future<Map<String, dynamic>?> googleAuthPayload() async {
    try {
      final serverAuthCode = await initializeGoogleAuth();

      if (serverAuthCode == null) {
        return null; // User cancelled or error happened
      }

      return {
        "serverAuthCode": serverAuthCode,
      };
    } catch (e) {
      print('Google Auth Payload Error: $e');
      return null;
    }
  }

  Map<String, dynamic> logOutPayload() {
    return {};
  }

  Map<String, dynamic> verifyPhonePayload() {
    return {
      "verificationKey": _verificationKey ?? "",
      "otp": otpController.text.trim(),
    };
  }

  updatePushToken(String token) async {
    try {
      final payload = {
        "pushToken": token,
      };

      ApiResponse response = await _apiService.updatePushToken(payload);

      if (response.isSuccess) {
        print("Push token updated successfully");
      } else {
        print("Failed to update push token: ${response.message}");
      }
    } catch (e) {
      print("An error occurred while updating push token: $e");
    }
  }
}
