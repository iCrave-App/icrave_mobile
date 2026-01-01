import 'dart:developer';

import 'package:get/get.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_service/for_you_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class ForYouController extends GetxController {
  final ForYouService _apiService = Get.find<ForYouService>();
  RxList<ForYouPotentialMatch> forYouPotentialMatches =
      <ForYouPotentialMatch>[].obs;
  var filteredMatches = <ForYouPotentialMatch>[].obs;
  RxBool isValidresponse = true.obs;
  RxBool isLoadingMatches = true.obs;
  RxBool isFilterActive = false.obs;
  RxnString selectedItem = RxnString(); // nullable string

  //RxString currentFilter = "recommended".obs;

  @override
  void onInit() async {
    super.onInit();
    // log("loaddinggg matcesss for you");
    // await loadMatches();
    // filteredMatches.value = forYouPotentialMatches.value;
  }

  void updateFilter(){
    

  }

  void resetMatches() {
    filteredMatches.value = forYouPotentialMatches.value;
    isFilterActive.value = false;
    selectedItem.value = null;
  }

  Future<Map<String, dynamic>> loadMatchesParameters(limit) async {
    return {
      //  "maxDistance": distance.value == 0 ? 200 : distance.value,
      //  "minAge":minAge.value == 0 ? 18: minAge.value,
      //  "maxAge": maxAge.value == 0 ? 100 : maxAge.value,
      "page": 1,
      "limit": limit
    };
  }

   Future<void>  loadMatches({limit = 10}) async {
    try {
      ApiResponse response = await _apiService
          .getForYouMatchPotentials(await loadMatchesParameters(limit));

      if (response.isSuccess) {
        if (response.data['data'] != null) {
          forYouPotentialMatches!.value = response.data['data']
              .map<ForYouPotentialMatch>(
                  (q) => ForYouPotentialMatch.fromJson(q))
              .toList();
              forYouPotentialMatches.value.shuffle();
              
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

  void filterMatches(
    String? filterType,
  ) {
    print("Applying filter: $filterType");
    print("Before filtering: ${forYouPotentialMatches.length} matches");

    List<ForYouPotentialMatch> filtered = [
      ...forYouPotentialMatches
    ];

    switch (filterType) {
      case 'Likes':
        filtered = filtered.where((match) => 
          match.matchType == 'like' || match.matchType == 'liked'
        ).toList();
        break;

      case 'Likes You':
        filtered = filtered.where((match) => 
          match.matchType == 'likes_you' || match.matchType == 'mutual'
        ).toList();
        break;

      default:
        break;
    }

    filteredMatches.value = filtered;
    isFilterActive.value = true;
    print("After filtering: ${filteredMatches.length} matches");
  }

// If you want to extract timestamp from MongoDB _id
  DateTime getMongoIdTimestamp(String objectId) {
    final timestampHex = objectId.substring(0, 8);
    final timestamp = int.parse(timestampHex, radix: 16);
    return DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
  }
}
