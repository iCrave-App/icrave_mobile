import 'package:get/get.dart';
import 'package:collection/collection.dart';
import 'package:icrave_mobile/features/payment/data/subscription_category.dart';
import 'package:icrave_mobile/features/payment/data/subscription_response.dart';
import 'package:icrave_mobile/features/payment/domain/service/payment_service.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/black_bg_subscription_widgets.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class SubscriptionController extends GetxController {
  var selectedTab = 0.obs;
  final PaymentService _paymentApiService = Get.find<PaymentService>();

  late SubscriptionResponse subscriptionResponse;

  final freeCategory = Rx<SubscriptionCategory?>(null);
  final goldCategory = Rx<SubscriptionCategory?>(null);
  final premiumCategory = Rx<SubscriptionCategory?>(null);
  final eliteCategory = Rx<SubscriptionCategory?>(null);

  final allCategories = <SubscriptionCategory>[].obs;

  late List<Map<String, dynamic>> freeFeatures;
  late List<Map<String, dynamic>> goldFeatures;
  late List<Map<String, dynamic>> premiumFeatures;
  late List<Map<String, dynamic>> eliteFeatures;

  late List<PricingPlan> goldPlans;
  late List<PricingPlan> premiumPlans;
  late List<PricingPlan> elitePlans;

  late PricingPlan? selectedPlan;

  Offerings? _offerings;




  @override
  void onInit() {
    super.onInit();
  }


  Future<bool> loadOfferings({bool showErrors = true}) async {
    try {
      _offerings = await Purchases.getOfferings();

      if (_offerings?.current == null) {
        print("❌ No current offering available");
        if (showErrors) {
          showError(
              "Subscription details loaded, but store offerings are unavailable.");
        }
        return false;
      } else {
        print("✅ Offerings loaded: ${_offerings!.current!.identifier}");
        _applyRevenueCatGoldPlans();
        return true;
      }
    } catch (e) {
      print("❌ Failed to load offerings: $e");
      _offerings = null;
      if (showErrors) {
        showError(
            "Subscription details loaded, but store offerings are unavailable.");
      }
      return false;
    }
  }

  void _applyRevenueCatGoldPlans() {
    final offering = _offerings?.current;
    if (offering == null) return;

    final packages = offering.availablePackages;
    if (packages.isEmpty) return;

    Package? weekly = packages.firstWhereOrNull(
      (p) => p.packageType == PackageType.weekly || p.identifier == r'$rc_weekly',
    );
    Package? monthly = packages.firstWhereOrNull(
      (p) => p.packageType == PackageType.monthly || p.identifier == r'$rc_monthly',
    );
    Package? yearly = packages.firstWhereOrNull(
      (p) => p.packageType == PackageType.annual || p.identifier == r'$rc_annual',
    );

    final List<PricingPlan> rcPlans = [];
    if (weekly != null) {
      rcPlans.add(
        PricingPlan(
          title: 'Weekly',
          subtitle: 'Icrave Gold_Tier Features',
          price: weekly.storeProduct.priceString,
          tag: '',
          period: 'weekly',
          rcPackageId: weekly.identifier,
          rcProductId: weekly.storeProduct.identifier,
        ),
      );
    }
    if (monthly != null) {
      rcPlans.add(
        PricingPlan(
          title: 'Monthly',
          subtitle: 'Icrave Gold_Tier Features',
          price: monthly.storeProduct.priceString,
          tag: '',
          period: 'monthly',
          rcPackageId: monthly.identifier,
          rcProductId: monthly.storeProduct.identifier,
        ),
      );
    }
    if (yearly != null) {
      rcPlans.add(
        PricingPlan(
          title: 'Yearly',
          subtitle: 'Icrave Gold_Tier Features',
          price: yearly.storeProduct.priceString,
          tag: 'BEST VALUE',
          period: 'yearly',
          rcPackageId: yearly.identifier,
          rcProductId: yearly.storeProduct.identifier,
        ),
      );
    }

    if (rcPlans.isNotEmpty) {
      goldPlans = rcPlans;
      selectedPlan = null;
      update();
    }
  }


  void switchTab(int index) {
    selectedTab.value = index;
  }

  Future<bool> getSubsriptionPlans({bool showSpinner = true}) async {
    if (showSpinner) {
      showLoading();
    }
    print("Subsription api callll");
    try {
      ApiResponse response = await _paymentApiService.getSubsriptionPlans();

      if (response.isSuccess) {
        final normalized = _normalizeSubscriptionJson(response.data);
        subscriptionResponse = SubscriptionResponse.fromJson(normalized);
        mapSubscriptionCategories();

        final hasAnyCategory =
            (subscriptionResponse.categories?.isNotEmpty ?? false);
        if (!hasAnyCategory) {
          if (showSpinner) {
            NavigationService().pop();
          }
          showError("Unable to load subscription details");
          return false;
        }

        extractFeaturesAndPlans();
        _applyRevenueCatGoldPlans();

        print("Subsription api callll sucesssss");
        print("Subsription api callll sucesssss");

        if (showSpinner) {
          NavigationService().pop();
        }
        return true;
      } else {
        showError(response.message ?? "Failed to get Subsription ");
        print("Subsription api callll failed");
        print("Subsription api callll failed");
        if (showSpinner) {
          NavigationService().pop();
        }
        return false;
      }
    } catch (e) {
      if (showSpinner) {
        NavigationService().pop();
      }
      showError("An error occurred: $e");
      return false;
    }
  }

  void extractFeaturesAndPlans() {
    freeFeatures = freeCategory.value?.extractFeatures() ?? [];
    goldFeatures = goldCategory.value?.extractFeatures() ?? [];
    premiumFeatures = premiumCategory.value?.extractFeatures() ?? [];
    eliteFeatures = eliteCategory.value?.extractFeatures() ?? [];
    goldPlans = goldCategory.value?.extractPricingPlans() ?? [];
    premiumPlans = premiumCategory.value?.extractPricingPlans() ?? [];
    elitePlans = eliteCategory.value?.extractPricingPlans() ?? [];
  }

  void mapSubscriptionCategories() {
    final categories = subscriptionResponse.categories ?? <SubscriptionCategory>[];

    allCategories.assignAll(categories);

    freeCategory.value = categories.firstWhereOrNull((c) => c.slug == "free");
    goldCategory.value = categories.firstWhereOrNull((c) => c.slug == "gold");
    premiumCategory.value = categories.firstWhereOrNull((c) => c.slug == "premium");
    eliteCategory.value = categories.firstWhereOrNull((c) => c.slug == "elite");

    update();
  }



  Package? getPackageForPlan(PricingPlan plan) {
    final offering = _offerings?.current;
    if (offering == null) return null;

    if (plan.rcPackageId != null) {
    final byId = offering.availablePackages
        .firstWhereOrNull((p) => p.identifier == plan.rcPackageId);
    if (byId != null) return byId;
  }

    if (plan.rcProductId != null) {
      final byProduct = offering.availablePackages.firstWhereOrNull(
        (p) => p.storeProduct.identifier == plan.rcProductId,
      );
      if (byProduct != null) return byProduct;
    }

    final period = plan.period?.toLowerCase();
    final title = plan.title.toLowerCase();
    final normalized = period ??
        (title.contains('week')
            ? 'weekly'
            : title.contains('month')
                ? 'monthly'
                : title.contains('year')
                    ? 'yearly'
                    : null);

    switch (normalized) {
      case 'weekly':
        return offering.availablePackages
            .firstWhereOrNull((p) => p.packageType == PackageType.weekly);
      case 'monthly':
        return offering.availablePackages
            .firstWhereOrNull((p) => p.packageType == PackageType.monthly);
      case 'yearly':
      case 'annual':
        return offering.availablePackages
            .firstWhereOrNull((p) => p.packageType == PackageType.annual);
    }

  print("❌ No RevenueCat package for ${plan.title}");
  return null;
}


//   Package getPackageForPlan(PricingPlan plan) {
//   final offering = _offerings!.current!;

//   switch ("weekly") {
//     case 'weekly':
//       return offering.weekly!;
//     case 'monthly':
//       return offering.monthly!;
//     case 'yearly':
//       return offering.annual!;
    
//     default:
//       throw Exception("Unknown plan");
//   }
// }

 void selectPlan(PricingPlan plan) {
    selectedPlan = plan;
    print("Selected plan: ${plan.title}");
  }

  Future<void> handlePurchase() async {
   if (selectedPlan == null) {
    showError("Please select a plan");
    return;
  }
  if (_offerings?.current == null) {
    showError("Unable to load purchase offerings. Please try again.");
    return;
  }
  try {
    //final plan = selectedPlan;
    print("Selected plan: ${selectedPlan?.title}");
    print("Selected plan: ${selectedPlan?.title}");
    print("Selected plan: ${selectedPlan?.title}");
    print("Selected plan: ${selectedPlan?.title}");
    print("Selected plan: ${selectedPlan?.title}");
    final package = getPackageForPlan(selectedPlan!);
    if (package == null) {
      showError("No purchase package found for selected plan");
      return;
    }

    final customerInfo = await Purchases.purchasePackage(package);

    final entitlements = customerInfo.entitlements.active;
    final hasGold = entitlements.containsKey("gold_tier") || entitlements.containsKey("gold") || entitlements.containsKey("pro");

    if (hasGold) {
      Get.offAllNamed('/home');
    }
  } on PurchasesError catch (e) {
    if (e.code == PurchasesErrorCode.purchaseCancelledError) {
      // user cancelled – ignore
    } else {
      Get.snackbar("Error", "Purchase failed: ${e.message}");
    }
  } catch (e) {
    Get.snackbar("Error", "Purchase failed: $e");
  }
}

  Map<String, dynamic> _normalizeSubscriptionJson(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final success = raw["success"];
      final data = raw["data"];
      if (data is List) {
        return {"success": success, "data": data};
      }
      if (data is Map<String, dynamic>) {
        final inner = data["data"];
        if (inner is List) {
          return {"success": success, "data": inner};
        }
        final categories = data["categories"];
        if (categories is List) {
          return {"success": success, "data": categories};
        }
      }
      final categories = raw["categories"];
      if (categories is List) {
        return {"success": success, "data": categories};
      }
    }
    return {"success": false, "data": []};
  }

  Future<bool> ensureSubscriptionReady() async {
    showLoading();
    final plansOk = await getSubsriptionPlans(showSpinner: false);
    final offeringsOk = await loadOfferings(showErrors: false);
    NavigationService().pop();
    if (!plansOk) {
      showError("Unable to load subscription details. Please try again.");
      return false;
    }
    return true;
  }

}
