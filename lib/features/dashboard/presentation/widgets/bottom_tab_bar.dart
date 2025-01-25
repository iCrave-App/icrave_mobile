import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class BottomTabBar extends StatefulWidget {
  const BottomTabBar({super.key});

  @override
  State<BottomTabBar> createState() => _BottomTabBarState();
}

class _BottomTabBarState extends State<BottomTabBar> {
  final DashboardController dashCtrl = Get.find<DashboardController>();

  @override
  Widget build(BuildContext context) {
    return TabBar(
      physics: const NeverScrollableScrollPhysics(), // Prevent swiping
      indicatorColor: Colors.transparent, // No indicator
      indicatorSize: TabBarIndicatorSize.label, // Indicator size by label
      controller: dashCtrl.dashBoardTabController, // Tab controller
      tabs: _buildTabs(context), // Build the tabs
    );
  }

  List<Widget> _buildTabs(BuildContext context) {
    return dashCtrl.getBottomTabs().asMap().map((index, value) {
      return MapEntry(
        index,
        GestureDetector(
          onTap: () {
            dashCtrl.tabIndex.value = index; // Update the active tab index
            dashCtrl.dashBoardTabController.animateTo(index);
         },
          child: Obx(() {
            bool isOn = dashCtrl.tabIndex.value == index; // Check if the tab is active

            return SizedBox.expand(
              child: Container(
               padding: const EdgeInsets.all(5.0), // Adjust padding
                decoration: BoxDecoration(
                  color: isOn
                      ? CraveColors.reddish_orange.withOpacity(0.2)
                      : Colors.transparent, // Add rounded corners
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      "${CraveConstants.baseSvg}${isOn ? value['svgPath_on'] : value['svgPath_off']}",
                      height: 24.h, // Adjusted icon size
                      width: 24.w,
                    ),
                    const SizedBox(height: 6), // Adjusted spacing
                    Text(
                      "${value['title']}",
                      style: CraveTextStyles.caption1(context).copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 10.sp,
                        color: isOn
                            ? CraveColors.reddish_orange
                            : Colors.grey, // Adjust text color
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      );
    }).values.toList();
  }
}

