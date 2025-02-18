import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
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
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo_impl.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service_impl.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen2.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/local_storage/storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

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

    Get.put<AuthRepo>(AuthRepoImpl(Get.find<Api>(), secureStorageService));

    Get.put<AuthService>(
        AuthServiceImpl(Get.find<AuthRepo>(), secureStorageService));

    Get.put(AuthController());

    Get.put<OnboardingRepo>(OnboardingRepoImpl(Get.find<Api>()));

    Get.put<OnboardingService>(
        OnboardingServiceImpl(Get.find<OnboardingRepo>()));

    Get.put(OnboardingController());

    Get.put(AgoraChatService());
    Get.put<MessageRepository>(MessageRepositoryImpl());
    Get.put<MessageService>(MessageServiceImpl(Get.find<MessageRepository>()));
  }

  void loadSecondSplash() {
    Timer(const Duration(seconds: 3), () {
      NavigationService().push(page: SplashScreen2.path);
    });
  }


  goToNextScreen() async{

  bool hasLoggedIn= await  secureStorageService.getBooleanValue(CraveConstants.hasLoggedIn);
  String authToken= await secureStorageService.getStringValue(CraveConstants.accessToken);
  String refreshToken= await secureStorageService.getStringValue(CraveConstants.refreshToken);
  String userData= await secureStorageService.getStringValue(CraveConstants.userData);




    Timer(const Duration(seconds: 3), () {

      if(!hasLoggedIn || authToken.isEmpty || refreshToken.isEmpty || userData.isEmpty ){
        NavigationService().push(page: MainLogin.path);
      }else{
        NavigationService().push(page: DashboardScreen.path);
      }

    });
  }
}
