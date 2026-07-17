import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/subscription_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/subscrption_tabbar.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/black_bg_subscription_widgets.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../utils/services/navigation_service.dart';

class SubscriptionPage extends StatefulWidget {
  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  final subcontroller = Get.find<SubscriptionController>();

  @override
  void initState() {
    super.initState();
    subcontroller.loadPlansIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SingleChildScrollView(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Close Button and Header
      Padding(
        padding: EdgeInsets.only(left: 24.w, top: 64.h),
        child: Row(
          children: [
            GestureDetector(
                onTap: () {
                  NavigationService().pop();
                },
                child: Icon(PhosphorIcons.xCircle(), color: Colors.red)),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsets.only(left: 24.w, top: 22.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("My Subscription",
                style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 6.h),
            Text("There's something for every cravings",
                style: TextStyle(
                    fontSize: 14.sp,
                    color: const Color.fromRGBO(22, 22, 22, 1),
                    fontWeight: FontWeight.w400)),
          ],
        ),
      ),
      SizedBox(height: 62.h),

      Obx(() => customTabBar(subcontroller)),

      SizedBox(height: 12.h),
      subscriptionDetails(subcontroller),
    ])));
  }
}
