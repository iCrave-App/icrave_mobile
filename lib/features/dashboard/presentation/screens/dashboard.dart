import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/chat_screen.dart';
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
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        bottomNavigationBar: const BottomTabBar(),
        body: TabBarView(
          physics: NeverScrollableScrollPhysics(),
          controller: dashboardCtrl.dashBoardTabController,
          children: <Widget>[
            HomeScreen(),
            ExploreScreen(),
            ForYouScreen(),
            ChatScreen(),
            ProfileScreen()
          ],
        ),
      ),
    );
  }
}
