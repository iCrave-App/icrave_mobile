import 'dart:convert';
import 'dart:developer';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
import 'package:icrave_mobile/features/profile/domain/service/profile_service.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/utilities/location_utils.dart';

class LocationSearchResult {
  final String genericAddress;
  final double latitude;
  final double longitude;

  LocationSearchResult({
    required this.genericAddress,
    required this.latitude,
    required this.longitude,
  });
}

class UserLocationService {
  static final UserLocationService _instance = UserLocationService._internal();
  factory UserLocationService() => _instance;
  UserLocationService._internal();

  final SecureStorageService _storage = SecureStorageService();
  bool _isUpdating = false;

  /// Checks if device moved significantly (> 500m) and updates location automatically.
  Future<void> autoCheckAndUpdateLocation() async {
    if (_isUpdating) return;

    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );

      final lastLatStr = await _storage.getStringValue('last_known_lat');
      final lastLngStr = await _storage.getStringValue('last_known_lng');

      if (lastLatStr.isNotEmpty && lastLngStr.isNotEmpty) {
        final lastLat = double.tryParse(lastLatStr) ?? 0.0;
        final lastLng = double.tryParse(lastLngStr) ?? 0.0;
        final distanceMoved = Geolocator.distanceBetween(
          lastLat,
          lastLng,
          position.latitude,
          position.longitude,
        );

        // If moved less than 500 meters, no update needed
        if (distanceMoved < 500) {
          log('[UserLocationService] Moved only ${distanceMoved.toStringAsFixed(1)}m. Skipping update.', name: 'UserLocationService');
          return;
        }
      }

      _isUpdating = true;

      // Geocode to generic safe address (NEVER house number or street name)
      final placemarks = await geo.placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String genericAddress = 'Nearby';
      if (placemarks.isNotEmpty) {
        genericAddress = LocationUtils.formatPlacemark(placemarks.first);
      }

      await _applyLocationUpdate(
        address: genericAddress,
        latitude: position.latitude,
        longitude: position.longitude,
        isAutomatic: true,
      );

      log('[UserLocationService] Auto-updated location to $genericAddress (${position.latitude}, ${position.longitude})', name: 'UserLocationService');
    } catch (e) {
      log('[UserLocationService] Auto location check failed: $e', name: 'UserLocationService');
    } finally {
      _isUpdating = false;
    }
  }

  /// Manually changes the user's location to see matches in any city or area.
  Future<bool> changeLocationManually({
    required String genericAddress,
    required double latitude,
    required double longitude,
  }) async {
    try {
      _isUpdating = true;
      final success = await _applyLocationUpdate(
        address: genericAddress,
        latitude: latitude,
        longitude: longitude,
        isAutomatic: false,
      );
      return success;
    } catch (e) {
      log('[UserLocationService] Manual location update failed: $e', name: 'UserLocationService');
      return false;
    } finally {
      _isUpdating = false;
    }
  }

  /// Search for a city, neighborhood or region using geocoding.
  Future<List<LocationSearchResult>> searchLocations(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final locations = await geo.locationFromAddress(query.trim());
      List<LocationSearchResult> results = [];

      for (final loc in locations.take(5)) {
        try {
          final placemarks = await geo.placemarkFromCoordinates(
            loc.latitude,
            loc.longitude,
          );
          if (placemarks.isNotEmpty) {
            final genericName = LocationUtils.formatPlacemark(placemarks.first);
            if (!results.any((r) => r.genericAddress.toLowerCase() == genericName.toLowerCase())) {
              results.add(LocationSearchResult(
                genericAddress: genericName,
                latitude: loc.latitude,
                longitude: loc.longitude,
              ));
            }
          }
        } catch (_) {}
      }

      return results;
    } catch (e) {
      log('[UserLocationService] Search failed for "$query": $e', name: 'UserLocationService');
      return [];
    }
  }

  /// Core helper to update backend, local storage, and controllers.
  Future<bool> _applyLocationUpdate({
    required String address,
    required double latitude,
    required double longitude,
    required bool isAutomatic,
  }) async {
    // 1. Save last known coordinates locally
    await _storage.setStringValue('last_known_lat', latitude.toString());
    await _storage.setStringValue('last_known_lng', longitude.toString());

    // 2. Call backend PATCH /users/profile/location
    bool backendSuccess = false;
    if (Get.isRegistered<ProfileService>()) {
      try {
        final profileService = Get.find<ProfileService>();
        final res = await profileService.updateLocation(
          address: address,
          latitude: latitude,
          longitude: longitude,
        );
        backendSuccess = res.isSuccess;
      } catch (e) {
        log('[UserLocationService] Backend patch location error: $e', name: 'UserLocationService');
      }
    }

    // 3. Update local UserData in GetX and SecureStorage
    try {
      if (Get.isRegistered<UserData>()) {
        final currentUser = Get.find<UserData>();
        final updatedUser = currentUser.copyWith(
          address: address,
          location: Location(
            type: 'Point',
            coordinates: [longitude, latitude],
          ),
        );
        Get.delete<UserData>();
        Get.put<UserData>(updatedUser);

        await _storage.setStringValue(
          CraveConstants.userData,
          jsonEncode(updatedUser.toJson()),
        );
      }
    } catch (_) {}

    // 4. Refresh matches in Dashboard and ForYou
    if (Get.isRegistered<DashboardController>()) {
      try {
        final dashCtrl = Get.find<DashboardController>();
        dashCtrl.loadMatches();
      } catch (_) {}
    }

    if (Get.isRegistered<ForYouController>()) {
      try {
        final forYouCtrl = Get.find<ForYouController>();
        forYouCtrl.loadMatches();
      } catch (_) {}
    }

    return backendSuccess;
  }
}
