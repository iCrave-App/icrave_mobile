import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/subscription_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/phone_number_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/black_bg_subscription_widgets.dart';
import 'package:icrave_mobile/utils/services/revenue_cat_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class BlackBgSubscription extends StatelessWidget {
  final String title;
  final String bgImage;
  final List<Map<String, dynamic>> features;
  final List<PricingPlan> plans;
  const BlackBgSubscription({
    super.key,
    required this.title,
    required this.bgImage,
    required this.features,
    required this.plans,
  });

  @override
  Widget build(BuildContext context) {
    SubscriptionController subCtrl = Get.find<SubscriptionController>();
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          Image.asset(
            bgImage,
            fit: BoxFit.cover,
          ),

          Container(
            color: Colors.black.withOpacity(0.8),
          ),

          SingleChildScrollView(
            padding: EdgeInsets.only(left: 24.w, right: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 64.h),
                  child: GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child:
                          Icon(PhosphorIcons.xCircle(), color: Colors.white)),
                ),
                SizedBox(
                  height: 22.h,
                ),
                Text(title,
                    style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                SizedBox(height: 24.h),
                Text("Control you cravings and advance your search for love",
                    style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w400)),
                SizedBox(height: 48.h),
                SelectPlanWidget(
                  plans: plans,
                ),
                SizedBox(
                  height: 48.h,
                ),
                TopFeaturesCard(
                  features: features,
                ),
                SizedBox(
                  height: 48.h,
                ),
                Text(
                    "By tapping Buy Now, you agree to our Terms and authorize recurring charges at the same price and package length until you cancel via Play Store settings. ",
                    style: TextStyle(
                        fontSize: 10.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w400)),
                SizedBox(
                  height: 12.h,
                ),
                _upgradeButton("Buy Now", () {
                  subCtrl.handlePurchase();
                }),
                SizedBox(
                  height: 12.h,
                ),
                Center(
                  child: Text("Cancel Anytime",
                      style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white)),
                ),
                SizedBox(
                  height: 22.h,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _upgradeButton(String text, VoidCallback onTap) {
  return Container(
    //width: 144.w,
    //height: double.infinity,
    // color: const Color.fromRGBO(243, 243, 243, 1),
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
