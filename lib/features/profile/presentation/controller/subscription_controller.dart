import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:collection/collection.dart';
import 'package:icrave_mobile/features/payment/data/subscription_category.dart';
import 'package:icrave_mobile/features/payment/data/subscription_response.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/payment/domain/service/payment_service.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/black_bg_subscription_widgets.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/subscription_access_service.dart';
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

  List<Map<String, dynamic>> freeFeatures = [];
  List<Map<String, dynamic>> goldFeatures = [];
  List<Map<String, dynamic>> premiumFeatures = [];
  List<Map<String, dynamic>> eliteFeatures = [];

  List<PricingPlan> goldPlans = [];
  List<PricingPlan> premiumPlans = [];
  List<PricingPlan> elitePlans = [];

  PricingPlan? selectedPlan;

  Offerings? _offerings;




  bool _hasLoaded = false;

  @override
  void onInit() {
    super.onInit();
    _preloadPlans();
  }

  Future<void> _preloadPlans() async {
    try {
      final response = await _paymentApiService.getSubsriptionPlans();
      if (response.isSuccess) {
        final normalized = _normalizeSubscriptionJson(response.data);
        subscriptionResponse = SubscriptionResponse.fromJson(normalized);
        mapSubscriptionCategories();
        extractFeaturesAndPlans();
        _hasLoaded = true;
      }
    } catch (_) {}
  }

  Future<bool> loadPlansIfNeeded() async {
    if (_hasLoaded) return true;
    return getSubsriptionPlans(showSpinner: false);
  }


  Future<bool> loadOfferings({bool showErrors = true}) async {
    debugPrint('[RC] ▶ loadOfferings() called');
    try {
      debugPrint('[RC] ⏳ Calling Purchases.getOfferings()...');
      _offerings = await Purchases.getOfferings();
      debugPrint('[RC] ✅ getOfferings() returned — all offerings: ${_offerings?.all.keys.toList()}');
      debugPrint('[RC] current offering: ${_offerings?.current?.identifier ?? "NULL"}');

      if (_offerings?.current == null) {
        debugPrint('[RC] ❌ No current offering — offerings map is: ${_offerings?.all}');
        if (showErrors) {
          showError("Subscription details loaded, but store offerings are unavailable.");
        }
        return false;
      } else {
        final packages = _offerings!.current!.availablePackages;
        debugPrint('[RC] ✅ Current offering "${_offerings!.current!.identifier}" has ${packages.length} package(s)');
        for (final p in packages) {
          debugPrint('[RC]   📦 package: ${p.identifier} | productID: ${p.storeProduct.identifier} | price: ${p.storeProduct.priceString} | type: ${p.packageType}');
        }
        _applyRevenueCatGoldPlans();
        return true;
      }
    } catch (e) {
      debugPrint('[RC] ❌ getOfferings() threw: $e');
      _offerings = null;
      if (showErrors) {
        showError("Subscription details loaded, but store offerings are unavailable.");
      }
      return false;
    }
  }

  void _applyRevenueCatGoldPlans() {
    final offering = _offerings?.current;
    if (offering == null) {
      debugPrint('[RC] _applyRevenueCatGoldPlans: no current offering, skipping');
      return;
    }

    final packages = offering.availablePackages;
    debugPrint('[RC] _applyRevenueCatGoldPlans: ${packages.length} packages available');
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

    debugPrint('[RC] _applyRevenueCatGoldPlans: weekly=${weekly?.storeProduct.identifier}, monthly=${monthly?.storeProduct.identifier}, yearly=${yearly?.storeProduct.identifier}');
    if (rcPlans.isNotEmpty) {
      debugPrint('[RC] ✅ Overriding goldPlans with ${rcPlans.length} RC plan(s)');
      for (final p in rcPlans) {
        debugPrint('[RC]   💰 ${p.title} | ${p.price} | period: ${p.period} | rcProductId: ${p.rcProductId}');
      }
      goldPlans = rcPlans;
      selectedPlan = null;
      update();
    } else {
      debugPrint('[RC] ⚠️ No RC plans built — weekly/monthly/yearly all null');
    }
  }


  void switchTab(int index) {
    selectedTab.value = index;
  }

  Future<bool> getSubsriptionPlans({bool showSpinner = true}) async {
    if (showSpinner) {
      showLoading();
    }
    debugPrint('[RC] ▶ getSubsriptionPlans() called');
    try {
      ApiResponse response = await _paymentApiService.getSubsriptionPlans();
      debugPrint('[RC] backend response — success: ${response.isSuccess}, status: ${response.statusCode}');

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

        debugPrint('[RC] categories: ${subscriptionResponse.categories?.map((c) => c.slug).toList()}');
        debugPrint('[RC] goldCategory plans: ${goldCategory.value?.plans?.length ?? 0}');
        extractFeaturesAndPlans();
        debugPrint('[RC] goldPlans after extract: ${goldPlans.length} — ${goldPlans.map((p) => "${p.title}:${p.price}").toList()}');
        _applyRevenueCatGoldPlans();
        _hasLoaded = true;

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
    update();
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

    await Purchases.purchase(PurchaseParams.package(package));

    // Refresh the shared access service so isPaid/canUseBlindDate/etc.
    // reflect the new entitlement immediately, instead of staying stale
    // until the next app launch.
    final accessService = Get.find<SubscriptionAccessService>();
    await accessService.refresh();

    if (accessService.isPaid) {
      showSuccess("Welcome to Gold! Your subscription is now active.");
      Get.offAllNamed(DashboardScreen.path);
    } else {
      showError(
          "Purchase completed, but we couldn't confirm your subscription yet. Please try again in a moment.");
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
    debugPrint('[RC] ▶ ensureSubscriptionReady() start');
    showLoading();
    final plansOk = await getSubsriptionPlans(showSpinner: false);
    debugPrint('[RC] backend plans OK: $plansOk');
    final offeringsOk = await loadOfferings(showErrors: false);
    debugPrint('[RC] RC offerings OK: $offeringsOk');
    NavigationService().pop();
    debugPrint('[RC] ensureSubscriptionReady() done — goldPlans: ${goldPlans.length}');
    if (!plansOk) {
      showError("Unable to load subscription details. Please try again.");
      return false;
    }
    return true;
  }

}
