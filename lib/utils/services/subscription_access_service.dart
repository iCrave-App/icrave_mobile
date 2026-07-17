import 'dart:io';

import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/payment/domain/service/payment_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class SubscriptionAccessService extends GetxService {
  // Gold-only monetization for now.
  static const Set<String> _paidEntitlementAliases = {
    'gold_tier',
    'gold',
    'pro',
  };

  static const Set<String> _paidAccountTypeAliases = {
    'gold',
    'pro',
    'premium', // backend may still map paid users as premium
  };

  final RxList<String> _activeEntitlements = <String>[].obs;
  final RxBool _backendPaid = false.obs;
  final RxBool _isRefreshing = false.obs;
  final RxBool hasPaidAccess = false.obs;

  bool get isRefreshing => _isRefreshing.value;

  Set<String> get activeEntitlements =>
      _activeEntitlements.map((e) => e.toLowerCase()).toSet();

  bool get isPaid {
    return hasPaidAccess.value;
  }

  bool get canSeeLikes => isPaid;
  bool get canUseBlindDate => isPaid;
  bool get canAccessRoom => isPaid;

  bool hasEntitlement(String entitlementId) =>
      activeEntitlements.contains(entitlementId.toLowerCase());

  @override
  void onInit() {
    super.onInit();
    Future.microtask(() => refresh());
  }

  Future<void> refresh() async {
    if (_isRefreshing.value) return;
    _isRefreshing.value = true;
    try {
      await Future.wait([
        _refreshFromRevenueCat(),
        _refreshFromBackendStatus(),
      ]);
      hasPaidAccess.value = _computePaidAccess();
    } finally {
      _isRefreshing.value = false;
    }
  }

  bool _computePaidAccess() {
    // TODO: remove this once iOS IAP products are approved and paywall is re-enabled
    if (Platform.isIOS) return true;
    final entitlements = activeEntitlements;
    final fromRevenueCat =
        entitlements.any((entry) => _paidEntitlementAliases.contains(entry));
    return fromRevenueCat || _backendPaid.value || _isPaidFromUserData();
  }

  bool _isPaidFromUserData() {
    if (!Get.isRegistered<UserData>()) return false;
    final accountType = Get.find<UserData>().accountType.toLowerCase().trim();
    return _paidAccountTypeAliases.contains(accountType);
  }

  Future<void> _refreshFromRevenueCat() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      final keys = customerInfo.entitlements.active.keys
          .map((key) => key.toLowerCase())
          .toSet()
          .toList();
      _activeEntitlements.assignAll(keys);
    } catch (_) {
      // Keep fallback-only behavior (backend/userData) when RevenueCat fetch fails.
    }
  }

  Future<void> _refreshFromBackendStatus() async {
    if (!Get.isRegistered<PaymentService>()) return;
    try {
      final dynamic response =
          await Get.find<PaymentService>().getSubsriptionStatus();
      if (response == null || response.isSuccess != true) return;
      _backendPaid.value = _derivePaidFromBackendPayload(response.data);
    } catch (_) {
      // Ignore backend failures; RevenueCat/userData still provide fallback access checks.
    }
  }

  bool _derivePaidFromBackendPayload(dynamic payload) {
    if (payload is! Map<String, dynamic>) return false;

    final boolCandidates = [
      payload['isActive'],
      payload['active'],
      payload['paid'],
      payload['isSubscribed'],
      payload['hasSubscription'],
    ];
    if (boolCandidates.any((value) => value == true)) {
      return true;
    }

    final stringCandidates = [
      payload['tier'],
      payload['plan'],
      payload['slug'],
      payload['accountType'],
      payload['subscriptionType'],
      payload['category'],
      payload['status'],
    ].whereType<String>();

    for (final value in stringCandidates) {
      final normalized = value.toLowerCase().trim();
      if (_paidAccountTypeAliases.contains(normalized)) {
        return true;
      }
    }

    return false;
  }
}
