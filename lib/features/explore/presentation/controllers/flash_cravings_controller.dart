import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/features/explore/data/flash_craving_model.dart';
import 'package:icrave_mobile/features/explore/domain/service/flash_cravings_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class FlashCravingsController extends GetxController {
  final FlashCravingsService _service = Get.find<FlashCravingsService>();

  final RxList<FlashCravingModel> cravings = <FlashCravingModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isPosting = false.obs;
  final RxString selectedCategory = 'all'.obs;

  double? userLat;
  double? userLon;

  final List<Map<String, String>> categories = [
    {'id': 'all', 'label': 'All', 'emoji': '✨'},
    {'id': 'coffee', 'label': 'Coffee & Chat', 'emoji': '☕'},
    {'id': 'cocktails', 'label': 'Cocktails & Drinks', 'emoji': '🍸'},
    {'id': 'dinner', 'label': 'Dinner & Date', 'emoji': '🍣'},
    {'id': 'cinema', 'label': 'Cinema & Movies', 'emoji': '🎬'},
    {'id': 'food', 'label': 'Food & Dining', 'emoji': '🍕'},
    {'id': 'nightlife', 'label': 'Nightlife & Clubs', 'emoji': '🪩'},
    {'id': 'fitness', 'label': 'Workout / Gym', 'emoji': '💪'},
    {'id': 'events', 'label': 'Events & Shows', 'emoji': '🎟️'},
    {'id': 'spontaneous', 'label': 'Spontaneous', 'emoji': '⚡'},
    {'id': 'travel', 'label': 'Roadtrips & Travel', 'emoji': '✈️'},
  ];

  @override
  void onInit() {
    super.onInit();
    _getUserLocation();
    loadFeed(refresh: true);
  }

  Future<void> _getUserLocation() async {
    try {
      final locPermission = await Geolocator.checkPermission();
      if (locPermission == LocationPermission.always || locPermission == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium);
        userLat = pos.latitude;
        userLon = pos.longitude;
      }
    } catch (e) {
      log('Could not get user position for flash cravings: $e', name: 'FlashCravingsController');
    }
  }

  Future<void> filterByCategory(String cat) async {
    if (selectedCategory.value == cat) return;
    selectedCategory.value = cat;
    await loadFeed(refresh: true);
  }

  Future<void> loadFeed({bool refresh = false}) async {
    try {
      if (refresh) {
        isLoading.value = true;
      }

      final ApiResponse res = await _service.getFeed(
        page: 1,
        limit: 50,
        category: selectedCategory.value == 'all' ? null : selectedCategory.value,
        latitude: userLat,
        longitude: userLon,
      );

      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        final List list = res.data['data'] as List;
        cravings.assignAll(
          list.map((item) => FlashCravingModel.fromJson(item as Map<String, dynamic>)).toList(),
        );
      }
    } catch (e) {
      log('Error loading flash cravings: $e', name: 'FlashCravingsController');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> postCraving({
    required String text,
    required String category,
    String? locationName,
  }) async {
    if (text.trim().isEmpty) {
      showError('Please enter what you are craving');
      return false;
    }

    try {
      isPosting.value = true;
      showLoading();

      final ApiResponse res = await _service.postCraving(
        cravingText: text.trim(),
        category: category,
        locationName: locationName,
        latitude: userLat,
        longitude: userLon,
      );

      hideLoading();
      isPosting.value = false;

      if (res.isSuccess) {
        showSuccess('🔥 Your 24-hour craving is live!');
        await loadFeed(refresh: true);
        return true;
      } else {
        showError((res.message != null && res.message!.isNotEmpty) ? res.message! : 'Failed to post craving');
        return false;
      }
    } catch (e) {
      hideLoading();
      isPosting.value = false;
      showError('Error posting craving: $e');
      return false;
    }
  }

  Future<void> respondToCraving(FlashCravingModel craving) async {
    if (craving.isMyCraving) {
      showError('You cannot respond to your own craving');
      return;
    }

    try {
      showLoading();
      final ApiResponse res = await _service.respondToCraving(craving.id);
      hideLoading();

      if (res.isSuccess) {
        showSuccess('🔥 You craved this too! Starting conversation...');

        // Update local status
        final idx = cravings.indexWhere((c) => c.id == craving.id);
        if (idx != -1) {
          final updated = FlashCravingModel(
            id: craving.id,
            cravingText: craving.cravingText,
            category: craving.category,
            locationName: craving.locationName,
            expiresAt: craving.expiresAt,
            remainingSeconds: craving.remainingSeconds,
            remainingTimeFormatted: craving.remainingTimeFormatted,
            distanceKm: craving.distanceKm,
            distanceFormatted: craving.distanceFormatted,
            responseCount: craving.responseCount + 1,
            isMyCraving: craving.isMyCraving,
            hasResponded: true,
            createdAt: craving.createdAt,
            user: craving.user,
          );
          cravings[idx] = updated;
        }

        String targetAgoraUsername = craving.user.agoraUsername;
        if (targetAgoraUsername.isEmpty && res.data != null && res.data is Map) {
          final authorData = res.data['author'];
          if (authorData != null && authorData is Map && authorData['agoraUsername'] != null) {
            targetAgoraUsername = authorData['agoraUsername'].toString();
          }
        }

        if (targetAgoraUsername.isEmpty) {
          try {
            if (Get.isRegistered<MatchesService>()) {
              final matchesService = Get.find<MatchesService>();
              final profileRes = await matchesService.getUserProfile(craving.user.id);
              if (profileRes.isSuccess && profileRes.data != null) {
                targetAgoraUsername = profileRes.data['agoraUsername']?.toString() ?? '';
              }
            }
          } catch (e) {
            log('Error fetching craving author profile: $e', name: 'FlashCravingsController');
          }
        }

        // Navigate to Direct Conversation
        final targetUser = PotentialMatch(
          id: craving.user.id,
          matchUserId: craving.user.id,
          interestOverlap: 0,
          matchScore: 100.0,
          questionCompatibility: 100,
          distance: craving.distanceKm?.round() ?? 0,
          profile: Profile(
            id: craving.user.id,
            firstName: craving.user.firstName,
            bio: "Craving: \"${craving.cravingText}\"",
            age: craving.user.age,
            address: craving.locationName,
            pictures: craving.user.avatar.isNotEmpty
                ? [Picture(url: craving.user.avatar, current: true, order: 0)]
                : [],
            agoraUsername: targetAgoraUsername,
            isVerified: true,
          ),
        );

        NavigationService().push(
          page: ConversationScreen.path,
          arguments: {'userData': targetUser},
        );
      } else {
        showError((res.message != null && res.message!.isNotEmpty) ? res.message! : 'Failed to respond to craving');
      }
    } catch (e) {
      hideLoading();
      showError('Error responding: $e');
    }
  }
}
