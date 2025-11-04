import 'dart:io';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/payments/domain/service/payment_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/features/payments/data/subscription_model.dart';

import '../../../../utils/services/backend/api_response_model.dart';

class PaymentsController extends GetxController {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  final PaymentService _apiService = Get.find<PaymentService>();

  var isLoading = false.obs;
  var subscriptions = <SubscriptionModel>[].obs;
  var activeSubscription = Rxn<SubscriptionModel>();
  var availableProducts = <ProductDetails>[].obs;

  final Set<String> _productIds = {
    'icrave_basic_monthly',
    'icrave_premium_monthly',
    'icrave_gold_monthly',
  };

  @override
  void onInit() {
    super.onInit();
    _initializeInAppPurchase();
    loadSubscriptions();
  }

  Future<void> _initializeInAppPurchase() async {
    final bool available = await _inAppPurchase.isAvailable();
    if (!available) {
      showError('In-app purchases not available');
      return;
    }

    await _loadProducts();
    _listenToPurchaseUpdates();
  }

  Future<void> _loadProducts() async {
    final ProductDetailsResponse response =
        await _inAppPurchase.queryProductDetails(_productIds);

    if (response.notFoundIDs.isNotEmpty) {
      print('Products not found: ${response.notFoundIDs}');
    }

    availableProducts.assignAll(response.productDetails);
  }

  void _listenToPurchaseUpdates() {
    _inAppPurchase.purchaseStream.listen((purchaseDetailsList) {
      _handlePurchaseUpdates(purchaseDetailsList);
    });
  }

  Future<void> _handlePurchaseUpdates(
      List<PurchaseDetails> purchaseDetailsList) async {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        showLoading();
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        Get.back();
        showError('Purchase failed: ${purchaseDetails.error?.message}');
      } else if (purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
        await _verifyPurchase(purchaseDetails);
      }

      if (purchaseDetails.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(purchaseDetails);
      }
    }
  }

  Future<void> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    try {
      final plan = _getPlanFromProductId(purchaseDetails.productID);

      if (Platform.isAndroid) {
        await _verifyGooglePlayPurchase(purchaseDetails, plan);
      } else if (Platform.isIOS) {
        await _verifyAppStorePurchase(purchaseDetails, plan);
      }

      Get.back();
      showSuccess('Subscription activated successfully!');
      await loadSubscriptions();
    } catch (e) {
      Get.back();
      showError('Failed to verify purchase: $e');
    }
  }

  Future<void> _verifyGooglePlayPurchase(
      PurchaseDetails details, String plan) async {
    showLoading();
    try {
      final requestPayload = {
        'purchaseToken': details.verificationData.serverVerificationData,
        'productId': details.productID,
        'packageName': 'com.icrave.app',
        'plan': plan,
      };
      ApiResponse response =
          await _apiService.verifyGooglePlayPurchase(requestPayload, plan);
      NavigationService().pop();
      if (!response.isSuccess) {
        throw Exception(response.message);
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError('Failed to verify Google Play purchase: $e');
    }
  }

  Future<void> _verifyAppStorePurchase(
      PurchaseDetails details, String plan) async {
    showLoading();
    try {
      final requestPayload = {
        'receiptData': details.verificationData.serverVerificationData,
        'productId': details.productID,
        'plan': plan,
        'sandbox': false,
      };
      ApiResponse response =
          await _apiService.verifyAppStorePurchase(requestPayload, plan);
      NavigationService().pop();
      if (!response.isSuccess) {
        throw Exception(response.message);
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError('Failed to verify App Store purchase: $e');
    }
  }

  String _getPlanFromProductId(String productId) {
    if (productId.contains('basic')) return 'basic';
    if (productId.contains('premium')) return 'premium';
    if (productId.contains('gold')) return 'gold';
    return 'basic';
  }

  Future<void> purchaseSubscription(ProductDetails product) async {
    final PurchaseParam purchaseParam = PurchaseParam(productDetails: product);
    await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> loadSubscriptions() async {
    try {
      isLoading.value = true;

      final response = await _apiService.loadSubscriptions();
      if (response.isSuccess && response.data != null) {
        final List<dynamic> data = response.data;
        subscriptions.assignAll(
            data.map((json) => SubscriptionModel.fromJson(json)).toList());

        // Load active subscription
        final activeResponse = await _apiService.loadActiveSubScriptions();
        if (activeResponse.isSuccess && activeResponse.data != null) {
          activeSubscription.value =
              SubscriptionModel.fromJson(activeResponse.data);
        }
      }
    } catch (e) {
      showError('Failed to load subscriptions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> cancelSubscription(String subscriptionId, String reason) async {
    showLoading();
    try {
      isLoading.value = true;

      final response =
          await _apiService.cancelSubScriptions(subscriptionId, reason);

      if (response.isSuccess) {
        showSuccess('Subscription cancelled successfully');
        await loadSubscriptions();
      } else {
        showError(response.message ?? 'Failed to cancel subscription');
      }
    } catch (e) {
      showError('Failed to cancel subscription: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> restorePurchases() async {
    try {
      showLoading();
      await _inAppPurchase.restorePurchases();
      Get.back();
      showSuccess('Purchases restored successfully');
    } catch (e) {
      Get.back();
      showError('Failed to restore purchases: $e');
    }
  }

  @override
  void onClose() {
    super.onClose();
  }
}
