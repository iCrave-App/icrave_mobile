import 'package:get/get.dart';
import 'package:icrave_mobile/features/payment/data/subscription_category.dart';
import 'package:icrave_mobile/features/payment/data/subscription_response.dart';
import 'package:icrave_mobile/features/payment/domain/service/payment_service.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/black_bg_subscription_widgets.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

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

  void switchTab(int index) {
    selectedTab.value = index;
  }

  Future<void> getSubsriptionPlans() async {
    showLoading();
    print("Subsription api callll");
    try {
      ApiResponse response = await _paymentApiService.getSubsriptionPlans();

      if (response.isSuccess) {
        subscriptionResponse = SubscriptionResponse.fromJson(response.data);
        mapSubscriptionCategories();

        if (freeCategory.value == null ||
            goldCategory.value == null ||
            premiumCategory.value == null) {
          NavigationService().pop();
          showError("Unable to load subscription details");
          return;
        }

        extractFeaturesAndPlans();

        print("Subsription api callll sucesssss");
        print("Subsription api callll sucesssss");

        NavigationService().pop();
      } else {
        showError(response.message ?? "Failed to get Subsription ");
        print("Subsription api callll failed");
        print("Subsription api callll failed");
        NavigationService().pop();
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }

  void extractFeaturesAndPlans() {
    freeFeatures = freeCategory.value!.extractFeatures();
    goldFeatures = goldCategory.value!.extractFeatures();
    premiumFeatures = premiumCategory.value!.extractFeatures();
    eliteFeatures = eliteCategory.value!.extractFeatures();
    goldPlans = goldCategory.value!.extractPricingPlans();
    premiumPlans = premiumCategory.value!.extractPricingPlans();
    elitePlans = eliteCategory.value!.extractPricingPlans();
  }

  void mapSubscriptionCategories() {
    final categories = subscriptionResponse.categories;

    allCategories.assignAll(categories!);

    freeCategory.value = categories.firstWhereOrNull((c) => c.slug == "free");

    goldCategory.value = categories.firstWhereOrNull((c) => c.slug == "gold");

    premiumCategory.value =
        categories.firstWhereOrNull((c) => c.slug == "premium");

    eliteCategory.value = categories.firstWhereOrNull((c) => c.slug == "elite");

    update();
  }
}
