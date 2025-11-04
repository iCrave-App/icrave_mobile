import 'package:get/get.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

import '../../domain/service/profile_service.dart';

class EnhancedSettingsController extends GetxController {
  // final ApiService _apiService = Get.find<ApiService>();
  final ProfileService _profileApiService = Get.find<ProfileService>();
  // Settings state
  var userSettings = Rxn<Map<String, dynamic>>();
  var isLoading = false.obs;

  // Notification settings
  var pushNotifications = true.obs;
  var emailNotifications = false.obs;
  var notificationTypes = <String, bool>{
    'newMatches': true,
    'messages': true,
    'messageLikes': true,
    'theRoom': true,
    'blindDate': true,
    'newLikes': true,
    'offersPromotions': false,
  }.obs;

  var emailNotificationTypes = <String, bool>{
    'newMatches': false,
    'messages': false,
    'theRoom': false,
    'blindDate': false,
    'offersPromotions': false,
  }.obs;

  // Privacy settings
  var incognitoMode = false.obs;
  var showOnline = true.obs;
  var showDistance = true.obs;
  var showAge = true.obs;

  // Search settings
  var minAge = 18.obs;
  var maxAge = 35.obs;
  var searchRadius = 25.obs;
  var interestedIn = <String>['male', 'female'].obs;

  // App settings
  var language = 'en'.obs;
  var units = 'metric'.obs;
  var autoPlayVideos = true.obs;
  var soundEffects = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserSettings();
  }

  Future<void> loadUserSettings() async {
    showLoading();
    try {
      isLoading.value = true;
      ApiResponse response = await _profileApiService.loadUserSettings();
      NavigationService().pop();
      // final response = await _apiService.get('/settings');

      if (response.isSuccess && response.data != null) {
        userSettings.value = response.data;
        _updateLocalSettings(response.data);
      }
    } catch (e) {
      NavigationService().pop();
      showError('Failed to load settings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _updateLocalSettings(Map<String, dynamic> settings) {
    // Update notification settings
    pushNotifications.value = settings['pushNotifications'] ?? true;
    emailNotifications.value = settings['emailNotifications'] ?? false;

    if (settings['pushNotificationTypes'] != null) {
      notificationTypes
          .assignAll(Map<String, bool>.from(settings['pushNotificationTypes']));
    }

    if (settings['emailNotificationTypes'] != null) {
      emailNotificationTypes.assignAll(
          Map<String, bool>.from(settings['emailNotificationTypes']));
    }

    // Update privacy settings
    incognitoMode.value = settings['incognitoMode'] ?? false;
    showOnline.value = settings['showOnline'] ?? true;
    showDistance.value = settings['showDistance'] ?? true;
    showAge.value = settings['showAge'] ?? true;

    // Update search settings
    minAge.value = settings['minAge'] ?? 18;
    maxAge.value = settings['maxAge'] ?? 35;
    searchRadius.value = settings['searchRadius'] ?? 25;
    if (settings['interestedIn'] != null) {
      interestedIn.assignAll(List<String>.from(settings['interestedIn']));
    }

    // Update app settings
    language.value = settings['language'] ?? 'en';
    units.value = settings['units'] ?? 'metric';
    autoPlayVideos.value = settings['autoPlayVideos'] ?? true;
    soundEffects.value = settings['soundEffects'] ?? true;
  }

  Future<void> updateNotificationSettings() async {
    showLoading();
    try {
      isLoading.value = true;

      final payload = {
        'pushNotifications': pushNotifications.value,
        'emailNotifications': emailNotifications.value,
        'pushNotificationTypes': notificationTypes,
        'emailNotificationTypes': emailNotificationTypes,
      };

      ApiResponse response =
          await _profileApiService.updateNotificationSettings(payload);
      NavigationService().pop();

      if (response.isSuccess) {
        showSuccess('Notification settings updated successfully');
      } else {
        showError(response.message ?? 'Failed to update settings');
      }
    } catch (e) {
      NavigationService().pop();
      showError('Failed to update notification settings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updatePrivacySettings() async {
    try {
      isLoading.value = true;

      final payload = {
        'incognitoMode': incognitoMode.value,
        'showOnline': showOnline.value,
        'showDistance': showDistance.value,
        'showAge': showAge.value,
      };

      ApiResponse response =
          await _profileApiService.updatePrivacySettings(payload);
      NavigationService().pop();

      if (response.isSuccess) {
        showSuccess('Privacy settings updated successfully');
      } else {
        showError(response.message ?? 'Failed to update settings');
      }
    } catch (e) {
      NavigationService().pop();
      showError('Failed to update privacy settings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateSearchSettings() async {
    try {
      isLoading.value = true;

      final payload = {
        'minAge': minAge.value,
        'maxAge': maxAge.value,
        'searchRadius': searchRadius.value,
        'interestedIn': interestedIn,
      };

     ApiResponse response =
          await _profileApiService.updateSearchSettings(payload);
      NavigationService().pop();

      if (response.isSuccess) {
        showSuccess('Search settings updated successfully');
      } else {
        showError(response.message ?? 'Failed to update settings');
      }
    } catch (e) {
        NavigationService().pop();
      showError('Failed to update search settings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateAppSettings() async {
    try {
      isLoading.value = true;

      final payload = {
        'language': language.value,
        'units': units.value,
        'autoPlayVideos': autoPlayVideos.value,
        'soundEffects': soundEffects.value,
      };

      ApiResponse response =
          await _profileApiService.upDateAppSettings(payload);
      NavigationService().pop();

      if (response.isSuccess) {
        showSuccess('App settings updated successfully');
      } else {
        showError(response.message ?? 'Failed to update settings');
      }
    } catch (e) {
        NavigationService().pop();
      showError('Failed to update app settings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void toggleNotificationType(String type) {
    notificationTypes[type] = !(notificationTypes[type] ?? false);
    notificationTypes.refresh();
  }

  void toggleEmailNotificationType(String type) {
    emailNotificationTypes[type] = !(emailNotificationTypes[type] ?? false);
    emailNotificationTypes.refresh();
  }

  void toggleInterestedIn(String gender) {
    if (interestedIn.contains(gender)) {
      interestedIn.remove(gender);
    } else {
      interestedIn.add(gender);
    }
  }

  Future<void> resetToDefaults() async {
    try {
      isLoading.value = true;

       ApiResponse response =
          await _profileApiService.resetToDefaults();
      NavigationService().pop();

      if (response.isSuccess) {
        await loadUserSettings();
        showSuccess('Settings reset to defaults successfully');
      } else {
        showError(response.message ?? 'Failed to reset settings');
      }
    } catch (e) {
         NavigationService().pop();
      showError('Failed to reset settings: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
