import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/subscription_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/safety_tips_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/subscrption_tabbar.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/black_bg_subscription_widgets.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/subscription_access_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  final subcontroller = Get.find<SubscriptionController>();
  final subAccessCtrl = Get.find<SubscriptionAccessService>();
  bool _isRestoring = false;

  @override
  void initState() {
    super.initState();
    subcontroller.loadPlansIfNeeded();
  }

  Future<void> _handleRestore() async {
    setState(() {
      _isRestoring = true;
    });
    try {
      await subAccessCtrl.refresh();
      Get.snackbar(
        "Purchases Restored",
        "Your active subscription has been restored.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: CraveColors.red,
        colorText: Colors.white,
      );
    } catch (_) {
      Get.snackbar(
        "Restore Result",
        "No previous active subscriptions found for this account.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black87,
        colorText: Colors.white,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRestoring = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Close Button and Header
            Padding(
              padding: EdgeInsets.only(left: 24.w, top: 64.h, right: 24.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      NavigationService().pop();
                    },
                    child: Icon(PhosphorIcons.xCircle(), color: Colors.red, size: 28.sp),
                  ),
                  TextButton(
                    onPressed: _isRestoring ? null : _handleRestore,
                    child: Text(
                      _isRestoring ? "Restoring..." : "Restore Purchases",
                      style: TextStyle(
                        color: CraveColors.red,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 24.w, top: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("My Subscription",
                      style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6.h),
                  Text("There's something for every craving",
                      style: TextStyle(
                          fontSize: 14.sp,
                          color: const Color.fromRGBO(22, 22, 22, 1),
                          fontWeight: FontWeight.w400)),
                ],
              ),
            ),
            SizedBox(height: 32.h),

            Obx(() => customTabBar(subcontroller)),

            SizedBox(height: 12.h),
            subscriptionDetails(subcontroller),

            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => Get.to(() => const SafetyTipsPage(title: 'Terms of Use')),
                  child: Text(
                    "Terms of Use (EULA)",
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey[600], decoration: TextDecoration.underline),
                  ),
                ),
                Text(" • ", style: TextStyle(fontSize: 12.sp, color: Colors.grey[600])),
                GestureDetector(
                  onTap: () => Get.to(() => const SafetyTipsPage(title: 'Privacy Policy')),
                  child: Text(
                    "Privacy Policy",
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey[600], decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }
}
