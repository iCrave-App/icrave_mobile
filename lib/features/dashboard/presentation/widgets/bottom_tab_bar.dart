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
    return Container(
        height: 70.h,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9), // Background color of the bar
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10), // Rounded corners on top
            topRight: Radius.circular(10),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1), // Subtle shadow
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Obx(() {
          return TabBar(
            overlayColor: WidgetStateProperty.all(Colors.transparent),
            indicator: BoxDecoration(
              color: CraveColors.reddish_orange.withOpacity(0.2),
              border: const Border(
                top: BorderSide(
                  color: CraveColors.dark_red, // Top border color
                  width: 2.0, // Top border width
                ),
              ),
              borderRadius: BorderRadius.only(
                topLeft: dashCtrl.tabIndex.value == 0
                    ? Radius.circular(10)
                    : Radius.circular(0), // Rounded corners on top
                topRight: dashCtrl.tabIndex.value ==
                        (dashCtrl.getBottomTabs().length - 1)
                    ? Radius.circular(10)
                    : Radius.circular(0),
              ),
            ),
            physics: const NeverScrollableScrollPhysics(), // Prevent swiping
            indicatorColor: CraveColors.dark_red, // No indicator
            indicatorSize: TabBarIndicatorSize.tab, // Indicator size by label
            controller: dashCtrl.dashBoardTabController, // Tab controller
            tabs: _buildTabs(context),
            onTap: (index) {
              dashCtrl.tabIndex.value = index; // Reactive state update
              dashCtrl.dashBoardTabController.animateTo(index);
            }, // Build the tabs
          );
        }));
  }

  List<Widget> _buildTabs(BuildContext context) {
    return dashCtrl
        .getBottomTabs()
        .asMap()
        .map((index, value) {
          return MapEntry(
            index,
            Obx(() {
              // Check if this tab is active
              bool isOn = dashCtrl.tabIndex.value == index;

              return Tab(
                height: 70.h, // Tab height
                icon: SvgPicture.asset(
                  "${CraveConstants.baseSvg}${isOn ? value['svgPath_on'] : value['svgPath_off']}",
                  height: 24.h, // Icon height
                  width: 24.w, // Icon width
                  fit: BoxFit.contain, // Ensure the icon scales properly
                ),
                child: isOn ? Padding(
                  padding: EdgeInsets.only(top: 5.h), // Space between icon and text
                  child: Text(
                    "${value['title']}",
                    style: CraveTextStyles.caption1(context).copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 9.sp,
                      color: isOn
                          ? CraveColors.reddish_orange
                          : Colors.grey, // Text color based on state
                    ),
                  ),
                ) : Container(),
              );
            }),
          );
        })
        .values
        .toList();
  }
}
