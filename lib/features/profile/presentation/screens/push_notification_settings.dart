import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_toggle_field.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PushNotificationSettings extends StatefulWidget {
  const PushNotificationSettings({super.key});

  @override
  State<PushNotificationSettings> createState() => _PushNotificationSettingsState();
}

class _PushNotificationSettingsState extends State<PushNotificationSettings> {
  late List<bool> toggleValues;

  final List<String> settingTitles = [
    'New Matches',
    'Messages',
    'Messages Likes',
    'The Room',
    'Blind Date',
    'New Likes',
    'Offers and Promotions',
    'Call Sound Alerts',
    'Broadcast & Live Stage Alerts',
    'Hand Raise Sound Alerts',
    'Message Sound Alerts',
  ];

  final List<String> settingKeys = [
    'push_new_matches',
    'push_messages',
    'push_messages_likes',
    'push_the_room',
    'push_blind_date',
    'push_new_likes',
    'push_offers',
    'sound_calls',
    'sound_broadcast',
    'sound_raise_hand',
    'sound_messages',
  ];

  @override
  void initState() {
    super.initState();
    toggleValues = List.generate(settingTitles.length, (index) => true);
    _loadSavedPreferences();
  }

  Future<void> _loadSavedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final updated = List<bool>.from(toggleValues);
      for (int i = 0; i < settingKeys.length; i++) {
        updated[i] = prefs.getBool(settingKeys[i]) ?? true;
      }
      if (mounted) {
        setState(() {
          toggleValues = updated;
        });
      }

      // Sync from backend
      if (Get.isRegistered<Api>()) {
        final api = Get.find<Api>();
        final res = await api.dio.get('${CraveEndpoints.baseUrl}/users/notification-settings');
        if (res.data != null && res.data['data'] != null) {
          final d = res.data['data'] as Map<String, dynamic>;
          for (int i = 0; i < settingKeys.length; i++) {
            final key = settingKeys[i];
            if (d[key] != null && d[key] is bool) {
              updated[i] = d[key] as bool;
              await prefs.setBool(key, updated[i]);
            }
          }
          if (mounted) {
            setState(() {
              toggleValues = updated;
            });
          }
        }
      }
    } catch (_) {
      // Keep local defaults
    }
  }

  Future<void> _handleToggleChange(int index, bool newValue) async {
    setState(() {
      toggleValues[index] = newValue;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(settingKeys[index], newValue);

      if (Get.isRegistered<Api>()) {
        final api = Get.find<Api>();
        await api.dio.patch(
          '${CraveEndpoints.baseUrl}/users/notification-settings',
          data: {settingKeys[index]: newValue},
        );
      }
    } catch (_) {
      // Ignored non-fatal network error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CraveAppBar(hasBackButton: true, title: "Push Notification Settings"),
      body: Container(
        padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 24.w),
        child: ListView.builder(
          itemCount: settingTitles.length,
          itemBuilder: (context, index) {
            return SettingsToggleField(
              fieldTitle: settingTitles[index],
              initialValue: toggleValues[index],
              onChanged: (newValue) => _handleToggleChange(index, newValue),
            );
          },
        ),
      ),
    );
  }
}


