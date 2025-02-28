import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/dashboard/data/match_response.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class DashboardController extends GetxController with GetSingleTickerProviderStateMixin{

  final MatchesService _apiService = Get.find<MatchesService>();
  final SecureStorageService storageService = SecureStorageService();
  RxBool isLoadingMatches= true.obs;
  RxList<PotentialMatch> potentialMatches=<PotentialMatch>[].obs;
  RxBool isValidresponse=true.obs;
  RxInt distance= 0.obs;
  RxInt minAge= 0.obs;
  RxInt maxAge= 0.obs;
  int pageIndex=1;



  @override
  void onInit(){
    super.onInit();
    loadMatches();
  }

 Future<Map<String, dynamic>> loadMatchesParameters(limit) async{

    distance.value= (await storageService.getIntValue(CraveConstants.matchDistance))! ;
    minAge.value= (await storageService.getIntValue(CraveConstants.minAge))!;
    maxAge.value= (await storageService.getIntValue(CraveConstants.maxAge))!;



    return {
      "maxDistance": distance.value == 0 ? 200 : distance.value,
      "minAge":minAge.value == 0 ? 18: minAge.value,
      "maxAge": maxAge.value == 0 ? 40 : maxAge.value,
      "page": pageIndex,
      "limit": limit
    };
  }

  loadMatches({limit=10}) async{
    try {

      ApiResponse response = await _apiService.getMatchPotentials(await loadMatchesParameters(limit));

    if (response.isSuccess) {

      if(response.data['data']!=null) {
        potentialMatches!.value =
            response.data['data'].map<PotentialMatch>((q) =>
                PotentialMatch.fromJson(q)).toList();
        isValidresponse.value=true;
      }else{
        isValidresponse.value=false;
      }
    }
    else {
      isValidresponse.value=false;
    showError(response.message ?? "failed to get matches");
    }
    } catch (e) {
      isValidresponse.value=false;
    showError("An error occurred: $e");
    }finally{
      isLoadingMatches.value=false;
    }

  }

  loadMoreMatches(){
    ++pageIndex;
    loadMatches();
  }

  Future<MatchResponse?> interactMatch(String userId,String choice) async{

    Map<String, dynamic> matchInfo=
    {
      "targetUserId": userId,
      "interactionType": choice // like/dislike/superlike
    };

    try {

      ApiResponse response = await _apiService.interactWithMatch(matchInfo);

      if (response.isSuccess) {

        return MatchResponse.fromJson(response.data);

      }
      else {
        showError(response.message ?? "failed to get match ");
      }
    } catch (e) {
      showError("An error occurred: $e");
    }finally{
      isLoadingMatches.value=false;
    }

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



/*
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
 */

}