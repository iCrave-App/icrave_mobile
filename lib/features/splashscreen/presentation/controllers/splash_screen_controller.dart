import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo_impl.dart';
import 'package:icrave_mobile/features/auth/domain/service/auth_service.dart';
import 'package:icrave_mobile/features/auth/domain/service/auth_service_impl.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo_impl.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service_impl.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen2.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/local_storage/storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

class SplashScreenController extends GetxController {
  @override
  void onInit() {
    registerApi();
    super.onInit();
  }

  registerApi() {
    SecureStorageService secureStorageService = SecureStorageService();

    Get.put<Api>(Api(Dio()));

    // auth repos

    Get.put<AuthRepo>(AuthRepoImpl(Get.find<Api>(), secureStorageService));

    Get.put<AuthService>(
        AuthServiceImpl(Get.find<AuthRepo>(), secureStorageService));

    Get.put(AuthController());



    Get.put<OnboardingRepo>(OnboardingRepoImpl(Api(Dio())));

    Get.put<OnboardingService>(
        OnboardingServiceImpl(Get.find<OnboardingRepo>()));

    Get.put(OnboardingController());


  }

  void loadSecondSplash() {
    Timer(const Duration(seconds: 3), () {
      NavigationService().push(page: SplashScreen2.path);
    });
  }
}
