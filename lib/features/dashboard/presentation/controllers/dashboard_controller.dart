import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController with GetSingleTickerProviderStateMixin{


  List<Map<String, dynamic>> getBottomTabs() {
    return [
      {"svgPath_off": "/crave_off.svg","svgPath_on": "/crave_on.svg", "title": "Love Crave"},
      {"svgPath_off": "/explore_off.svg","svgPath_on": "/crave_on.svg", "title": "Explore"},
      {"svgPath_off": "/for_you_off.svg","svgPath_on": "/for_you_on.svg", "title": "For You"},
      {"svgPath_off": "/chat_off.svg", "svgPath_on": "/chat_on.svg", "title": "Chats"},
      {"svgPath_off": "/profile_off.svg", "svgPath_on": "/profile_on.svg", "title": "Profile"},
    ];
  }

  late TabController dashBoardTabController = TabController(vsync: this, length: getBottomTabs().length);
  RxInt tabIndex = 0.obs;

}