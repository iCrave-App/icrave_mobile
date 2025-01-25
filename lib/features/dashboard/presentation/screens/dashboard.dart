import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/chat_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/home_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bottom_tab_bar.dart';
import 'package:icrave_mobile/features/explore/presentation/screens/explore_screen.dart';
import 'package:icrave_mobile/features/for_you/presentation/for_you_screen.dart';
import 'package:icrave_mobile/features/profile/presentation/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  static const String path = "/dashboardScreen";

  DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardController dashboardCtrl = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Container(
          height: 70.h, // Height of the bottom bar
          decoration: BoxDecoration(
            color: Colors.white, // Background color of the bar
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20), // Rounded corners on top
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1), // Subtle shadow
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: const BottomTabBar()),
      body: TabBarView(
        physics: NeverScrollableScrollPhysics(),
        controller: dashboardCtrl.dashBoardTabController,
        children: <Widget>[
          HomeScreen(),
          ExploreScreen(),
          //ForYouScreen(),
          ChatScreen(),
          ProfileScreen()
        ],
      ),
    );
  }
}
