import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController with GetSingleTickerProviderStateMixin{

  RxBool isLoadingMatches= true.obs;


  @override
  void onInit(){
    super.onInit();



  }

  loadMatches(){
    try{


    }catch(e)

  }


  List<Map<String, dynamic>> getBottomTabs() {
    return [
     {"svgPath_off": "/crave_off.svg","svgPath_on": "/crave_on.svg", "title": "LoveCrave"},
    {"svgPath_off": "/explore_off.svg","svgPath_on": "/explore_on.svg", "title": "Explore"},
      //{"svgPath_off": "/for_you_off.svg","svgPath_on": "/for_you_on.svg", "title": "For You"},
      {"svgPath_off": "/chat_off.svg", "svgPath_on": "/chat_on.svg", "title": "Chats"},
      {"svgPath_off": "/profile_off.svg", "svgPath_on": "/profile_on.svg", "title": "Profile"},
    ];
  }

  late TabController dashBoardTabController = TabController(vsync: this, length: getBottomTabs().length);
  RxInt tabIndex = 0.obs;


  final List<Map<String, dynamic>> profiles = [
    {
      "name": "Charlie",
      "age": "20",
      "distance": "14 km away",
      "location": "Lives in Lagos",
      "bio":
      "Sunshine seeker, coffee snob, and dog mom. When I’m not working, you can find me trying out new restaurants or planning my next adventure.",
      "image": "/profile1.jpeg",
      "like": true
    },
    {
      "name": "Sophia",
      "age": "25",
      "distance": "8 km away",
      "location": "Lives in Abuja",
      "bio": "Artist and foodie. Let’s create art together!",
      "image": "/profile2.jpeg",
      "like": false
    },
    {
      "name": "James",
      "age": "27",
      "distance": "10 km away",
      "location": "Lives in Ikeja",
      "bio": "Entrepreneur, adventurer, and coffee enthusiast.",
      "image": "/profile3.jpeg",
      "like": false
    },
  ];

}