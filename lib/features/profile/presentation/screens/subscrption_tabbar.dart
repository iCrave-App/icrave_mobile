// Main Subscription Page
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/instance_manager.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/subscription_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/black_bg_subscription.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/subscription_tier_detials.dart';

Widget customTabBar(SubscriptionController controller) {
  // Gold-only offerings for now.
  final tabs = ['Free Tier', 'Gold Tier'];
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 14.w),
    child: Wrap(
      spacing: 7.w,
      runSpacing: 8.h,
      children: List.generate(tabs.length, (index) {
        final isSelected = controller.selectedTab.value == index;

        return GestureDetector(
          onTap: () {
            controller.switchTab(index);
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: isSelected ? Colors.red : Colors.grey[200],
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              tabs[index],
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      }),
    ),
  );
}

Widget subscriptionDetails(
  SubscriptionController ctrl,
) {
  return Obx(() {
    switch (ctrl.selectedTab.value) {
      case 0:
        return SubscriptionTierDetails(
            tier: 'Free Tier', isActive: true, onTap: () {});
      case 1:
        return SubscriptionTierDetails(
            tier: 'Gold Tier',
            onTap: () {
              Get.to(BlackBgSubscription(
                title: 'Gold Tier',
                bgImage: 'assets/images/gold_bg.jpg',
                features: ctrl.goldFeatures,
                plans: ctrl.goldPlans,
              ));
            });
      default:
        return Container();
    }
  });
}
