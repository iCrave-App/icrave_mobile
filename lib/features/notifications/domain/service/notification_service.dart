abstract class NotificationService { 
    getNotifications(Map<String, dynamic> queryParams);
  getUnReadCount();
  markAllAsRead();
  markOneAsRead(String id);
}