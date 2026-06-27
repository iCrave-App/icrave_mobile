import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/auth/domain/service/auth_service.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/email_screen.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/first_name.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/interest_type.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/otp_screen.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferred_distance.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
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
    /*
    showLoading();
    Timer(Duration(seconds: 2), (){
      NavigationService().pop();
      NavigationService().push(page: OtpScreen.path);
      showSuccess("OTP sent");
    });
    */
    showLoading();
    try {
      print("Calling api.....");
      ApiResponse response = await _apiService.phoneLogin(_phoneLoginPayload());
      NavigationService().pop();
      if (response.isSuccess) {
        _verificationKey = response.data["verificationKey"];
        NavigationService().push(page: OtpScreen.path);
      } else {
        showError(response.message ?? "Login failed");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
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

        if (userData.hasCompletedProfile) {
          await fetchRTMToken(userData);
        } else {
          NavigationService().push(page: EmailScreen.path);
        }

        showSuccess("Phone verified successfully");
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
      ApiResponse response = await _apiService.logOut();
      NavigationService().pop();
      if (response.isSuccess) {
        showSuccess("Logged out successfully");
      } else {
        // showError(response.message ?? "Logout failed");
        showSuccess("Logged out successfully");
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        clearAccessTokenPreferences(_secureStorageService);
        GETT.Get.offAll(() => MainLogin());
      });
    } catch (e) {
      NavigationService().pop();
      // showError("An error occurred: $e");
      print("An error occurred: $e");
      showSuccess("Logged out successfully");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        clearAccessTokenPreferences(_secureStorageService);
        GETT.Get.offAll(() => MainLogin());
      });
    }
  }

  Future<void> googleAuth() async {
    try {
      final googleSignIn = GoogleSignIn(
        serverClientId: CraveConstants.googleServerClientId,
        scopes: ['email', 'profile', 'openid'],
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return; // user cancelled

      final googleAuthentication = await googleUser.authentication;
      final accessToken = googleAuthentication.accessToken;
      if (accessToken == null) {
        showError("Failed to retrieve Google access token");
        return;
      }

      showLoading();

      // Try login; fall back to register for new users
      ApiResponse response = await _apiService.socialAuth(
        CraveEndpoints.googleLogin,
        {'accessToken': accessToken},
      );

      if (!response.isSuccess) {
        final nameParts = (googleUser.displayName ?? '').split(' ');
        response = await _apiService.socialAuth(
          CraveEndpoints.googleRegister,
          {
            'accessToken': accessToken,
            'firstName': nameParts.isNotEmpty ? nameParts.first : '',
            'lastName': nameParts.length > 1 ? nameParts.skip(1).join(' ') : '',
            'pin': '12345',
          },
        );
      }

      NavigationService().pop();

      if (response.isSuccess) {
        await _handleSocialAuthSuccess(response);
      } else {
        showError(response.message ?? "Google Sign In failed");
      }
    } catch (e) {
      showError("An error occurred: $e");
    }
  }

  Future<void> appleAuth() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final idToken = credential.identityToken;
      if (idToken == null) {
        showError("Failed to retrieve Apple Identity Token");
        return;
      }

      showLoading();

      // Try login; fall back to register for new users
      ApiResponse response = await _apiService.socialAuth(
        CraveEndpoints.appleLogin,
        {'accessToken': idToken},
      );

      if (!response.isSuccess) {
        response = await _apiService.socialAuth(
          CraveEndpoints.appleRegister,
          {
            'accessToken': idToken,
            'firstName': credential.givenName ?? '',
            'lastName': credential.familyName ?? '',
            'pin': '12345',
          },
        );
      }

      NavigationService().pop();

      if (response.isSuccess) {
        await _handleSocialAuthSuccess(response);
      } else {
        showError(response.message ?? "Apple Sign In failed");
      }
    } catch (e) {
      showError("An error occurred: $e");
    }
  }

  Future<void> _handleSocialAuthSuccess(ApiResponse response) async {
    try {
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

      if (userData.hasCompletedProfile) {
        await fetchRTMToken(userData);
      } else {
        NavigationService().push(page: EmailScreen.path);
      }
    } catch (e) {
      showError("Failed to complete sign in: $e");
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
