import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class BottomTabBar extends StatefulWidget {
  const BottomTabBar({super.key});

  @override
  State<BottomTabBar> createState() => _BottomTabBarState();
}

class _BottomTabBarState extends State<BottomTabBar> {
  DashboardController dashCtrl = Get.find<DashboardController>();

  @override
  Widget build(BuildContext context) {
    return TabBar(
        physics: NeverScrollableScrollPhysics(),
        indicatorColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        // onTap: (index) =>
        //     dashBoardScreenController.loadAccountTransactions(index),
        controller: dashCtrl.dashBoardTabController,
        tabs: _buildTabs(context));
  }

  List<Widget> _buildTabs(BuildContext context) {
    return dashCtrl
        .getBottomTabs()
        .asMap()
        .map((index, value) {
          bool isOn = dashCtrl.tabIndex.value == index;
          return MapEntry(
              index,
              GestureDetector(
                child: Obx(
                  () => Tab(
                      child: Container(
                    color: isOn
                        ? CraveColors.reddish_orange.withOpacity(0.2)
                        : Colors.transparent,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          "${CraveConstants.baseSvg}/${isOn ? value["svgPath_on"] : value["svgPath_off"]}",
                          height: 21.h,
                          width: 21.w,
                        ),
                        Text("${value["title"]}",
                            style: CraveTextStyles.caption1(context)
                                .copyWith(fontWeight: FontWeight.w500))
                      ],
                    ),
                  )),
                ),
                onTap: () => dashCtrl.dashBoardTabController.animateTo(index),
              ));
        })
        .values
        .toList();
  }
}
