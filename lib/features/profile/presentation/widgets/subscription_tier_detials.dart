import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/profile/presentation/profile_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/phone_number_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/subscription_page.dart';

class SubscriptionTierDetails extends StatelessWidget {
  final String tier;
  final bool isActive;

  SubscriptionTierDetails({
    super.key,
    required this.tier,
    this.isActive = false,
  });

  bool get isFree => tier.toLowerCase().contains("free");
  bool get isGold => tier.toLowerCase().contains("gold");
  bool get isPremium => tier.toLowerCase().contains("premium");
  bool get isElite => tier.toLowerCase().contains("elite");

  String tierBackground = 'assets/images/upgrade_planbg.jpg';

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

  @override
  Widget build(BuildContext context) {
    if (isGold) {
      tierBackground = 'assets/images/gold_bg.jpg';
    } else if (isPremium) {
      tierBackground = 'assets/images/premium_bg.jpg';
    } else if (isElite) {
      tierBackground = 'assets/images/elite_bg.jpg';
    }
    return SingleChildScrollView(
      // padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 12.h),
          upgradePlan(() {}, tierBackgroundImage: tierBackground),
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
                    children: getFeatures()
                        .map((feature) => featureTile(feature['title'],
                            isAvailable: feature['available']))
                        .toList(),
                  ),
                ),

                SizedBox(height: 20.h),

                // Action Area
                if (!isFree)
                  Column(children: [
                    updateButton("Upgrade to ${tier.split(" ")[0]} Tier", (){}),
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
            isAvailable ? Icons.check_circle : Icons.cancel,
            color: isAvailable ? Colors.green : Colors.grey,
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
}
