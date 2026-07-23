import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/subscription_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/black_bg_subscription_widgets.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class BlackBgSubscription extends StatefulWidget {
  final String title;
  final String bgImage;

  const BlackBgSubscription({
    super.key,
    required this.title,
    required this.bgImage,
  });

  @override
  State<BlackBgSubscription> createState() => _BlackBgSubscriptionState();
}

class _BlackBgSubscriptionState extends State<BlackBgSubscription> {
  final SubscriptionController subCtrl = Get.find<SubscriptionController>();

  @override
  void initState() {
    super.initState();
    subCtrl.loadPlansIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(widget.bgImage, fit: BoxFit.cover),
          Container(color: Colors.black.withValues(alpha: 0.8)),
          SingleChildScrollView(
            padding: EdgeInsets.only(left: 24.w, right: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 64.h),
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: Icon(PhosphorIcons.xCircle(), color: Colors.white),
                  ),
                ),
                SizedBox(height: 22.h),
                Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  "Control your cravings and advance your search for love",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: 48.h),
                GetBuilder<SubscriptionController>(
                  builder: (ctrl) {
                    if (ctrl.goldPlans.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      );
                    }
                    return SelectPlanWidget(plans: ctrl.goldPlans);
                  },
                ),
                SizedBox(height: 48.h),
                GetBuilder<SubscriptionController>(
                  builder: (ctrl) => TopFeaturesCard(features: ctrl.goldFeatures),
                ),
                SizedBox(height: 48.h),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                    ),
                    children: [
                      const TextSpan(
                          text:
                              'By tapping Buy Now, you agree to our '),
                      TextSpan(
                        text: 'Terms of Use',
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                          color: Colors.white,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => launchUrl(
                                Uri.parse(CraveConstants.termsOfServiceUrl),
                                mode: LaunchMode.externalApplication,
                              ),
                      ),
                      const TextSpan(
                          text:
                              ' and authorize recurring charges at the same price and package length until you cancel via App Store settings.'),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
                _upgradeButton("Buy Now", () => subCtrl.handlePurchase()),
                SizedBox(height: 12.h),
                Center(
                  child: Text(
                    "Cancel Anytime",
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 22.h),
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
    alignment: Alignment.center,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color.fromRGBO(211, 47, 47, 1),
              Color.fromRGBO(138, 0, 0, 1),
            ],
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
