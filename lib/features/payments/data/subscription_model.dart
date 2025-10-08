class SubscriptionModel {
  final String id;
  final String plan;
  final String platform;
  final String status;
  final DateTime startDate;
  final DateTime endDate;
  final double amount;
  final String currency;
  final bool autoRenew;

  SubscriptionModel({
    required this.id,
    required this.plan,
    required this.platform,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.amount,
    required this.currency,
    required this.autoRenew,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['_id'] ?? '',
      plan: json['plan'] ?? '',
      platform: json['platform'] ?? '',
      status: json['status'] ?? '',
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      amount: (json['amount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'USD',
      autoRenew: json['autoRenew'] ?? false,
    );
  }

  bool get isActive => status == 'active' && endDate.isAfter(DateTime.now());
  bool get isExpired => endDate.isBefore(DateTime.now());
  
  String get planDisplayName {
    switch (plan) {
      case 'basic':
        return 'Basic Plan';
      case 'premium':
        return 'Premium Plan';
      case 'gold':
        return 'Gold Plan';
      default:
        return 'Unknown Plan';
    }
  }
}