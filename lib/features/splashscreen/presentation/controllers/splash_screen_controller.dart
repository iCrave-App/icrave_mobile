import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo_impl.dart';
import 'package:icrave_mobile/features/auth/domain/service/auth_service.dart';
import 'package:icrave_mobile/features/auth/domain/service/auth_service_impl.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/main_login.dart';
import 'package:icrave_mobile/features/chat/domain/repository/impl/message_repository_impl.dart';
import 'package:icrave_mobile/features/chat/domain/repository/message_repository.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service_impl.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_repo/matches_repo.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_repo/matches_repo_impl.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service_impl.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo_impl.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service_impl.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen2.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/jwt_decoder.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/local_storage/storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';

class SplashScreenController extends GetxController {
  late final SecureStorageService secureStorageService;

  @override
  void onInit() {
    registerApi();
    super.onInit();
  }

  registerApi() {
    secureStorageService = SecureStorageService();

    Get.put<Api>(Api(Dio()));

    // auth repos

    Get.put<AuthRepo>(AuthRepoImpl(Get.find<Api>()));

    Get.put<AuthService>(
        AuthServiceImpl(Get.find<AuthRepo>(), secureStorageService));

    Get.put<MessageRepository>(MessageRepositoryImpl(Get.find<Api>()));

    Get.put<MessageService>(MessageServiceImpl(Get.find<MessageRepository>()));

    Get.put(AuthController());

    Get.put<OnboardingRepo>(OnboardingRepoImpl(Get.find<Api>()));

    Get.put<OnboardingService>(
        OnboardingServiceImpl(Get.find<OnboardingRepo>()));

    Get.put(OnboardingController());

    Get.put<MatchesRepo>(MatchesRepoImpl(Get.find<Api>()));
    Get.put<MatchesService>(MatchesServiceImpl(Get.find<MatchesRepo>()));
    Get.put<MessageRepository>(MessageRepositoryImpl(Get.find<Api>()));
  }

  void loadSecondSplash() {
    Timer(const Duration(seconds: 3), () {
      NavigationService().push(page: SplashScreen2.path);
    });
  }

  goToNextScreen() async {

    await setUpTokens(secureStorageService);

    bool hasLoggedIn = await secureStorageService.getBooleanValue(CraveConstants.hasLoggedIn);

    String userData = await secureStorageService.getStringValue(CraveConstants.userData);

  CraveConstants.user= userData.isNotEmpty ? UserData.fromJson(jsonDecode(userData)) : null;

    bool refreshTokenExpired =  isExpired(CraveConstants.refreshTokenExpiryData);


    Timer(const Duration(seconds: 3), () {
      if (!hasLoggedIn ||
              CraveConstants.accessTokenData.isEmpty ||
              CraveConstants.refreshTokenData.isEmpty ||
              refreshTokenExpired ||
          CraveConstants.user ==null || !CraveConstants.user!.hasCompletedProfile
           ) {
        clearAccessTokenPreferences(secureStorageService);
     NavigationService().push(page: MainLogin.path);
      } else {
        NavigationService().push(page: DashboardScreen.path);
      }
    });

  }
}
