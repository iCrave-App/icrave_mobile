abstract class PaymentRepo { 
  verifyGooglePlayPurchase(Map<String, dynamic> payload, String plan);

  verifyAppStorePurchase(Map<String, dynamic> payload, String plan);

  loadSubscriptions();
  loadActiveSubScriptions();
  cancelSubScriptions(String subScriptionId, String reason);
}