// Main Subscription Page
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/subscription_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/subscription_tier_detials.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/tab_label_decoration.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

Widget customTabBar(SubscriptionController controller) {
  final tabs = ['Free Tier', 'Gold Tier', 'Premium Tier', 'Elite Tier'];
  return Padding(
    padding:  EdgeInsets.symmetric(horizontal: 14.w),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(tabs.length, (index) {
        final isSelected = controller.selectedTab.value == index;
    
        return GestureDetector(
          onTap: () => controller.switchTab(index),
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

Widget subscriptionDetails(SubscriptionController controller) {
  return Obx(() {
    switch (controller.selectedTab.value) {
      case 0:
        return SubscriptionTierDetails(tier: 'Free Tier',isActive: true,);
      case 1:
        return  SubscriptionTierDetails(tier: 'Gold Tier',);
      case 2:
        return  SubscriptionTierDetails(tier: 'Premium Tier',);
      case 3:
        return  SubscriptionTierDetails(tier: 'Elite Tier',);
      default:
        return Container();
    }
  });
}

