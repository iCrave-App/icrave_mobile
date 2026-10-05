import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/dashboard/data/match_response.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/chat/data/inbound_like_model.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class DashboardController extends GetxController
    with GetSingleTickerProviderStateMixin {
      final ForYouPotentialMatchCtrl = Get.put(ForYouController());
  final MatchesService _apiService = Get.find<MatchesService>();
  final SecureStorageService storageService = SecureStorageService();
  RxBool isLoadingMatches = true.obs;
  RxList<PotentialMatch> potentialMatches = <PotentialMatch>[].obs;
  RxBool isValidresponse = true.obs;
  RxInt distance = 0.obs;
  RxInt minAge = 0.obs;
  RxInt maxAge = 0.obs;
  int pageIndex = 1;

  RxBool isBlindMatched = false.obs;

  // Inbound Likes (See Who Craved You)
  RxList<InboundLike> inboundLikes = <InboundLike>[].obs;
  RxInt totalInboundLikes = 0.obs;
  RxBool isVipUser = false.obs;
  RxBool isLoadingInboundLikes = false.obs;

  @override
  void onInit() {
    super.onInit();
    dashBoardTabController.addListener(() {
      if (!dashBoardTabController.indexIsChanging) {
        tabIndex.value = dashBoardTabController.index;
      }
    });
    initAgora();
    print("loaddinggg matcchhhhedddddd");
    loadMatches();
  }

  void initAgora() {
    if (!Get.isRegistered<AgoraChatService>()) {
      Get.put(AgoraChatService(), permanent: true);
    }
  }

  Future<Map<String, dynamic>> loadMatchesParameters(limit) async {
    distance.value =
        (await storageService.getIntValue(CraveConstants.matchDistance))!;
    minAge.value = (await storageService.getIntValue(CraveConstants.minAge))!;
    maxAge.value = (await storageService.getIntValue(CraveConstants.maxAge))!;

    return {
      //  "maxDistance": distance.value == 0 ? 200 : distance.value,
      //  "minAge":minAge.value == 0 ? 18: minAge.value,
      //  "maxAge": maxAge.value == 0 ? 100 : maxAge.value,
      "page": pageIndex,
      "limit": limit
    };
  }

  loadMatches({limit = 10}) async {
    try {
      ApiResponse response = await _apiService
          .getMatchPotentials(await loadMatchesParameters(limit));

      if (response.isSuccess) {
        if (response.data['data'] != null) {
          potentialMatches!.value = response.data['data']
              .map<PotentialMatch>((q) => PotentialMatch.fromJson(q))
              .toList();
          isValidresponse.value = true;
        } else {
          isValidresponse.value = false;
        }
      } else {
        isValidresponse.value = false;
        showError(response.message ?? "failed to get matches");
      }
    } catch (e) {
      isValidresponse.value = false;
      showError("An error occurred: $e");
    } finally {
      isLoadingMatches.value = false;
    }
  }

  loadMoreMatches() {
    ++pageIndex;
    loadMatches();
  }

  Future<MatchResponse?> interactMatch(String userId, String choice, {String? comment}) async {
    Map<String, dynamic> matchInfo = {
      "targetUserId": userId,
      "interactionType": choice, // like/dislike/superlike
      if (comment != null && comment.trim().isNotEmpty) "comment": comment.trim(),
    };

    try {
      ApiResponse response = await _apiService.interactWithMatch(matchInfo);

      if (response.isSuccess) {
        return MatchResponse.fromJson(response.data);
      } else {
        showError(response.message ?? "failed to get match ");
      }
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      isLoadingMatches.value = false;
    }
  }

  Future<void> fetchInboundLikes() async {
    isLoadingInboundLikes.value = true;
    try {
      ApiResponse response = await _apiService.getInboundLikes();
      if (response.isSuccess && response.data != null) {
        final parsed = InboundLikesResponse.fromJson(response.data);
        isVipUser.value = parsed.isVip;
        totalInboundLikes.value = parsed.totalCount;
        inboundLikes.assignAll(parsed.likes);
      }
    } catch (e) {
      debugPrint("Error fetching inbound likes: $e");
    } finally {
      isLoadingInboundLikes.value = false;
    }
  }

  List<Map<String, dynamic>> getBottomTabs() {
    return [
      {
        "svgPath_off": "/users.svg",
        "svgPath_on": "/users.svg",
        "title": "Rooms"
      },
      {
        "svgPath_off": "/crave_off.svg",
        "svgPath_on": "/crave_on.svg",
        "title": "Crave"
      },
      {
        "svgPath_off": "/CalendarHeart.svg",
        "svgPath_on": "/CalendarHeart.svg",
        "title": "Blind Date"
      },
      {
        "svgPath_off": "/chat_off.svg",
        "svgPath_on": "/chat_on.svg",
        "title": "Chats"
      },
      {
        "svgPath_off": "/profile_off.svg",
        "svgPath_on": "/profile_on.svg",
        "title": "Profile"
      },
    ];
  }

  late TabController dashBoardTabController =
      TabController(vsync: this, length: getBottomTabs().length, initialIndex: 1);
  RxInt tabIndex = 1.obs;









}
