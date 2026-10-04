import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo_impl.dart';
import 'package:icrave_mobile/features/auth/domain/service/auth_service.dart';
import 'package:icrave_mobile/features/auth/domain/service/auth_service_impl.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/main_login.dart';
import 'package:icrave_mobile/features/blind_date/domain/repository/blind_date_repo_impl.dart';
import 'package:icrave_mobile/features/blind_date/presentation/controllers/blind_date_controller.dart';
import 'package:icrave_mobile/features/chat/domain/repository/chat_repository.dart';
import 'package:icrave_mobile/features/chat/domain/repository/impl/chat_repository_impl.dart';
import 'package:icrave_mobile/features/chat/domain/repository/impl/message_repository_impl.dart';
import 'package:icrave_mobile/features/chat/domain/repository/message_repository.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service_impl.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service_impl.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/video_call_invitation_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/voice_call_invitation_controller.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_repo/matches_repo.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_repo/matches_repo_impl.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service_impl.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_repo/for_you_repo.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_repo/for_you_repo_impl.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_service/for_you_service.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_service/for_you_service_impl.dart';
import 'package:icrave_mobile/features/notifications/domain/repository/notifications_repo_impl.dart';
import 'package:icrave_mobile/features/notifications/domain/service/notification_service_impl.dart';
import 'package:icrave_mobile/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo_impl.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service_impl.dart';
import 'package:icrave_mobile/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:icrave_mobile/features/payment/domain/repository/payment_repo.dart';
import 'package:icrave_mobile/features/payment/domain/repository/payment_repo_impl.dart';
import 'package:icrave_mobile/features/payment/domain/service/payment_service.dart';
import 'package:icrave_mobile/features/payment/domain/service/payment_service_impl.dart';
import 'package:icrave_mobile/features/explore/domain/service/flash_cravings_service.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/live_audio_controller.dart';
import 'package:icrave_mobile/features/profile/domain/repository/profile_repo.dart';
import 'package:icrave_mobile/features/profile/domain/repository/profile_repo_impl.dart';
import 'package:icrave_mobile/features/profile/domain/service/profile_service.dart';
import 'package:icrave_mobile/features/profile/domain/service/profile_service_impl.dart';
import 'package:icrave_mobile/features/rooms/domain/repo/rooms_repo.dart';
import 'package:icrave_mobile/features/rooms/domain/repo/rooms_repo_impl.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service_impl.dart';
import 'package:icrave_mobile/features/rooms/presentation/controller/rooms_controller.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen2.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/jwt_decoder.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/local_storage/storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../blind_date/domain/repository/blind_date_repo.dart';
import '../../../blind_date/domain/service/blind_date_service.dart';
import '../../../blind_date/domain/service/blind_date_service_impl.dart';
import '../../../notifications/domain/repository/notifications_repo.dart';
import '../../../notifications/domain/service/notification_service.dart';

class SplashScreenController extends GetxController {
  late final SecureStorageService secureStorageService;

  @override
  void onInit() {
    print("##########  calling SplashScreen controller");
    registerApi();
    super.onInit();
  }

  registerApi() {
    secureStorageService = SecureStorageService();

    Get.put<UserData>(UserData.empty());

    Get.put<Api>(Api(Dio()));

    // auth repos

    Get.put<AuthRepo>(AuthRepoImpl(Get.find<Api>()));

    Get.put<AuthService>(
        AuthServiceImpl(Get.find<AuthRepo>(), secureStorageService));

    Get.put<ChatRepository>(
      ChatRepositoryImpl(
        api: Get.find<Api>(),
      ),
    );
    Get.put<ChatService>(
      ChatServiceImpl(
        Get.find<ChatRepository>(),
      ),
    );
    Get.put<VoiceCallInvitationController>(VoiceCallInvitationController(),
        permanent: true);
    Get.put<VideoCallInvitationController>(VideoCallInvitationController(),
        permanent: true);
    Get.put<SoundService>(SoundService(), permanent: true);

    Get.put<MessageRepository>(MessageRepositoryImpl(Get.find<Api>()));
    Get.put<MessageService>(MessageServiceImpl(Get.find<MessageRepository>()));

    Get.put(AuthController());

    Get.put<OnboardingRepo>(OnboardingRepoImpl(Get.find<Api>()));

    Get.put<OnboardingService>(
        OnboardingServiceImpl(Get.find<OnboardingRepo>()));

    Get.put(OnboardingController());

    Get.put<MatchesRepo>(MatchesRepoImpl(Get.find<Api>()));
    Get.put<MatchesService>(MatchesServiceImpl(Get.find<MatchesRepo>()));

    Get.put<ForYouRepo>(ForYouRepoImpl(Get.find<Api>()));
    Get.put<ForYouService>(ForYouServiceImpl(Get.find<ForYouRepo>()));

    Get.put<BlindDateRepo>(BlindDateRepoImpl(api: Get.find<Api>()));
    Get.put<BlindDateService>(BlindDateServiceImpl(Get.find<BlindDateRepo>()));
    Get.put(BlindDateController());

    Get.put<RoomsRepo>(RoomsRepoImpl(Get.find<Api>()));
    Get.put<RoomsService>(RoomsServiceImpl(Get.find<RoomsRepo>()));

    Get.put<ProfileRepo>(ProfileRepoImpl(api: Get.find<Api>()));
    Get.put<ProfileService>(ProfileServiceImpl(Get.find<ProfileRepo>()));

    Get.put<PaymentRepo>(PaymentRepoImpl( Get.find<Api>()));
    Get.put<PaymentService>(PaymentServiceImpl(Get.find<PaymentRepo>()));


    Get.put<FlashCravingsService>(FlashCravingsServiceImpl(Get.find<Api>()), permanent: true);
    Get.put<LiveAudioController>(LiveAudioController(), permanent: true);

    Get.put<NotificationsRepo>(NotificationsRepoImpl(api: Get.find<Api>()));
    Get.put<NotificationService>(
        NotificationServiceImpl(Get.find<NotificationsRepo>()));
    Get.put(NotificationsController());
    _warmUpServer();
    requestAllPermissions();
  }

  Future<void> _warmUpServer() async {
    try {
      await Dio().get(CraveEndpoints.states);
    } catch (_) {}
  }

  void loadSecondSplash() {
    Timer(const Duration(seconds: 3), () {
      NavigationService().push(page: SplashScreen2.path);
    });
  }

  goToNextScreen() async {
    await setUpTokens(secureStorageService);

    bool hasLoggedIn =
        await secureStorageService.getBooleanValue(CraveConstants.hasLoggedIn);

    String userData =
        await secureStorageService.getStringValue(CraveConstants.userData);

/*
    print("##########  registering UserData ctrl");
    UserData? user= userData.isNotEmpty ? Get.put(UserData.fromJson(jsonDecode(userData)), permanent: true) : null;


    print("User ${user!.toJson()}");

 */

    if (userData.isEmpty) {
      clearAccessTokenPreferences(secureStorageService);
      NavigationService().pushUntil(page: MainLogin.path);
      return;
    }

    // Attempt to parse and register UserData
    UserData user;

    try {
      user = UserData.fromJson(jsonDecode(userData));
      if (Get.isRegistered<UserData>()) {
        Get.delete<UserData>();
      }
      Get.put<UserData>(user);
      if (Get.isRegistered<NotificationsController>()) {
        Get.find<NotificationsController>().loginUserToOneSignal(user.id);
      }
    } catch (e) {
      // If parsing fails, clear tokens and navigate to login.
      print("Error parsing user data: $e");
      clearAccessTokenPreferences(secureStorageService);
      NavigationService().pushUntil(page: MainLogin.path);
      return;
    }

    bool refreshTokenExpired = isExpired(CraveConstants.refreshTokenExpiryData);

    print("User ${user!.toJson()}");

    Timer(const Duration(seconds: 3), () async {
      if (!hasLoggedIn ||
          CraveConstants.accessTokenData.isEmpty ||
          CraveConstants.refreshTokenData.isEmpty ||
          refreshTokenExpired ||
          user == null ||
          user.rtmToken == "" ||
          !user.hasCompletedProfile) {
        clearAccessTokenPreferences(secureStorageService);
        NavigationService().pushUntil(page: MainLogin.path);
      } else {
        // Get.put(UserData.fromJson(jsonDecode(userData)),permanent: true);
        NavigationService().pushUntil(page: DashboardScreen.path);
      }
    });
  }

  // List list = [1, 2, 4];
  // findeven() {
  //   final evens = list.where((n) => n.isEven).toList();
  //   return evens;
  // }
  /*

  Future<void> goToNextScreen() async {
    try {
      // Set up tokens first
      await setUpTokens(secureStorageService);

      // Retrieve stored flags and user data
      bool hasLoggedIn =
      await secureStorageService.getBooleanValue(CraveConstants.hasLoggedIn);
      String userData = await secureStorageService.getStringValue(CraveConstants.userData);

      // If no user data is available, go to login immediately.
      if (userData.isEmpty) {
        clearAccessTokenPreferences(secureStorageService);
        NavigationService().push(page: MainLogin.path);
        return;
      }

      // Attempt to parse and register UserData
      UserData user;
      try {
        user = UserData.fromJson(jsonDecode(userData));
        // Register only if not already registered.
        if (!Get.isRegistered<UserData>()) {
          Get.put<UserData>(user, permanent: true);
        }
      } catch (e) {
        // If parsing fails, clear tokens and navigate to login.
        print("Error parsing user data: $e");
        clearAccessTokenPreferences(secureStorageService);
        NavigationService().push(page: MainLogin.path);
        return;
      }

      print("User ${user.toJson()}");

      // Check if the refresh token is expired.
      bool refreshTokenExpired = isExpired(CraveConstants.refreshTokenExpiryData);

      // Delay navigation for 3 seconds before checking further conditions.
      Timer(const Duration(seconds: 3), () async {
        // If any condition fails, clear tokens and navigate to login.
        if (!hasLoggedIn ||
            CraveConstants.accessTokenData.isEmpty ||
            CraveConstants.refreshTokenData.isEmpty ||
            refreshTokenExpired ||
            user.rtmToken!.isEmpty ||
            !user.hasCompletedProfile) {
          clearAccessTokenPreferences(secureStorageService);
          NavigationService().push(page: MainLogin.path);
        } else {
          // Otherwise, proceed to the dashboard.
          NavigationService().push(page: DashboardScreen.path);
        }
      });
    } catch (e, stackTrace) {
      print("Error in goToNextScreen: $e");
      print(stackTrace);
      // In case of any unexpected error, clear tokens and navigate to login.
      clearAccessTokenPreferences(secureStorageService);
      NavigationService().push(page: MainLogin.path);
    }
  }

   */

  Future<void> requestAllPermissions() async {
    final permissions = [
      Permission.location,
      Permission.microphone,
      if (Platform.isAndroid) Permission.storage,
      if (Platform.isAndroid) Permission.nearbyWifiDevices,
      if (Platform.isAndroid) Permission.phone,
    ];

    for (final permission in permissions) {
      try {
        final status = await permission.status;
        if (!status.isGranted) {
          final result = await permission.request();
          print("${permission.toString()} => $result");
        } else {
          print("${permission.toString()} already granted");
        }
      } catch (e) {
        print("${permission.toString()} error: $e");
      }
    }
  }
}
