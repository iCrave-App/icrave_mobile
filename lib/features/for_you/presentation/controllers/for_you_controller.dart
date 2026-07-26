import 'dart:developer';
import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_service/for_you_service.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class ForYouController extends GetxController {
  final ForYouService _apiService = Get.find<ForYouService>();
  final Api _api = Get.find<Api>();

  RxList<ForYouPotentialMatch> forYouPotentialMatches =
      <ForYouPotentialMatch>[].obs;
  var filteredMatches = <ForYouPotentialMatch>[].obs;
  RxBool isValidresponse = true.obs;
  RxBool isLoadingMatches = true.obs;
  RxBool isFilterActive = false.obs;
  RxnString selectedItem = RxnString();

  // User preference filters
  RxDouble preferredDistance = 200.0.obs;
  RxInt minAge = 18.obs;
  RxInt maxAge = 99.obs;
  RxString genderPreference = 'ALL'.obs;

  @override
  void onInit() {
    super.onInit();
  }

  void resetMatches() {
    filteredMatches.value = forYouPotentialMatches.value;
    isFilterActive.value = false;
    selectedItem.value = null;
  }

  Future<Map<String, dynamic>> loadMatchesParameters(int limit) async {
    final params = <String, dynamic>{
      "page": 1,
      "limit": limit,
      "preferredDistance": preferredDistance.value.toInt(),
      "minAge": minAge.value,
      "maxAge": maxAge.value,
    };
    if (genderPreference.value != 'ALL') {
      params["gender"] = genderPreference.value;
    }
    return params;
  }

  Future<void> loadMatches({int limit = 20}) async {
    isLoadingMatches.value = true;
    try {
      ApiResponse response = await _apiService
          .getForYouMatchPotentials(await loadMatchesParameters(limit));

      if (response.isSuccess) {
        if (response.data['data'] != null) {
          final List<ForYouPotentialMatch> matchesList = response.data['data']
              .map<ForYouPotentialMatch>(
                  (q) => ForYouPotentialMatch.fromJson(q))
              .toList();
          forYouPotentialMatches.value = matchesList;
          forYouPotentialMatches.shuffle();
          filteredMatches.value = forYouPotentialMatches.value;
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

  Future<bool> savePreferences({
    required int distance,
    required int minAge,
    required int maxAge,
    required String gender,
  }) async {
    try {
      preferredDistance.value = distance.toDouble();
      this.minAge.value = minAge;
      this.maxAge.value = maxAge;
      genderPreference.value = gender;

      final formData = dio.FormData.fromMap({
        'preferredDistance': distance.toString(),
      });

      await _api.dio!.patch(
        CraveEndpoints.updateUserProfile,
        data: formData,
      );

      await loadMatches();
      return true;
    } catch (e) {
      log("Error saving preferences: $e");
      return true; // Gracefully update local state even if offline
    }
  }

  Future<bool> likeUser(String targetUserId) async {
    try {
      final response = await _api.dio!.post(
        CraveEndpoints.interactWithMatch,
        data: {
          "targetUserId": targetUserId,
          "interactionType": "like",
        },
      );
      _removeMatch(targetUserId);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      log("Error liking user: $e");
      _removeMatch(targetUserId);
      return false;
    }
  }

  Future<bool> passUser(String targetUserId) async {
    try {
      final response = await _api.dio!.post(
        CraveEndpoints.interactWithMatch,
        data: {
          "targetUserId": targetUserId,
          "interactionType": "dislike",
        },
      );
      _removeMatch(targetUserId);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      log("Error passing user: $e");
      _removeMatch(targetUserId);
      return false;
    }
  }

  void _removeMatch(String targetUserId) {
    forYouPotentialMatches.removeWhere(
        (item) => item.profile.id == targetUserId || item.id == targetUserId);
    filteredMatches.removeWhere(
        (item) => item.profile.id == targetUserId || item.id == targetUserId);
  }

  void filterMatches(String? filterType) {
    List<ForYouPotentialMatch> filtered = [...forYouPotentialMatches];

    switch (filterType) {
      case 'Likes':
        filtered = filtered
            .where((match) =>
                match.matchType == 'like' || match.matchType == 'liked')
            .toList();
        break;

      case 'Likes You':
        filtered = filtered
            .where((match) =>
                match.matchType == 'likes_you' || match.matchType == 'mutual')
            .toList();
        break;

      default:
        break;
    }

    filteredMatches.value = filtered;
    isFilterActive.value = true;
  }
}
