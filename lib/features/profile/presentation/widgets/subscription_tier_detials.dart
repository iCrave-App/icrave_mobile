import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/payment/data/subscription_category.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/subscription_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/profile_screen.dart';

import 'package:phosphor_flutter/phosphor_flutter.dart';

class SubscriptionTierDetails extends StatelessWidget {
  final String tier;
  final VoidCallback onTap;
  final bool isActive;

  SubscriptionTierDetails({
    super.key,
    required this.tier,
    this.isActive = false, required this.onTap,
  });

  bool get isFree => tier.toLowerCase().contains("free");
  bool get isGold => tier.toLowerCase().contains("gold");
  bool get isPremium => tier.toLowerCase().contains("premium");
  bool get isElite => tier.toLowerCase().contains("elite");

  List<Map<String, dynamic>> getFeatures() {
    return [
      {"title": "Unlimited Likes", "available": true},
      {"title": "Control your Profile", "available": true},
      {"title": "Control who sees you", "available": true},
      {"title": "Control who you see", "available": true},
      {"title": "See who likes you", "available": !isFree},
      {"title": "Priority Likes", "available": !isFree},
      {"title": "Top Picks", "available": !isFree},
      {"title": "Blind Date", "available": !isFree},
    ];
  }
 final ctrl = Get.find<SubscriptionController>();
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SubscriptionController>(
      builder: (ctrl) => _buildContent(context, ctrl),
    );
  }

  Widget _buildContent(BuildContext context, SubscriptionController ctrl) {
    SubscriptionCategory? features;
    List<Map<String, dynamic>> f = [];
    String tierBackground = 'assets/images/upgrade_planbg.jpg';
    if (isGold) {
      tierBackground = 'assets/images/gold_bg.jpg';
      features = ctrl.goldCategory.value;
      f = ctrl.goldFeatures;
    } else if (isPremium) {
      tierBackground = 'assets/images/premium_bg.jpg';
      features = ctrl.premiumCategory.value;
      f = ctrl.premiumFeatures;
    } else if (isElite) {
      tierBackground = 'assets/images/elite_bg.jpg';
      features = ctrl.eliteCategory.value;
      f = ctrl.eliteFeatures;
    } else {
      features = ctrl.freeCategory.value;
      f = ctrl.freeFeatures;
    }

    if (features == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      // padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 12.h),
          upgradePlan(() {}, tierBackgroundImage: tierBackground, tierTitle: tier),
          SizedBox(height: 48.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Features
                Text(
                  "Top Features",
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12.h),

                // Feature List
              Container(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    children: f
                        .map((feature) => featureTile(feature['title'],
                            isAvailable: true))
                        .toList(),
                  ),
              ),
                

                SizedBox(height: 20.h),

                // Action Area
                if (!isFree)
                  Column(children: [
                    _upgradeButton("Upgrade to ${tier.split(" ")[0]} Tier", onTap),
                    SizedBox(height: 8.h),
                    Center(
                      child: Text(
                        "Cancel Anytime",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                    SizedBox(height: 48.h,)
                  ]),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget featureTile(String title, {required bool isAvailable}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      child: Row(
        children: [
          Icon(
            isAvailable ? PhosphorIcons.checkCircle() : PhosphorIcons.keyhole(),
            color: isAvailable ? Colors.red : Colors.grey,
            size: 18.sp,
          ),
          SizedBox(width: 12.w),
          Text(
            title,
            style: TextStyle(
              fontSize: 13.sp,
              color: isAvailable ? Colors.black : Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          )
        ],
      ),
    );
  }

  _upgradeButton(String text, VoidCallback onTap) {
  return Container(
    //width: 144.w,
    //height: double.infinity,
    color: const Color.fromRGBO(243, 243, 243, 1),
    alignment: Alignment.center,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        //width: 96.w,
        height: 40.h, 
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color.fromRGBO(211, 47, 47, 1),
              Color.fromRGBO(138, 0, 0, 1)
            ], // Your gradient colors
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget upgradePlan(
    VoidCallback onTap, {
    String tierBackgroundImage = 'assets/images/gold_bg.jpg',
    String tierTitle = 'Gold Tier',
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 70.h,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          image: DecorationImage(
            image: AssetImage(tierBackgroundImage),
            fit: BoxFit.cover,
          ),
        ),
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            color: Colors.black.withOpacity(0.35),
          ),
          alignment: Alignment.center,
          child: Text(
            tierTitle,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
