import 'package:get/get.dart';

import '../../../../utils/services/backend/api_response_model.dart';
import '../../../../utils/services/local_storage/secure_storage_service.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/widgets/dialogs.dart';
import '../../data/notifications_model.dart';
import '../../domain/service/notification_service.dart';
import '../screens/notifications_screen.dart';

class NotificationsController extends GetxController {
  final NotificationService _apiService = Get.find<NotificationService>();
  SecureStorageService _secureStorageService = SecureStorageService();

  final notifications = <NotificationModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final currentPage = 1.obs;
  final hasMore = true.obs;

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
        final notifs = NotificationListModel.fromJson(response.data);
        var data = notifs.data;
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
        final notifs = NotificationListModel.fromJson(response.data);
        var data = notifs.data;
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
}
