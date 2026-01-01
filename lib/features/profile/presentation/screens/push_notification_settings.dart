import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/email_notification_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_toggle_field.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';

class PushNotificationSettings extends StatefulWidget {
  const PushNotificationSettings({super.key});

  @override
  State<PushNotificationSettings> createState() => _PushNotificationSettingsState();
}

class _PushNotificationSettingsState extends State<PushNotificationSettings> {
  // Toggle states for notification settings
  late List<bool> toggleValues;

  final List<String> settingTitles = [
    'New Matches',
    'Messages',
    'Messages Likes',
    'The Room',
    'Blind Date',
    'New Likes',
    'Offers and Promotions',
  ];

  @override
  void initState() {
    super.initState();
    // Initialize all toggles to true (enabled by default)
    toggleValues = List.generate(7, (index) => true);
    // TODO: Load saved preferences from backend or local storage
    // _loadSavedPreferences();
  }

  void _handleToggleChange(int index, bool newValue) {
    setState(() {
      toggleValues[index] = newValue;
    });
    // TODO: Persist to backend or local storage
    // _savePreference(settingTitles[index], newValue);
    print('${settingTitles[index]}: $newValue');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Push Notification Settings"),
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


