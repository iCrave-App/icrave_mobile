import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

import '../../../../utils/services/backend/api_response_model.dart';
import '../../../../utils/services/local_storage/secure_storage_service.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/utilities/string_utils.dart';
import '../../../auth/presentation/screens/main_login.dart';
import '../../domain/service/profile_service.dart';

class SettingsController extends GetxController {
  RxBool isBlurred = false.obs;
  final ProfileService _apiService = Get.find<ProfileService>();
  SecureStorageService _secureStorageService = SecureStorageService();
  final emailController = TextEditingController();
  RxString emailError = "".obs;
  String? _verificationKey;
  clearEmailError(_) => emailError.value = "";

  @override
  void onClose() {
    // Dispose controllers
    emailController.dispose();

    super.onClose();
  }


  String? validateEmail(String email) {
    if (!GetUtils.isEmail(email)) {
      return "Enter a valid email address";
    }
    return null;
  }

  deleteUserAccount() async {
    showLoading();

    try {
      ApiResponse response = await _apiService.deleteUserAccount();

      NavigationService().pop();
      if (response.isSuccess) {
        clearAccessTokenPreferences(_secureStorageService);
        NavigationService().push(page: MainLogin.path);

        showSuccess(response.message ?? "Account Deleted Successfully");
        return true;
      } else {
        showError(response.message ?? "Failed to delete account");
        return false;
      }
    } catch (e, stackTrace) {
      NavigationService().pop();
      print(stackTrace);
      showError("An error occured: $e");
    }
  }
}
