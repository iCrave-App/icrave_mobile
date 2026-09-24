import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_enums.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/services/backend/api_response_model.dart';
import '../../../../utils/services/local_storage/secure_storage_service.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/widgets/dialogs.dart';
import '../../../blind_date/presentation/controllers/blind_date_controller.dart';
import '../../data/notifications_model.dart';
import '../../domain/service/notification_service.dart';
import '../screens/notifications_screen.dart';

class NotificationsController extends GetxController {
  final NotificationService _apiService = Get.find<NotificationService>();
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();
  final AuthController authController = Get.find<AuthController>();
  SecureStorageService _secureStorageService = SecureStorageService();

  final notifications = <NotificationModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final currentPage = 1.obs;
  final hasMore = true.obs;
  final notificationRead = false.obs;
  final allNotificationsRead = false.obs;
  final Rx<num> notificationCount = 0.obs;
  RxString dateId = ''.obs;
  RxString dateUserId = ''.obs;
  final int pageSize = 5;

  final RxString oneSignalPlayerId = ''.obs;
  final RxString oneSignalToken = ''.obs;
  final RxString fcmToken = ''.obs;
  final RxBool isTokenInitialized = false.obs;

  @override
  void onInit() {
    super.onInit();
    initializePushNotifications();
  }

  Future<void> initializePushNotifications() async {
    log('Initializing push notifications...');
    try {
      await _initializeOneSignal();
      await _getOneSignalPlayerId();
      await _getFCMToken();

      isTokenInitialized.value = true;
    } catch (e) {
      log('Error initializing push notifications: $e');
    }
  }

  Future<void> _initializeOneSignal() async {
    try {
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

      OneSignal.initialize("${CraveConstants.oneSignalId}");
      await OneSignal.Notifications.requestPermission(true);

      OneSignal.User.pushSubscription.addObserver((state) {
        log('OneSignal subscription changed: ${state.current.jsonRepresentation()}');
        if (state.current.id != null) {
          log('New OneSignal Player ID: ${state.current.id}');

          oneSignalPlayerId.value = state.current.id!;
          _getOneSignalPlayerId();
        }
      });
    } catch (e) {
      log('Error initializing OneSignal: $e');
    }
  }

  Future<void> _getOneSignalPlayerId() async {
    try {
      final playerId = OneSignal.User.pushSubscription.id;
      if (playerId != null && playerId.isNotEmpty) {
        oneSignalPlayerId.value = playerId;
        log('OneSignal Player ID: $playerId');
        log('OneSignal Token: ${OneSignal.User.pushSubscription.token}');
        await _sendTokenToBackend();
      } else {
        log('OneSignal Player ID not available yet');
      }
      if (OneSignal.User.pushSubscription.token != null) {
        oneSignalToken.value = OneSignal.User.pushSubscription.token!;
        if (oneSignalPlayerId.value.isEmpty) {
          await _sendTokenToBackend();
        }
      } else {
        log('OneSignal Token not available yet');
      }
    } catch (e) {
      log('Error getting OneSignal Player ID and token: $e');
    }
  }

  Future<void> _getFCMToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        fcmToken.value = token;
        log('FCM Token: $token');
      }

      // Listen for token refresh
      messaging.onTokenRefresh.listen((newToken) {
        fcmToken.value = newToken;
        log('FCM Token refreshed: $newToken');
        _sendTokenToBackend();
      });
    } catch (e) {
      log('Error getting FCM Token: $e');
    }
  }

  void loginUserToOneSignal(String userId) {
    if (userId.isNotEmpty) {
      try {
        OneSignal.login(userId);
        log('OneSignal user logged in: $userId');
      } catch (e) {
        log('Error logging in to OneSignal: $e');
      }
    }
  }

  Future<void> _sendTokenToBackend() async {
    try {
      // Must prioritize OneSignal Player ID UUID format required by backend OneSignal client
      String tokenToSend = oneSignalPlayerId.value.isNotEmpty
          ? oneSignalPlayerId.value
          : (fcmToken.value.isNotEmpty ? fcmToken.value : oneSignalToken.value);

      if (tokenToSend.isNotEmpty) {
        await authController.updatePushToken(tokenToSend);
        log('Push token sent to backend: $tokenToSend');
      } else {
        log('No push token available to send');
      }
    } catch (e) {
      log('Error sending push token to backend: $e');
    }
  }

  Future<void> refreshAndSendPushToken() async {
    await initializePushNotifications();
  }

  void setupNotificationHandlers() {
    // OneSignal notification handlers
    OneSignal.Notifications.addClickListener((event) {
      log('OneSignal notification clicked: ${event.notification.jsonRepresentation()}');
      _handleNotificationTap(event.notification);
    });

    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      log('OneSignal notification received in foreground');

      // Option 1: Let it display normally (default behavior - no code needed)

      // Option 2: Prevent the notification from showing
      // event.preventDefault();

      // Option 3: Show a custom in-app notification instead
      // event.preventDefault();
      // _showCustomInAppNotification(event.notification);

      // Option 4: Conditionally show based on app state or notification type
      // if (shouldShowNotification(event.notification)) {
      //   // Let it show (do nothing)
      // } else {
      //   event.preventDefault();
      // }
    });
  }

  void _showCustomInAppNotification(OSNotification notification) {
    // Show a custom dialog, snackbar, or banner
    Get.snackbar(
      notification.title ?? 'Notification',
      notification.body ?? '',
      snackPosition: SnackPosition.TOP,
      duration: Duration(seconds: 3),
      onTap: (_) => _handleNotificationTap(notification),
    );
  }

  void _handleNotificationTap(OSNotification notification) {
    try {
      final additionalData = notification.additionalData;

      if (additionalData != null) {
        final notificationType = additionalData['type'];
        final notificationId = additionalData['notificationId'];

        if (notificationType == 'blindDateRequest') {
          final blindDateId = additionalData['blindDateId'];
          final fromUserId = additionalData['fromUserId'];

          if (blindDateId != null && fromUserId != null) {
            dateId.value = blindDateId;
            dateUserId.value = fromUserId;
            blindDateCtrl.fetchMatchUserProfile(dateId.value, dateUserId.value);
          }
        }
        // Add more notification type handling as needed
      }
    } catch (e) {
      log('Error handling notification tap: $e');
    }
  }

  Future<void> fetchNotifications() async {
    isLoading.value = true;
    currentPage.value = 1;
    hasMore.value = true;
    showLoading();
    try {
      var queryParams = {"page": 1, "pageSize": pageSize};
      ApiResponse response = await _apiService.getNotifications(queryParams);
      NavigationService().pop();
      if (response.isSuccess) {
        final notifs = NotificationListModel.fromJson({'data': response.data});
        // final notifs = NotificationListModel.fromJson(response.data);
        var data = notifs.notifications;
        notifications.assignAll(data);
        if (data.length < pageSize) hasMore.value = false;
        currentPage.value = 1; // Reset to first page after fetch
        NavigationService().push(page: NotificationScreen.path);
      } else {
        showError(response.message ?? "Failed to get notifications");
      }
    } catch (e, trace) {
      print("Fetch failed: $e, $trace");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreNotifications() async {
    if (isLoadingMore.value || !hasMore.value) return;

    isLoadingMore.value = true;
    try {
      final nextPage = currentPage.value + 1;
      var queryParams = {"page": nextPage, "pageSize": pageSize};
      ApiResponse response = await _apiService.getNotifications(queryParams);

      if (response.isSuccess) {
        final notifs = NotificationListModel.fromJson({'data': response.data});
        // final notifs = NotificationListModel.fromJson(response.data);
        var data = notifs.notifications;
        if (data.isNotEmpty) {
          notifications.addAll(data);
          currentPage.value = nextPage;
        }

        if (data.length < pageSize) hasMore.value = false;
      } else {
        showError(response.message ?? "Failed to load more notifications");
      }
    } catch (e, trace) {
      print("Load more failed: $e, $trace");
    } finally {
      isLoadingMore.value = false;
    }
  }

  void resetPagination() {
    currentPage.value = 1;
    hasMore.value = true;
    notifications.clear();
  }

  readNotification(notificationId) async {
    showLoading();
    try {
      ApiResponse response = await _apiService.markOneAsRead(notificationId);
      NavigationService().pop();
      if (response.isSuccess) {
        notificationRead.value = true;
        final index =
            notifications.indexWhere((notif) => notif.id == notificationId);
        if (index != -1) {
          notifications[index] = notifications[index].copyWith(read: true);
          notifications.refresh();
        }
        return true;
      } else {
        showError(response.message ?? "Faailed to read notifications");
        return false;
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
      return false;
    }
  }

  tapNotification(NotificationModel notification) async {
    if (!notification.read) {
      await readNotification(notification.id);
    }

    log("${notificationRead.value.toString()}");

    if (notification.type == NotificationType.blindDateRequest) {
      if (notification.metadata?.fromUserId == null &&
          notification.metadata?.requestId == null) {
        print("blinddateid or requestId is null");
        return;
      } else {
        dateId?.value = notification.metadata?.blindDateId ??
            notification.metadata!.requestId!;
        dateUserId?.value =
            notification.metadata!.fromUserId ?? notification.userId;

        blindDateCtrl.fetchMatchUserProfile(dateId?.value, dateUserId?.value);
      }
    } else if (notification.type == NotificationType.blindDateAccepted) {
      print(
          "Handling blind date accepted: ${notification.metadata?.blindDateId}");
    }
  }

  markAllNotificationAsRead(notificationId) async {
    showLoading();
    try {
      ApiResponse response = await _apiService.markAllAsRead();
      NavigationService().pop();
      if (response.isSuccess) {
        allNotificationsRead.value = true;
        for (int i = 0; i < notifications.length; i++) {
          notifications[i] = notifications[i].copyWith(read: true);
        }
        notifications.refresh();
        return true;
      } else {
        showError(response.message ?? "Faailed to read notifications");
        return false;
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  getNotifcationCount() async {
    showLoading();
    try {
      ApiResponse response = await _apiService.getUnReadCount();
      NavigationService().pop();
      if (response.isSuccess) {
        notificationCount.value = response.data["count"];
      } else {
        showError(response.message ?? "Faailed to get notifications count");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }
}
