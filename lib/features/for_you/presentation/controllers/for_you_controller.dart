import 'package:get/get.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/data/liked_user.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_service/for_you_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class ForYouController extends GetxController {
  final ForYouService _apiService = Get.find<ForYouService>();
  RxList<ForYouPotentialMatch> forYouPotentialMatches =
      <ForYouPotentialMatch>[].obs;
  var filteredMatches = <ForYouPotentialMatch>[].obs;
  
  // New lists for liked users
  RxList<LikedUser> usersWhoLikedMe = <LikedUser>[].obs;
  RxList<LikedUser> usersYouLiked = <LikedUser>[].obs;
  
  RxBool isValidresponse = true.obs;
  RxBool isLoadingMatches = true.obs;
  RxBool isLoadingLikedMe = true.obs;
  RxBool isLoadingYouLiked = true.obs;
  RxBool isFilterActive = false.obs;
  RxnString selectedItem = RxnString(); // nullable string

  //RxString currentFilter = "recommended".obs;

  @override
  void onInit() async {
    super.onInit();
    print("loaddinggg matcesss for you");
    await loadMatches();
    filteredMatches.value = forYouPotentialMatches.value;
    await loadUsersWhoLikedMe();
    await loadUsersYouLiked();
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

  loadMatches({limit = 10}) async {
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
    //List<ForYouPotentialMatch> matches,
    String? filterType,
  ) {
     print("Applying filter: $filterType");
  print("Before filtering: ${forYouPotentialMatches.length} matches");

    List<ForYouPotentialMatch> filtered = [
      ...forYouPotentialMatches
    ]; // clone list to avoid mutating original

    switch (filterType) {
      case 'Recommended':
        filtered.sort((a, b) => b.matchScore.compareTo(a.matchScore));
        break;

      case 'Nearby':
        filtered.sort((a, b) => a.distance.compareTo(b.distance));
        break;

      case 'New Comers':
        filtered.sort((a, b) =>
            getMongoIdTimestamp(b.id).compareTo(getMongoIdTimestamp(a.id)));
        break;

      // case 'recently_active':
      //   // Needs a `lastActive` field from backend
      //   filtered.sort((a, b) =>
      //       (b.profile.lastActive ?? DateTime(0))
      //           .compareTo(a.profile.lastActive ?? DateTime(0)));
      //   break;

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

  Future<void> loadUsersWhoLikedMe({int limit = 10}) async {
    try {
      isLoadingLikedMe.value = true;
      ApiResponse response = await _apiService.getUsersWhoLikedMe({
        "page": 1,
        "limit": limit
      });

      if (response.isSuccess) {
        if (response.data['data'] != null) {
          usersWhoLikedMe.value = (response.data['data'] as List)
              .map((user) => LikedUser.fromJson(user))
              .toList();
        }
      } else {
        showError(response.message ?? "Failed to get users who liked you");
      }
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      isLoadingLikedMe.value = false;
    }
  }

  Future<void> loadUsersYouLiked({int limit = 10}) async {
    try {
      isLoadingYouLiked.value = true;
      ApiResponse response = await _apiService.getUsersYouLiked({
        "page": 1,
        "limit": limit
      });

      if (response.isSuccess) {
        if (response.data['data'] != null) {
          usersYouLiked.value = (response.data['data'] as List)
              .map((user) => LikedUser.fromJson(user))
              .toList();
        }
      } else {
        showError(response.message ?? "Failed to get users you liked");
      }
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      isLoadingYouLiked.value = false;
    }
  }
}
