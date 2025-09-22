abstract class NotificationsRepo {
  getNotifications(Map<String, dynamic> queryParams);
  getUnReadCount();
  markAllAsRead();
  markOneAsRead(String id);
}
