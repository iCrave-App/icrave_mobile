import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/chat_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/home_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bottom_tab_bar.dart';
import 'package:icrave_mobile/features/explore/presentation/screens/explore_screen.dart';
import 'package:icrave_mobile/features/for_you/presentation/for_you_screen.dart';

class DashboardScreen extends StatefulWidget {
  static const String path="/dashboardScreen";

   DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  DashboardController dashboardCtrl= Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar:const BottomTabBar(),
      body: TabBarView(
        physics: NeverScrollableScrollPhysics(),
        controller: dashboardCtrl.dashBoardTabController,
        children: <Widget>[HomeScreen(), ExploreScreen(), ForYouScreen(),ChatScreen(),ProfileScreen()],
      ),
    );
  }
}

