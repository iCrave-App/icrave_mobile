import 'dart:developer';

import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_enums.dart';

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

  // tapNotification(NotificationModel notification) async {
  //   await readNotification(notification.id);
  //   log("${notificationRead.value.toString()}");
  //   if (notificationRead.value == true) {
  //     if (notification.type == NotificationType.blindDateMatches) {
  //       if (notification.metadata?.blindDateId == null) {
  //         print("blinddateid or userid is null");
  //         return;
  //       } else {
  //         blindDateCtrl.fetchMatchUserProfile(notification.metadata?.requestId,
  //             notification.metadata?.fromUserId);
  //       }
  //     }
  //   } else {
  //     print("not blinddate match notification");
  //   }
  // }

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
    }else if(notification.type == NotificationType.blindDateAccepted) {

      print("Handling blind date accepted: ${notification.metadata?.blindDateId}");

    }
    // else if (notification.type == NotificationType.blindDateRequest) {

    //   if (notification.metadata?.requestId != null) {

    //     print("Handling blind date request: ${notification.metadata?.requestId}");
    //   }
    // }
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
